# 0003. Licensing

Status: Accepted
Date: 2026-12-20

## Context

The kernel makes some BPF helpers available only to programs that
declare a GPL-compatible license. The user-space code should be usable
without copyleft obligations.

## Decision

User space is licensed BSD-2-Clause. BPF programs in `bpf/` are
licensed `GPL-2.0-only OR BSD-2-Clause`. Every file carries an
`SPDX-License-Identifier`; the texts are in `LICENSES/`, copied
verbatim from the SPDX License List.

## Consequences

The BPF programs may use every helper. User-space code may be reused
under a permissive license. Contributions to `bpf/` must accept both
licenses.
