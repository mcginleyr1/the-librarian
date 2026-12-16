#!/bin/bash
cd "$(dirname "$0")/.."
export MIX_ENV=test
failed=()

run() {
  echo "== $*"
  "$@" || failed+=("$*")
}

run mix deps.get
run mix compile --warnings-as-errors
run mix format --check-formatted
run mix credo

if pg_isready -h localhost -p 5433; then
  run mix test
else
  echo "TESTS SKIPPED: no Postgres with pgvector on localhost:5433 (config/test.exs). Counted as a failure."
  failed+=("mix test (SKIPPED: no Postgres on localhost:5433)")
fi

if [ ${#failed[@]} -gt 0 ]; then
  echo
  echo "FAILED:"
  printf '  %s\n' "${failed[@]}"
  exit 1
fi
echo "all checks passed"
