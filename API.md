# async_barrier API

Namespace: `async_barrier`

## Types

- `struct Barrier` — Reusable multi-party generation barrier (up to 64 parties).
- `struct Ticket` — Per-arrival completion ticket carrying a channel ID and generation number.

## Functions

- `barrier_diagnostic(rc: i64) -> const u8[:]` — Human-readable diagnostic for return codes (`0` ok, `1` invalid, `2` generation ended).
- `gate(id: u64) -> channel::Channel<i64>` — Wrap a ticket channel ID as `channel::Channel<i64>`.
- `waiting(b: Barrier&) -> i64` — Return the number of parties currently waiting in the active generation.
- `remaining(b: Barrier&) -> i64` — Return the number of parties still needed to trip the current generation.
- `generation(b: Barrier&) -> i64` — Return the current generation number.
- `is_closed(b: Barrier&) -> bool` — Return `true` if the barrier has been shut down.
- `complete(b: Barrier&, success: bool)` — Complete or abort the current generation and notify all waiting tickets.
- `rendezvous(b: Barrier&, ticket: Ticket&) -> i64` — Register an arrival and trip the barrier when `count == parties`.
- `cancel(b: Barrier&, ticket: Ticket) -> i64` — Cancel the current generation via an active ticket.
- `try_wait(id: u64) -> i64, bool` — Non-blocking poll of a ticket's completion value.
- `wait(id: u64) -> i64` (async) — Await the generation completion value (`+gen` on success, `-gen` on cancel/shutdown).
- `release(ticket: Ticket&) -> bool` — Release a closed ticket's underlying channel.
- `shutdown(b: Barrier&)` — Abort any pending generation and permanently close the barrier.
