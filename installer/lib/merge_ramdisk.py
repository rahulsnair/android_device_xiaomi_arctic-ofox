#!/usr/bin/env python3
"""Merge the stock vendor_boot ramdisk with a TWRP recovery ramdisk (cpio newc level).

Result = every entry of the TWRP ramdisk
       + from stock: everything under KEEP_TREES (first-stage kernel modules, first-stage fstab)
       + from stock: KEEP_FILES (first-stage snapuserd + rc), replacing TWRP's copy if any
       + from stock: directories and symlinks whose path the TWRP ramdisk doesn't have
         (mount points etc.). Stock regular files outside KEEP_TREES (= stock recovery) are dropped.

Works on uncompressed newc cpio files, so modes/uid/gid are carried over exactly
(no extraction to the host filesystem). Usage:
  vendorboot_merge_ramdisk.py STOCK.cpio TWRP.cpio OUT.cpio [--report FILE]
"""
import argparse
import sys

KEEP_TREES = ("lib/modules", "first_stage_ramdisk")
# Single stock files that normal boot needs, kept even if TWRP has its own:
# first-stage snapuserd (Virtual A/B compressed snapshots; static, from the stock vendor build) + its rc.
KEEP_FILES = ("system/bin/snapuserd", "system/etc/init/snapuserd.rc")
TRAILER = "TRAILER!!!"


def read_cpio(path):
    data = open(path, "rb").read()
    off, entries = 0, []
    while True:
        hdr = data[off:off + 110]
        magic = hdr[:6]
        if magic not in (b"070701", b"070702"):
            sys.exit(f"{path}: bad cpio magic at {off}: {magic!r}")
        f = [int(hdr[6 + i * 8:14 + i * 8], 16) for i in range(13)]
        # ino mode uid gid nlink mtime filesize devmajor devminor rdevmajor rdevminor namesize check
        namesize, filesize = f[11], f[6]
        name_start = off + 110
        name = data[name_start:name_start + namesize - 1].decode()
        doff = (name_start + namesize + 3) & ~3
        body = data[doff:doff + filesize]
        off = (doff + filesize + 3) & ~3
        if name == TRAILER:
            break
        name = name.lstrip("./") if name not in (".",) else "."
        entries.append({"name": name, "f": f, "body": body})
    return entries


def under(name, trees):
    return any(name == t or name.startswith(t + "/") for t in trees)


def kind(mode):
    return {0o040000: "dir", 0o120000: "link", 0o100000: "file"}.get(mode & 0o170000, "other")


def write_cpio(path, entries):
    out = bytearray()
    ino = 300000
    for e in entries + [{"name": TRAILER, "f": [0] * 13, "body": b""}]:
        f = list(e["f"])
        name = e["name"].encode() + b"\0"
        if e["name"] != TRAILER:
            ino += 1
            f[0] = ino
            f[4] = 2 if kind(f[1]) == "dir" else 1  # nlink
        else:
            f[4] = 1
        f[6] = len(e["body"])
        f[11] = len(name)
        f[12] = 0
        out += b"070701" + b"".join(b"%08X" % v for v in f)
        out += name
        out += b"\0" * ((-len(out)) % 4)
        out += e["body"]
        out += b"\0" * ((-len(out)) % 4)
    open(path, "wb").write(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("stock")
    ap.add_argument("twrp")
    ap.add_argument("out")
    ap.add_argument("--report")
    a = ap.parse_args()

    stock, twrp = read_cpio(a.stock), read_cpio(a.twrp)
    twrp_names = {e["name"] for e in twrp}
    clash = [e["name"] for e in twrp if under(e["name"], KEEP_TREES) and kind(e["f"][1]) != "dir"]
    if clash:
        sys.exit("TWRP ramdisk has files inside the stock-owned trees, refusing:\n  " + "\n  ".join(clash))

    stock_names = {e["name"] for e in stock}
    missing = [f for f in KEEP_FILES if f not in stock_names]
    if missing:
        sys.exit("stock ramdisk lacks expected files: " + " ".join(missing))
    merged = [e for e in twrp if e["name"] not in KEEP_FILES]
    kept, dropped = [], []
    for e in stock:
        n, k = e["name"], kind(e["f"][1])
        if n in KEEP_FILES:
            merged.append(e)
            kept.append(f"{k} {n} (stock, forced)")
            continue
        if n in twrp_names:
            if under(n, KEEP_TREES) or k == "dir":
                continue  # same dir in both: TWRP's entry stays
            dropped.append(f"{k} {n} (replaced by TWRP)")
            continue
        if under(n, KEEP_TREES) or k in ("dir", "link"):
            merged.append(e)
            kept.append(f"{k} {n}")
        else:
            dropped.append(f"{k} {n}")

    # parents before children
    merged.sort(key=lambda e: (e["name"] != ".", e["name"]))
    write_cpio(a.out, merged)

    rep = [f"stock entries: {len(stock)}  twrp entries: {len(twrp)}  merged: {len(merged)}",
           f"kept from stock: {len(kept)}  dropped from stock: {len(dropped)}", "", "== kept from stock"]
    rep += kept + ["", "== dropped from stock"] + dropped
    if a.report:
        open(a.report, "w").write("\n".join(rep) + "\n")
    print("\n".join(rep[:2]))


if __name__ == "__main__":
    main()
