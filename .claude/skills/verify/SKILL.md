---
name: verify
description: Check a change to the Librarian by running its test suite and the affected LiveView or API path against a local Postgres with pgvector.
---

# Verify a change

Run these from the repo root on a fresh Ubuntu clone. Test data only; never touch `.env` or `k8s/`.

## 1. Database

The tests expect Postgres 16 with the pgvector extension on `localhost:5433`, user and password `postgres` (`config/test.exs`).
If `pg_isready -h localhost -p 5433` fails, start one the way the repo does:

    docker compose up -d postgres

If Docker is unavailable, say so and stop. Do not point the tests at another database.

## 2. Install and gate

    mix deps.get
    bash scripts/check.sh

`scripts/check.sh` compiles with warnings as errors, checks formatting, runs credo and runs `mix test`. A skipped test run counts as a failure.

## 3. Exercise the part that changed

`mix test` creates and migrates `librarian_test` itself (alias in `mix.exs`) and seeds `owner@example.com`.

- Pick the test file that covers the changed module (`test/librarian/` for contexts, `test/librarian_web/` for controllers and LiveViews) and run it alone: `mix test test/librarian_web/live/search_live_test.exs`.
- If the change has no test, add one in that folder and run it.
- LiveView changes: assert on element ids with `has_element?/2`, `render_change/2` and `render_submit/2`, as the existing tests in `test/librarian_web/live/` do.
- API changes: call the endpoint through a `ConnCase` test with a bearer token, as `test/librarian_web/controllers/note_api_controller_test.exs` does.

## 4. Try something that should fail

For the changed path, write or run a case that must be rejected: a request from an email not on the allowlist, a call without a bearer token, one user reading another user's note, empty or malformed input. Confirm it is rejected.

## 5. Show the evidence

Paste the `mix test` output for the files you ran and the output of the failing case. There is no screen in a cloud session, so use test output rather than screenshots.
