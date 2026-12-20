# 0001. Record architecture decisions

Status: Accepted
Date: 2026-12-20

## Context

Commit messages explain why a change was made. They do not explain why
the project as a whole works the way it does, and the reason for a
decision gets harder to find with every commit after it.

## Decision

Decisions that the code does not explain by itself are recorded as
short documents in `docs/adr/`, numbered in order, using
`template.md`. An accepted record is not edited afterwards except for
its status; a changed decision gets a new record that supersedes the
old one.

## Consequences

The history of decisions stays readable, including the ones that were
reversed. Each record costs a little writing, so only decisions with
real alternatives get one.
