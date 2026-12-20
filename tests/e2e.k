import std;
import async_barrier from "..";
import tasks;
async fn main() {
    var b = async_barrier::Barrier { parties: 3, .. }; var x = async_barrier::Ticket { .. }; var y = async_barrier::Ticket { .. }; var z = async_barrier::Ticket { .. };
    assert(async_barrier::rendezvous(b, x) == 0 && async_barrier::rendezvous(b, y) == 0 && !async_barrier::release(x));
    let early, ok = await tasks::timeout(async_barrier::wait(x.id), 2); assert(!ok);
    assert(async_barrier::rendezvous(b, z) == 0 && async_barrier::cancel(b, x) == 2);
    let first, second, third = await tasks::join3(async_barrier::wait(x.id), async_barrier::wait(y.id), async_barrier::wait(z.id));
    assert(first == 1 && second == 1 && third == 1 && await async_barrier::wait(x.id) == 0);
    assert(async_barrier::release(x) && async_barrier::release(y) && async_barrier::release(z));
    assert(async_barrier::rendezvous(b, x) == 0 && async_barrier::rendezvous(b, y) == 0 && async_barrier::cancel(b, async_barrier::Ticket { id: 999999, generation: b.generation }) == 2 && async_barrier::cancel(b, y) == 0);
    assert(await async_barrier::wait(x.id) == -2 && await async_barrier::wait(y.id) == -2 && async_barrier::release(x) && async_barrier::release(y));
    async_barrier::shutdown(b); assert(async_barrier::barrier_diagnostic(async_barrier::rendezvous(b, x)) == "invalid barrier or ticket");
    print("E2E OK");
}
