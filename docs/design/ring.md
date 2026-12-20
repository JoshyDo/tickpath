# SPSC ring

Hands fixed-size messages from the receive thread to the order book
thread.

## Goals

- One producer and one consumer exchange messages without locks,
  system calls or allocation.
- Zero copies inside the ring: the producer writes into a slot, the
  consumer reads from the same slot.
- Correct under the C11 memory model, not only on x86_64.
- A cost per message that can be measured and explained.

## Non-goals

- More than one producer or consumer ([ADR-0005](../adr/0005-single-producer-single-consumer.md)).
- Variable-sized messages. The caller chooses one slot size.
- Blocking or wake-ups. Both sides poll; the threads run on isolated
  cores.
- Sharing between processes.

## Interface

```c
struct tp_ring;

int  tp_ring_init(struct tp_ring *ring, size_t slots, size_t slot_size);
void tp_ring_destroy(struct tp_ring *ring);

/* Producer thread only. */
void *tp_ring_reserve(struct tp_ring *ring);  /* NULL if full */
void  tp_ring_publish(struct tp_ring *ring);

/* Consumer thread only. */
const void *tp_ring_peek(struct tp_ring *ring);  /* NULL if empty */
void        tp_ring_release(struct tp_ring *ring);
```

The producer calls `tp_ring_reserve()`, writes the message into the
returned slot and calls `tp_ring_publish()`. The consumer calls
`tp_ring_peek()`, reads the message and calls `tp_ring_release()`. A
copying push or pop is a `memcpy` around these calls and is left to
the caller.

`tp_ring_init()` returns 0 or a negative errno value:

- `-EINVAL` if `slots` is not a power of two, `slot_size` is zero or
  not a multiple of `alignof(max_align_t)`, or `slots * slot_size`
  overflows;
- `-ENOMEM` if the slots cannot be allocated.

The four hot-path functions are `static inline` in
`include/tickpath/ring.h`, so that they compile to a few instructions
at the call site.

Threading contract: `tp_ring_init()` and `tp_ring_destroy()` run while
no other thread uses the ring. Afterwards, exactly one thread calls the
producer functions and exactly one thread calls the consumer functions.
`tp_ring_publish()` must follow a successful `tp_ring_reserve()`, and
`tp_ring_release()` a successful `tp_ring_peek()`.

## State

```c
struct tp_ring {
	_Atomic uint64_t head;   /* next slot to read; written by consumer */
	_Atomic uint64_t tail;   /* next slot to write; written by producer */
	uint64_t mask;           /* slots - 1 */
	size_t slot_size;
	unsigned char *slots;
};
```

`head` and `tail` count messages since `tp_ring_init()` and are never
reduced modulo the size; the slot of index `i` is `i & mask`. At one
message per nanosecond, a 64-bit index wraps after 584 years, so wrap
is not handled. Because the indices are not reduced, all slots are
usable: the ring is empty when `tail == head` and full when
`tail - head == slots`, without sacrificing a slot to tell the two
apart.

A static assertion checks that 64-bit atomics are always lock-free, so
that they compile to plain instructions on every supported target.

## Invariants

1. `0 <= tail - head <= slots`, at every point in time, as seen by
   either thread.
2. Each index has exactly one writer: `tail` the producer, `head` the
   consumer.
3. Slots `[head, tail)` belong to the consumer; all others belong to
   the producer. Only the owner accesses a slot.
4. A slot's contents are visible to the consumer before the consumer
   can observe the `tail` that includes it.
5. The consumer's reads of a slot complete before the producer can
   observe the `head` that frees it.

Invariants 4 and 5 are the reason for the memory orders below.

## Memory ordering

| Function | Access | Order | Pairs with | Why |
|---|---|---|---|---|
| `reserve` | load `tail` | relaxed | — | own index |
| `reserve` | load `head` | acquire | store `head` in `release` | invariant 5: the slot is not overwritten while still being read |
| `publish` | store `tail` | release | load `tail` in `peek` | invariant 4: the message is written before it is announced |
| `peek` | load `head` | relaxed | — | own index |
| `peek` | load `tail` | acquire | store `tail` in `publish` | invariant 4 |
| `release` | store `head` | release | load `head` in `reserve` | invariant 5 |

Invariant 5 is easy to miss. On x86_64, loads are never reordered with
later stores, so the release on `head` costs nothing and a mistake
there would not show up in tests. On arm64, the consumer's load of the
slot may complete after its store to `head` becomes visible; without
release and acquire, the producer could overwrite a message that is
still being read.

No operation needs sequential consistency or a read-modify-write. On
x86_64 every access in the table compiles to a plain `mov`; on arm64,
acquire loads compile to `ldar` (or `ldapr`) and release stores to
`stlr`.

## Verification

- Unit tests: empty, full, wrap-around, every rejected argument.
- Stress test: two threads pass sequence numbers through a small ring
  for many wrap-arounds; the consumer checks that it sees every number
  once and in order. Runs under TSan in CI.
- Model checking with GenMC under RC11, on the real header: the
  consumer never sees a message that was not fully written, and the
  producer never overwrites one that is being read. Negative models
  with each release weakened to relaxed must fail, to show that the
  check can find the bug it is meant to find.

## Alternatives considered

- **Mutex around a queue.** Simple, but a contended lock costs system
  calls and its latency depends on the scheduler.
- **Lamport's ring with sequentially consistent accesses.** The same
  algorithm as here. Sequential consistency adds a full barrier to
  each store on x86_64 and buys nothing, because the ring needs no
  ordering between `head` and `tail`, only between each index and the
  slot it covers.
- **FastForward** (Giacomoni et al., 2008). Producer and consumer
  share no index; each slot carries an empty marker instead. This
  avoids index traffic between cores but reserves a value in every
  message and needs a write to clear each slot. The cached indices
  below get most of the same benefit without either.
- **Vyukov's bounded MPMC queue.** One sequence number per slot and a
  compare-and-swap per operation, which is the cost of supporting
  several producers and consumers that this ring does not need.
- **The AF_XDP ring layout** in the kernel is the same algorithm with
  cached indices and batching, which makes it a useful reference.

## Experiments

The first implementation uses the plain layout above, as a measured
baseline. The following changes are expected to reduce traffic
between the two cores. Each one is kept only if the ring benchmark
shows a gain, and is recorded in `docs/log/` either way:

1. **Separate cache lines** for the producer's and the consumer's
   state, so that a write to `tail` does not invalidate the line that
   holds `head`.
2. **Cached peer index.** The producer keeps a private copy of `head`
   and reloads it only when the ring looks full; the consumer does the
   same with `tail` when it looks empty.
3. **Batching.** Reserve or peek several slots at once and publish or
   release them with one store.

## Open questions

- Whether the consumer should see the number of available slots, so
  that the book thread can drain a batch without calling `peek` once
  per message. Decided after experiment 3.
