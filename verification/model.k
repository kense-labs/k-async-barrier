import std;
import async_barrier from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import channel;
fn main() {
    var k = 0; for size in 1..6 { for planned in 1..6 { for target in 6 {
        var b = async_barrier::Barrier { parties: size, .. };
        var tickets: async_barrier::Ticket[6] = [default<async_barrier::Ticket>(); 6];
        let n = if planned < size { planned } else { size }; var ok = true;
        for i in n { if async_barrier::rendezvous(b, tickets[i]) != 0 { ok = false; } }
        let want_rem = if n == size { size } else { size - n };
        if async_barrier::remaining(b) != want_rem { ok = false; }
        let want = n < size && target < n; let rc = async_barrier::cancel(b, tickets[target]);
        if async_barrier::waiting(b) != (if want || n == size { 0 } else { n }) { ok = false; }
        if async_barrier::generation(b) != (if want || n == size { 2 } else { 1 }) { ok = false; }
        async_barrier::shutdown(b);
        if !async_barrier::is_closed(b) { ok = false; }
        for j in n {
            let value, s = async_barrier::try_wait(tickets[j].id);
            let extra, t = async_barrier::try_wait(tickets[j].id);
            if !s || value != (if n == size { 1 } else { -1 }) || t { ok = false; }
            if !async_barrier::release(tickets[j]) || async_barrier::release(tickets[j]) { ok = false; }
        }
        law(k, want, rc == 0, ok); k += 1;
    } } }
}
