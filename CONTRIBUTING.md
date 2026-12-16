# Contributing

## Issues first

Every change starts as an issue that states its context, its goal and
how it will be verified. Changes that need a decision start as a design
issue, and the decision is recorded in `docs/adr/`.

## Branches

One issue, one branch, one pull request. Branches are named
`<area>/<topic>`, for example `ring/cached-indices`.

## Building and testing

    make check                    # build and run all tests
    make check CC=clang WERROR=1  # as in CI: warnings are errors
    make check SAN=address,undefined
    make check SAN=thread
    make tidy                     # static analysis with clang-tidy

Formatting is checked with exactly clang-format 23.1.8, because its
output changes between releases:

    pipx run clang-format==23.1.8 -i <files>

Tests report in TAP version 13. Passing tests print one line each; a
failing test prints its full output. `make help` lists all options.

## Commits

Each commit makes one logical change, builds, and passes the tests on
its own, so that `git bisect` always works. Formatting, renames and
changes in behaviour go into separate commits.

The format follows the Linux kernel:

    <subsystem>: <imperative summary, at most 72 characters>

    <Why the change is needed.>

    <How it addresses the problem, if the diff does not make it obvious.>

    <Evidence: tests, numbers, tool output.>

    Link: https://github.com/JoshyDo/tickpath/issues/<n>
    Signed-off-by: Full Name <address>

The subsystem is the directory or component the commit changes, such as
`ring`, `itch`, `book`, `bpf`, `ci` or `docs`. Lines in the body wrap at
72 characters. A commit that corrects an earlier one adds
`Fixes: <12-character sha> ("<subject>")`.

Commits that claim a performance change include the numbers before and
after, and point to the raw data in `bench/results/`.

Before sending a patch, check it with `checkpatch.pl` from Linux v7.0:

    <linux>/scripts/checkpatch.pl --git origin/main..HEAD

Run it from the top of this tree, so that it picks up the options in
`.checkpatch.conf`.

## Sign-off

The `Signed-off-by` line certifies that you wrote the change or have the
right to submit it under the license of the files it touches, as
described in the [Developer Certificate of Origin 1.1][dco]. Add it with
`git commit -s`.

[dco]: https://developercertificate.org/

## Signed commits

`main` accepts only commits with a verified signature. Configure
[commit signing][signing] before opening a pull request.

[signing]: https://docs.github.com/en/authentication/managing-commit-signature-verification/signing-commits

## How changes reach main

GitHub's "Rebase and merge" rewrites commits and drops their
signatures. Changes therefore reach `main` by fast-forward:

1. Rebase the branch onto `main` and open a pull request.
2. Wait until all checks pass on the head commit.
3. The maintainer pushes that commit to `main`:

       git push origin <branch>:main

The commits on `main` are then the reviewed ones, with the same hashes
and signatures, and GitHub marks the pull request as merged.

## Dependency updates

Dependabot proposes updates to the pinned GitHub Actions. Its commits
carry no sign-off and do not follow the commit format, so the
maintainer applies the change in a commit of their own, with a short
message and the version in the subject, and closes Dependabot's pull
request in favour of it.
