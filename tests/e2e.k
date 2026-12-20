import std;
import wasm_wasi from "..";
import os;
fn main() {
    let header: u8[8]  = [0, 97, 115, 109, 1, 0, 0, 0];
    let types:  u8[16] = [1, 14, 1, 96, 9, 127, 127, 127, 127, 127, 126, 126, 127, 127, 1, 127];
    let start:  u8[4]  = [2, 36, 1, 22];
    var module = str(header[..], types[..], start[..], "wasi_snapshot_preview1");
    module.push(9); module.append("path_open\0\0");
    var listing = str("old"); var budget: i64 = 2; var offset: i64 = -1;
    let root = str("wasi-", random_seed()); assert(make_dir(root)); defer delete_dir(root);
    let folder = str(root, "/data"); assert(make_dir(folder)); defer delete_dir(folder);
    let file = str(folder, "/item"); assert(write_file(file, "ok")); defer delete_file(file);
    assert(wasm_wasi::open_directory(header[..], root, "data", budget, listing, offset) == 2 && listing[..] == "old" && budget == 2);
    assert(wasm_wasi::open_directory(module, root, "data", budget, listing, offset) == 0 && trim(listing) == "item" && budget == 1);
    let old = str(listing); assert(wasm_wasi::open_directory(module, root, "../data", budget, listing, offset) == 3 && budget == 1);
    assert(wasm_wasi::open_directory(module, root, "data", budget, listing, offset) == 0 && budget == 0);
    let rc = wasm_wasi::open_directory(module, root, "data", budget, listing, offset);
    assert(wasm_wasi::wasi_diagnostic(rc) == "budget exhausted" && listing[..] == old[..]);
    module.pop(); budget = 1; assert(wasm_wasi::open_directory(module, root, "data", budget, listing, offset) == 1 && offset == 25);
    let ovf: u8[14] = [0, 97, 115, 109, 1, 0, 0, 0, 1, 128, 128, 128, 128, 16];
    assert(wasm_wasi::open_directory(ovf[..], root, "data", budget, listing, offset) == 1);
    print("E2E OK");
}
