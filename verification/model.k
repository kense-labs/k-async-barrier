import std;
import async_barrier from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import channel;
fn main() {
    var k = 0; for size in 1..6 { for planned in 1..6 { for target in 6 {
        var b = async_barrier::Barrier { parties: size, .. }; var tickets: async_barrier::Ticket[6] = [default<async_barrier::Ticket>(); 6];
        let n = if planned < size { planned } else { size }; var ok = true;
        for i in n { if async_barrier::rendezvous(b, tickets[i]) != 0 { ok = false; } }
        let want = n < size && target < n; let rc = async_barrier::cancel(b, tickets[target]);
        if b.count != (if want || n == size { 0 } else { n }) { ok = false; }
        async_barrier::shutdown(b);
        for j in n {
            let ch = async_barrier::gate(tickets[j].id); let value, s = channel::try_recv(ch); let extra, t = channel::try_recv(ch);
            if s != 1 || value != (if n == size { 1 } else { -1 }) || t != -1 { ok = false; }
            if !async_barrier::release(tickets[j]) || async_barrier::release(tickets[j]) { ok = false; }
        }
        law(k, want, rc == 0, ok); k += 1;
    } } }
}
