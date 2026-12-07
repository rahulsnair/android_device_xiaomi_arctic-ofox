#!/usr/bin/env python3
"""Put OrangeFox into a stock Redmi A7 Pro (arctic) vendor_boot image.

The arctic vendor_boot has a single ramdisk that holds the stock recovery *and* the first-stage kernel
modules, fstab and snapuserd that Android boots with. This script keeps those parts from YOUR firmware's
vendor_boot and replaces only the stock recovery with OrangeFox, so the result matches your firmware.
Header, kernel command line, bootconfig and DTB stay exactly as in the input image.

Usage:
    python3 patch-vendor-boot.py vendor_boot.img [-o OrangeFox-vendor_boot.img]

Needs Python 3.8+ and the `lz4` command (Linux: package lz4; macOS: brew install lz4;
Windows: lz4 release from https://github.com/lz4/lz4/releases, lz4.exe in PATH or LZ4=<path>).
Writes nothing to the phone.
"""
import argparse
import hashlib
import os
import shlex
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LIB = os.path.join(HERE, "lib")
RECOVERY = os.path.join(HERE, "recovery.cpio.lz4")
PARTITION_SIZE = 104857600  # vendor_boot partition size on arctic
sys.path.insert(0, LIB)
import merge_ramdisk  # noqa: E402


def die(msg):
    sys.exit("ERROR: " + msg)


def run(cmd, stdout=subprocess.PIPE, **kw):
    r = subprocess.run(cmd, stdout=stdout, stderr=subprocess.PIPE, **kw)
    if r.returncode:
        tool = os.path.basename(cmd[1] if cmd[0] == sys.executable else cmd[0])
        die(f"{tool} failed:\n{r.stderr.decode(errors='replace')}")
    return r.stdout.decode() if stdout == subprocess.PIPE else ""


def lz4_bin():
    exe = os.environ.get("LZ4") or shutil.which("lz4")
    if not exe:
        die("the lz4 command was not found (see the top of this script).")
    return exe


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1])
    ap.add_argument("vendor_boot", help="stock vendor_boot.img of the firmware on your phone")
    ap.add_argument("-o", "--out", default="OrangeFox-vendor_boot.img")
    a = ap.parse_args()
    if not os.path.isfile(RECOVERY):
        die(f"{RECOVERY} is missing.")
    lz4 = lz4_bin()
    py = sys.executable

    with tempfile.TemporaryDirectory() as w:
        up = os.path.join(w, "stock")
        info = run([py, os.path.join(LIB, "unpack_bootimg.py"), "--boot_img", a.vendor_boot, "--out", up])
        if "boot magic: VNDRBOOT" not in info or "vendor boot image header version: 4" not in info:
            die("not a vendor_boot image with header version 4.")
        frags = sorted(f for f in os.listdir(up) if f.startswith("vendor_ramdisk") and f[len("vendor_ramdisk"):].isdigit())
        if frags != ["vendor_ramdisk00"]:
            die(f"expected one vendor ramdisk, found {len(frags)}: layout unknown, refusing.")
        with open(os.path.join(up, "bootconfig")) as f:
            if "androidboot.hardware=arctic" not in f.read():
                die("bootconfig has no androidboot.hardware=arctic: not an arctic vendor_boot.")
        args = shlex.split(run([py, os.path.join(LIB, "unpack_bootimg.py"), "--boot_img", a.vendor_boot,
                                "--out", up, "--format=mkbootimg"]))

        stock_cpio, fox_cpio = os.path.join(w, "stock.cpio"), os.path.join(w, "fox.cpio")
        merged, merged_lz4 = os.path.join(w, "merged.cpio"), os.path.join(w, "merged.cpio.lz4")
        with open(stock_cpio, "wb") as f:
            run([lz4, "-dc", os.path.join(up, "vendor_ramdisk00")], stdout=f)
        with open(fox_cpio, "wb") as f:
            run([lz4, "-dc", RECOVERY], stdout=f)
        # the stock ramdisk must carry the first-stage parts we keep
        names = {e["name"] for e in merge_ramdisk.read_cpio(stock_cpio)}
        if not any(n.startswith("lib/modules/") for n in names) or "first_stage_ramdisk" not in names:
            die("the stock ramdisk has no lib/modules or first_stage_ramdisk: unexpected layout, refusing.")

        sys.argv = ["merge", stock_cpio, fox_cpio, merged, "--report", os.path.join(w, "report.txt")]
        merge_ramdisk.main()
        run([lz4, "-l", "-12", "--favor-decSpeed", "-f", "-q", merged, merged_lz4])

        i = args.index("--vendor_ramdisk_fragment")
        args[i + 1] = merged_lz4
        out = os.path.abspath(a.out)
        run([py, os.path.join(LIB, "mkbootimg.py")] + args + ["--vendor_boot", out], cwd=LIB)
        # AVB hash footer like stock (unsigned: the unlocked bootloader accepts it). Reuse the input's salt
        # so the same input always gives the same output.
        avb = [py, os.path.join(LIB, "avbtool.py")]
        salt = [l.split()[-1] for l in run(avb + ["info_image", "--image", a.vendor_boot]).splitlines()
                if l.strip().startswith("Salt:")]
        run(avb + ["add_hash_footer", "--image", out, "--partition_name", "vendor_boot",
                   "--partition_size", str(PARTITION_SIZE)] + (["--salt", salt[0]] if salt else []))

    print(f"input : {a.vendor_boot}  sha256 {sha256(a.vendor_boot)}")
    print(f"output: {out}  sha256 {sha256(out)}")
    print("Flash it from fastbootd to your current slot (see INSTALL.md).")


if __name__ == "__main__":
    main()
