# Engineering log

One entry per experiment, named `YYYY-MM-DD-short-slug.md`. Rejected
experiments are logged as well: they show what was tried and why it
did not help.

    # YYYY-MM-DD The question, as a sentence

    Commit: <sha12>   Host: <host id>   Data: bench/results/<dir>/

    ## Setup

    What was compared, and how.

    ## Result

    | variant | p50 | p99 | p99.9 |
    |---------|-----|-----|-------|

    ## Decision

    Kept, or rejected with one sentence why.

Entries are not edited after the fact. A later experiment that changes
the conclusion gets its own entry and links back.
