import std;
import kv_batch from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0; var log = str(""); var ops = str("");
    assert(kv_batch::add_op(ops, "k", "v", false) == 0 && kv_batch::commit_batch(log, 0, 2, ops) == 0);
    for expected in 4 { for rev in 6 { for mode in 6 {
        var copy = str(log); var more = str("");
        if mode != 0 { assert(kv_batch::add_op(more, "k", "", mode == 2) == 0); }
        if mode == 3 || mode == 4 { assert(kv_batch::add_op(more, if mode == 3 { "k" } else { "y" }, "x", false) == 0); }
        if mode == 5 { more.push(1); }
        let rc = kv_batch::commit_batch(copy, expected, rev, more);
        let want = if rev <= expected || mode == 0 { 1 } else if expected != 2 { 3 } else if mode == 3 { 6 } else if mode == 5 { 1 } else { 0 };
        var rows: kv_batch::Row[>..] = []; var state = kv_batch::Recovery { .. };
        let ok = kv_batch::replay(copy, rows, state) == 0 && !state.torn;
        let post = if want == 0 { state.latest == rev && rows.len == (if mode == 4 { 3 } else { 2 }) && rows[1].deleted == (mode == 2) && rows[1].revision == rev } else { copy[..] == log[..] };
        law(k, want == 0, rc == 0, rc == want && ok && post); k += 1;
    } } }
    for cut in log.len + 1 {
        var rows: kv_batch::Row[>..] = []; var state = kv_batch::Recovery { .. };
        let rc = kv_batch::replay(log[..cut], rows, state);
        let full = cut == log.len;
        law(k, full, rows.len == 1, rc == 0 && state.latest == (if full { 2 } else { 0 }) && state.valid == (if full { cut } else { 0 }) && state.torn == (cut != 0 && !full)); k += 1;
    }
    for i in log.len { for bit in 8 {
        var damaged = str(log); damaged[i] ^= (1 << bit) as u8;
        var rows: kv_batch::Row[>..] = []; var state = kv_batch::Recovery { 7, 8, true };
        let rc = kv_batch::replay(damaged, rows, state);
        law(k, false, rc == 0, rc == 2 && state.latest == 7 && state.valid == 8 && state.torn && rows.len == 0); k += 1;
    } }
}
