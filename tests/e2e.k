import std;
import kv_batch from "..";
import os;
fn fixture() -> u8[>..] {
    let path = str("kv-", random_seed()); var log = str(""); var ops = str("");
    assert(kv_batch::add_op(ops, "ns/b", "old", false) == 0);
    assert(kv_batch::add_op(ops, "ns/a", "", false) == 0);
    assert(kv_batch::add_op(ops, "ns2/x", "other", false) == 0);
    assert(kv_batch::commit_file(path, log, 0, 2, ops) == 0);
    let before = str(log); ops.clear();
    assert(kv_batch::add_op(ops, "ns/b", "new", false) == 0);
    assert(kv_batch::add_op(ops, "ns/a", "", true) == 0);
    let valid = str(ops); assert(kv_batch::add_op(ops, "ns/a", "again", false) == 0);
    assert(kv_batch::commit_file(path, log, 2, 5, ops) == 6 && log[..] == before[..]);
    var disk = str(""); assert(read_file(path, disk) && disk[..] == before[..]);
    assert(kv_batch::commit_file(path, log, 2, 5, valid) == 0);
    var rows: kv_batch::Row[>..] = []; assert(kv_batch::range_at(log, 2, "ns/", "ns0", rows) == 0 && rows.len == 2);
    assert(log[rows[0].key..rows[0].value] == "ns/a" && rows[0].end == rows[0].value && log[rows[1].value..rows[1].end] == "old");
    assert(kv_batch::range_at(log, 5, "ns/", "ns0", rows) == 0 && rows.len == 1 && log[rows[0].value..rows[0].end] == "new");
    assert(kv_batch::range_at(log, 5, "z", "", rows) == 0 && rows.len == 0);
    assert(write_file(path, log[..log.len - 1])); disk.clear(); assert(read_file(path, disk) && delete_file(path));
    var state = kv_batch::Recovery { .. }; assert(kv_batch::replay(disk, rows, state) == 0 && state.torn && state.latest == 2 && rows.len == 3 && state.valid == before.len);
    assert(kv_batch::commit_batch(disk, 2, 5, valid) == 4);
    var recovered = str(disk[..state.valid]); assert(kv_batch::commit_batch(recovered, 2, 5, valid) == 0 && recovered[..] == log[..]); return recovered;
}
fn main() {
    var log = fixture(); let before = str(log); var ops = str(""); var rows: kv_batch::Row[>..] = [];
    assert(kv_batch::add_op(ops, "", "x", false) == 1 && kv_batch::add_op(ops, "key", "x", true) == 1 && ops.len == 0);
    for i in 257 { assert(kv_batch::add_op(ops, str(i), "x", false) == 0); }
    assert(kv_batch::commit_batch(log, 5, 7, ops) == 5 && log[..] == before[..]);
    ops.clear(); assert(kv_batch::add_op(ops, "z\0", "v\0", false) == 0);
    assert(kv_batch::commit_file("missing-dir/absent", log, 5, 7, ops) == 7 && log[..] == before[..]);
    assert(kv_batch::commit_batch(log, 5, 9223372036854775807, ops) == 0);
    assert(kv_batch::range_at(log, 9223372036854775807, "", "", rows) == 0 && rows.len == 3 && log[rows[2].value..rows[2].end] == "v\0");
    assert(kv_batch::batch_diagnostic(6) == "duplicate key"); print("E2E OK");
}
