#!/usr/bin/env bats
# tests/bats/role-templates.bats — every Ansible role template parses as Jinja.
#
# `ansible-playbook --syntax-check` never renders a template, so one that Jinja
# cannot parse only fails on a node, in the middle of a provisioning: bash's
# `${#array[@]}` opens a Jinja comment (#195). This parses each
# ansible/roles/*/templates/*.j2 with the jinja2 library of Ansible's own
# interpreter and Jinja's default delimiters, which Ansible keeps. A parse, not
# a render: a template with an undefined variable still fails only on a node.
#
# The interpreter is Ansible's (`ansible --version`), else a python3 that
# imports jinja2. Without either the tests are skipped, with the reason, except
# with JINJA_REQUIRED=1: the `ansible` CI job sets it, so a runner without Jinja
# fails instead of passing every test by skipping it.

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)"

# find_jinja — set JINJA_PYTHON to an interpreter that imports jinja2, else set
# JINJA_MISSING to why there is none and fail.
find_jinja() {
  local out py
  if ! command -v ansible >/dev/null 2>&1; then
    JINJA_MISSING="no ansible"
  elif ! out="$(ansible --version 2>&1)"; then
    # A local run where Ansible cannot start (an unwritable ~/.ansible/tmp)
    # would otherwise skip in silence. Its reason is its last non-empty line.
    JINJA_MISSING="\`ansible --version\` failed: $(awk 'NF { last = $0 } END { print last }' <<<"$out")"
  else
    py="$(sed -n 's/^ *python version = .*(\(.*\))$/\1/p' <<<"$out")"
    if [[ -n "$py" ]] && "$py" -c 'import jinja2' 2>/dev/null; then
      JINJA_PYTHON="$py"
      return 0
    fi
    JINJA_MISSING="Ansible's interpreter '${py}' does not import jinja2"
  fi
  if command -v python3 >/dev/null 2>&1 && python3 -c 'import jinja2' 2>/dev/null; then
    JINJA_PYTHON="$(command -v python3)"
    return 0
  fi
  JINJA_MISSING+=", and no python3 imports jinja2"
  return 1
}

setup() {
  if ! find_jinja; then
    [[ -z "${JINJA_REQUIRED:-}" ]] || { echo "JINJA_REQUIRED is set: ${JINJA_MISSING}" >&2; return 1; }
    skip "needs Jinja: ${JINJA_MISSING}"
  fi
}

# parse <template>... — print `<file>:<line>: <error>` for each template Jinja
# cannot parse; fail when there is one. Ansible keeps Jinja's default
# delimiters, and no template here overrides them with a `#jinja2:` header.
parse() {
  "$JINJA_PYTHON" - "$@" <<'PY'
import sys

import jinja2

env = jinja2.Environment()
status = 0
for path in sys.argv[1:]:
    with open(path, encoding="utf-8") as f:
        source = f.read()
    try:
        env.parse(source, filename=path)
    except jinja2.TemplateSyntaxError as e:
        print(f"{path}:{e.lineno}: {e.message}")
        status = 1
sys.exit(status)
PY
}

@test "bash's array length in a template is reported, with its line" {
  bad="${BATS_TEST_TMPDIR}/bad.sh.j2"
  printf '%s\n' '#!/usr/bin/env bash' 'old=(a b)' 'echo "${#old[@]}"' >"$bad"
  run parse "$bad"
  [ "$status" -eq 1 ]
  # Its line only: the wording is Jinja's, and shell-ci does not pin Jinja.
  [[ "$output" == "${bad}:3: "* ]]
}

@test "the same line inside {% raw %} parses" {
  good="${BATS_TEST_TMPDIR}/good.sh.j2"
  printf '%s\n' '#!/usr/bin/env bash' 'old=(a b)' '{% raw %}' 'echo "${#old[@]}"' '{% endraw %}' >"$good"
  run parse "$good"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "every role template parses as Jinja" {
  templates=("${REPO_ROOT}"/ansible/roles/*/templates/*.j2)
  [ -f "${templates[0]}" ]
  run parse "${templates[@]}"
  echo "$output"
  [ "$status" -eq 0 ]
}
