namespace async_barrier;
import std;
import channel;
// A coordinator registers arrivals; each ticket carries one completion for one generation.
struct Barrier { parties: i64, generation: i64 = 1, count: i64 = 0, ids: u64[64] = [0; 64], closed: bool = false }
struct Ticket { id: u64 = 0, generation: i64 = 0 }

inline fn barrier_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid barrier or ticket"; }
    return "generation ended";
}

inline fn gate(id: u64) -> channel::Channel<i64> {
    return channel::Channel<i64> { id: id };
}

inline fn waiting(b: Barrier&) -> i64 {
    return b.count;
}

inline fn remaining(b: Barrier&) -> i64 {
    if b.closed || b.parties <= b.count { return 0; }
    return b.parties - b.count;
}

inline fn generation(b: Barrier&) -> i64 {
    return b.generation;
}

inline fn is_closed(b: Barrier&) -> bool {
    return b.closed;
}

inline fn complete(b: Barrier&, success: bool) {
    let result = if success { b.generation } else { -b.generation };
    for i in b.count {
        let ii = i & 63;
        let c = gate(b.ids[ii]);
        channel::try_send(c, result);
        channel::close(c);
        b.ids[ii] = 0;
    }
    b.count = 0;
    if b.generation == 9223372036854775807 { b.closed = true; } else { b.generation += 1; }
}

inline fn rendezvous(b: Barrier&, ticket: Ticket&) -> i64 {
    if b.closed || b.parties < 1 || b.parties > 64 || ticket.id != 0 || b.count >= b.parties { return 1; }
    let c = channel::open<i64>(1);
    if c.id == 0 { return 1; }
    ticket.id = c.id;
    ticket.generation = b.generation;
    b.ids[b.count & 63] = c.id;
    b.count += 1;
    if b.count == b.parties { complete(b, true); }
    return 0;
}

inline fn cancel(b: Barrier&, ticket: Ticket) -> i64 {
    if ticket.id == 0 || ticket.generation != b.generation { return 2; }
    for i in b.count {
        if b.ids[i & 63] == ticket.id {
            complete(b, false);
            return 0;
        }
    }
    return 2;
}

inline fn try_wait(id: u64) -> i64, bool {
    if id == 0 { return 0, false; }
    let v, rc = channel::try_recv(gate(id));
    return v, rc == 1;
}

async fn wait(id: u64) -> i64 {
    let value, ok = await channel::recv_async(gate(id));
    return if ok { value } else { 0 };
}

inline fn release(ticket: Ticket&) -> bool {
    if ticket.id == 0 || !channel::is_closed(gate(ticket.id)) { return false; }
    channel::release(gate(ticket.id));
    ticket.id = 0;
    return true;
}

inline fn shutdown(b: Barrier&) {
    if b.count > 0 { complete(b, false); }
    b.closed = true;
}
