import std;
import wasm_wasi from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for text in ["a", "data/x", "x/y/z", ".", "..", "a/../b", "../x", "/tmp", "a//x", "a/", "x\\y", "x\0z", "a/./b", ""] {
        let safe = text == "a" || text == "data/x" || text == "x/y/z";
        for enabled in [false, true] { for budget in -1..3 {
            let want = safe && enabled && budget > 0;
            let rc = wasm_wasi::authorize(enabled, budget, text);
            law(k, want, rc == 0, if !enabled { rc == 2 } else if !safe { rc == 3 } else if budget <= 0 { rc == 4 } else { rc == 0 }); k += 1;
        } }
    }
    let header: u8[8]  = [0, 97, 115, 109, 1, 0, 0, 0];
    let types:  u8[16] = [1, 14, 1, 96, 9, 127, 127, 127, 127, 127, 126, 126, 127, 127, 1, 127];
    let start:  u8[4]  = [2, 36, 1, 22];
    var module = str(header[..], types[..], start[..], "wasi_snapshot_preview1");
    module.push(9); module.append("path_open\0\0");

    for n in module.len + 1 {
        var pos: i64 = -1;
        let status = wasm_wasi::inspect(module[..n], pos);
        law(k, n == module.len, status == 0, pos >= 0 && pos <= n); k += 1;
    }
}
