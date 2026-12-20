# 0004. Fast-forward merges

Status: Accepted
Date: 2026-12-20

## Context

`main` requires signed commits and a linear history. GitHub's merge
methods conflict with this:

- **Merge commit** breaks linear history.
- **Squash** loses the separate commits, which are meant to be
  reviewed and bisected one by one.
- **Rebase and merge** rewrites every commit and drops its signature.

## Decision

Pull requests are rebased onto `main` by their author. After all
required checks pass on the head commit, the maintainer pushes that
commit to `main` as a fast-forward. GitHub then marks the pull request
as merged. The ruleset does not require a pull request, because it
would block this push; it requires the status checks instead, which
the pushed commit has already passed.

## Consequences

The commits on `main` are byte for byte the ones that were checked,
with their original hashes and signatures. Merging needs the command
line instead of a button. A pull request is a convention, not enforced
by the ruleset.
