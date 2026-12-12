namespace wasm_wasi;
import std;
import os;
fn wasi_diagnostic(code: i64) -> const u8[:] {
    let messages = ["ok", "invalid or unsupported module", "missing path_open", "invalid relative path", "budget exhausted", "directory unavailable"];
    if code < 0 || code >= messages.len { return "unknown"; } return messages[code];
}
fn leb(data: const u8[:], at: i64&) -> i64 {
    var n: i64 = 0;
    for i in 5 {
        if at >= data.len { return -1; }
        let b = data[at]; at += 1;
        if i == 4 && b > 15 { return -1; }
        n |= ((b as i64) & 127) << (i * 7);
        if b < 128 { return n; }
    }
    return -1;
}
fn name(data: const u8[:], at: i64&) -> const u8[:] {
    let size = leb(data, at); if size < 0 || size > data.len - at { return ""; }
    let start = at; at += size; return data[start..at];
}
// Strict adapter for import-only modules. Reject executable sections.
fn inspect(data: const u8[:], offset: i64&) -> i64 {
    let header: u8[8] = [0, 97, 115, 109, 1, 0, 0, 0]; offset = 0;
    if data.len < 8 || data.len > 1048576 || data[..8] != header[..] { return 1; }
    var pos = 8; var count = 0; var imported = false;
    while pos < data.len {
        offset = pos; let kind = data[pos]; pos += 1; offset = pos;
        let n = leb(data, pos); if n < 0 || n > data.len - pos { return 1; }
        let part = data[pos..pos + n]; var i = 0; offset = pos;
        if kind == 0 { let label = name(part, i); if label.len == 0 { return 1; } }
        else if kind == 1 && count == 0 && !imported {
            count = leb(part, i); if count <= 0 || count > 64 { return 1; }
            let sig: u8[13] = [96, 9, 127, 127, 127, 127, 127, 126, 126, 127, 127, 1, 127];
            for j in count {
                if part.len - i < 13 || part[i..i + 13] != sig[..] { return 1; } i += 13;
            }
            if i != part.len { return 1; }
        } else if kind == 2 && !imported && count > 0 {
            if leb(part, i) != 1 { return 1; }
            if name(part, i) != "wasi_snapshot_preview1" || name(part, i) != "path_open" { return 2; }
            if i >= n || part[i] != 0 { return 1; } i += 1;
            let type_id = leb(part, i); if type_id < 0 || type_id >= count || i != n { return 1; }
            imported = true;
        } else { return 1; }
        pos += n;
    }
    offset = pos; return if imported { 0 } else { 2 };
}
fn authorize(enabled: bool, budget: i64, path: const u8[:]) -> i64 {
    if !enabled { return 2; }
    if path.len == 0 || path.len > 4095 || contains(path, 0) || contains(path, 92) || contains(path, 58) { return 3; }
    for s in split(path, 47) { if s.len == 0 || s == "." || s == ".." { return 3; } }
    if budget <= 0 { return 4; } return 0;
}
fn open_directory(module: const u8[:], root: const u8[:], path: const u8[:], budget: i64&, out: u8[>..]&, offset: i64&) -> i64 {
    let status = inspect(module, offset); if status != 0 { return status; }
    let rc = authorize(true, budget, path); if rc != 0 { return rc; }
    if root.len == 0 || contains(root, 0) { return 5; }
    var dir = str(""); if !realpath(root, dir) || !is_dir(dir) { return 5; }
    for segment in split(path, 47) {
        format(dir, "/", segment); if stat_kind(dir, false) != 2 { return 5; }
    }
    var entries = str(""); if !list_dir(dir, entries) { return 5; }
    out.clear(); out.append(entries); budget -= 1; return 0;
}
