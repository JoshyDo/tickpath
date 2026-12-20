# 0005. Single producer, single consumer

Status: Accepted
Date: 2026-12-20

## Context

The user-space path has two threads: one receives packets from an
AF_XDP queue, the other applies messages to the order book. MoldUDP64
messages must be applied in sequence order, so neither side can be
split across threads without reordering them again afterwards.

A queue that allows several producers or consumers has to arbitrate
between them on every operation, typically with a compare-and-swap on
a shared index or a sequence number per slot. That cost buys nothing
when each side has exactly one thread.

## Decision

The ring supports exactly one producer thread and one consumer thread.
More parallelism, if ever needed, comes from more rings, for example
one per receive queue, each with its own pair of threads.

## Consequences

Each index has a single writer, so all operations are plain loads and
stores with acquire and release ordering; no read-modify-write is
needed. A second producer or consumer is a data race and undefined
behaviour. The ring does not detect it; the threading contract is
documented in the header, and TSan reports violations in tests.
