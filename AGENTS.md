# agentic-rails: agent instructions

A Rails 8 pet shop on SQLite, Ruby 3.3.8 via asdf. The README covers routes, telemetry and the port plan
(`.meta/port-plan.org`).

## Rules

- gmake, not make. `gmake check` is the gate; bare `bin/rails` outside gmake can pick up the system Ruby, so put
  `~/.asdf/shims` first on `PATH` when running it directly.
- Tests never write to the owner's state dir. Run the suite with `XDG_STATE_HOME=$(mktemp -d)` from a worktree.
- Restart main on `127.0.0.1:4900` whenever that helps; no need to ask, unless a pending migration would drop or
  rewrite data. Never stop or restart another repo's server.
  1. Work in the main checkout, clean and on an up-to-date `main`. From a worktree, `gmake serve` would put
     unmerged code and migrations on the owner's database; give it its own `PORT` and `XDG_STATE_HOME`. Read any
     new files in `db/migrate/` first: `gmake serve` runs them.
  2. Get the old pid with `lsof -tiTCP:4900 -sTCP:LISTEN`. `lsof -a -p <pid> -d cwd` must show the main checkout;
     if it doesn't, don't stop it. `kill <pid>`, then wait until that process has exited and nothing listens on
     4900. If that takes over 30 s, don't start another server.
  3. `tmux new-session -d -s agentic-rails 'env -u XDG_STATE_HOME -u PIDFILE -u APP_BRANCH -u APP_SLOT gmake serve PORT=4900 RAILS_ENV=development'`
  4. Check that the listener has a new pid and runs from the main checkout. `/api/build` alone can't prove a
     restart: it reads the checkout, not the running code. Then send a request with a `traceparent` and find
     its trace id in `~/.local/state/agentic-rails/traces.jsonl`.
  5. Give the machine's port registry the new pid. Its address isn't in this public repo; if you don't have it,
     say the entry is stale.
- Open questions get a best guess, not a question to the owner: this repo explores where the contract is
  silent. Write the guess, the reason and what would change it in `.meta/` or the PR, then carry on. This covers
  choices that can be undone. Still ask before deleting or resetting the owner's data (such as `gmake reset`
  on main's database), merging, or anything else that can't be undone or that others outside this
  repo would see, and for what an agent can't do (a credential, a click).
- Work in `worktrees/<task>` on a branch `agent/<task>`, one PR per concern. An unrelated fix found on the way
  gets its own PR, and the feature branch is rebased onto it so the fix lands first.
- Conventional commits; co-author lines go in with `git commit --trailer`.
- This repo is public: committed text names other projects by role, not by repo, and carries no personal details.

## Before leaving draft

1. `gmake check` passes from the worktree, with the run count stated in the PR.
2. Read `REVIEW.md`, then run `/code-review` on the branch.
3. Answer every finding in the PR: fixed (with the commit), or not fixed and why.
4. Only then mark the PR ready for review.

@REVIEW.md
