# 0002. C11 and make

Status: Accepted
Date: 2026-12-20

## Context

The hot path must not allocate, must control memory layout and must
use explicit memory ordering. The XDP program is written in C in any
case, and the user-space code shares structures with it. The project
targets readers who know the Linux kernel.

Alternatives considered:

- **C++** offers templates and RAII, but makes it easy to hide
  allocation and control flow, and its atomics add nothing over C11.
- **Rust** offers memory safety, but the lock-free ring and the
  AF_XDP rings need `unsafe` code exactly where safety matters most,
  and sharing structures with the BPF side needs a second definition.
- **CMake or Meson** solve portability problems that a Linux-only
  project with a handful of files does not have.

## Decision

User space is written in C11 with `<stdatomic.h>`. Compiler extensions
are used only where C11 has no equivalent, and each use is commented.
The build is a single plain makefile.

## Consequences

Every allocation, copy and barrier is visible in the source. There are
no generics or destructors: cleanup uses `goto` on error paths, as in
the kernel. Memory safety comes from tests, sanitizers, fuzzing and
model checking rather than from the language.
