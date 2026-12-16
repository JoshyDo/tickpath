# Charter

## Purpose

tickpath takes market data from the network and turns it into an order
book. It is a small, complete system. Its job is to show what each stage
costs, and to back every number with data that others can reproduce.

## Scope

    NIC -> XDP -> AF_XDP -> MoldUDP64 -> SPSC ring -> ITCH 5.0 -> order book

- **XDP program.** Steers matching UDP packets to an AF_XDP socket and
  passes all other traffic to the kernel unchanged.
- **AF_XDP ingest.** Receives packets in user space without the socket
  layer.
- **MoldUDP64.** Splits packets into messages and counts sequence gaps.
- **SPSC ring.** Hands messages from the receive thread to the book thread.
- **ITCH 5.0 decoder.** Decodes the messages that change the order book and
  skips all others.
- **Order book.** Maintains price levels per instrument, with no allocation
  after start-up.

## Non-goals

- Order entry, trading logic or strategies.
- Recovery of lost packets. Gaps are detected and counted, not repaired.
- DPDK or kernel modules. XDP and AF_XDP are sufficient and stay close to
  upstream Linux.
- Multiple producers or consumers per ring.
- Platforms other than Linux.
- A stable shared-library ABI. From 1.0, only the public headers are stable.
- Measurements of AF_XDP zero-copy mode or NIC hardware timestamps. The
  reference machine has no NIC that supports them. The code requests
  zero-copy and falls back to copy mode.

## Quality bar

A change is complete when it is:

- **correct:** unit tests, sanitizers, and the stronger check that fits
  the component (model checking, fuzzing or differential testing);
- **measured,** if it claims to improve performance;
- **documented,** if it makes a decision that the code does not explain
  by itself.

## How work is done

Every change starts as an issue and lands as a pull request. Commits are
small and self-contained, and each one builds and passes the tests on its
own. Decisions are recorded in `docs/adr/`, and experiments in `docs/log/`,
including those that were rejected. Details are in `CONTRIBUTING.md`.

## How performance is reported

A number is published only together with:

- the raw data in `bench/results/`;
- the host state at the time of measurement (`env.txt`);
- the method in `docs/benchmarking.md`.

Latencies are reported as percentiles, never as averages. Each
measurement is named after what it actually covers. For example, the
kernel path is measured from the XDP hook, not from the wire.

## Supported platforms

| | |
|---|---|
| Operating system | Linux 6.1 or later |
| Correctness | x86_64 and arm64 |
| Performance | x86_64, on the reference machine described in `docs/benchmarking.md` |
| Compilers | GCC 13 or later, Clang 18 or later |

## Versioning

Semantic Versioning. In 0.x releases, public headers may change. From 1.0,
they change only with a major version. Changes are listed in
`CHANGELOG.md`.

## External assessment

Repository practices are assessed by the OpenSSF Scorecard.
