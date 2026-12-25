#!/usr/bin/env python3
import argparse
import hashlib
import os
import struct
import subprocess

PAGE = 2048

def pad_qcdt(n):
    return PAGE - (n % PAGE)

def pad_align(n):
    return (PAGE - (n % PAGE)) % PAGE

def build_dtimg(dtb_path, dtc_path, revs=(0, 1, 2, 3, 4, 5)):
    dts_base = subprocess.check_output(
        [dtc_path, "-q", "-I", "dtb", "-O", "dts", dtb_path], text=True
    )
    marker = "sprd,sc-id = <0x227e 0x03 0x20000>;"
    if marker not in dts_base:
        raise RuntimeError(f"Expected {marker!r} in DTB")
    dtbs = []
    for r in revs:
        s = dts_base.replace(marker, f"sprd,sc-id = <0x227e {r:#04x} 0x20000>;")
        blob = subprocess.check_output(
            [dtc_path, "-q", "-I", "dts", "-O", "dtb", "-"], input=s.encode()
        )
        dtbs.append((r, blob))
    count = len(dtbs)
    first = 12 + 20 * count + 4
    first += pad_qcdt(first)
    table, blobs, off = b"", b"", first
    for rev, blob in dtbs:
        size = len(blob) + pad_qcdt(len(blob))
        table += struct.pack("<5I", 8830, rev, 0x20000, off, size)
        blobs += blob + b"\0" * (size - len(blob))
        off += size
    return (
        b"SPRD"
        + struct.pack("<2I", 1, count)
        + table
        + struct.pack("<I", 0)
        + b"\0" * (first - (12 + 20 * count + 4))
        + blobs
    )

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--zimage", required=True)
    ap.add_argument("--ramdisk", required=True)
    ap.add_argument("--dtb", required=True)
    ap.add_argument("--dtc", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--cmdline", default="")
    args = ap.parse_args()

    kernel = open(args.zimage, "rb").read()
    ramdisk = open(args.ramdisk, "rb").read()
    dt = build_dtimg(args.dtb, args.dtc)

    sha = hashlib.sha1()
    for blob in (kernel, ramdisk, b""):
        sha.update(blob)
        sha.update(struct.pack("<I", len(blob)))
    sha.update(dt)
    sha.update(struct.pack("<I", len(dt)))
    ident = sha.digest() + b"\0" * 12

    hdr = struct.pack(
        "<8s10I16s512s32s1024s",
        b"ANDROID!",
        len(kernel), 0x8000,
        len(ramdisk), 0x1000000,
        0, 0xF00000,
        0x100,
        PAGE,
        len(dt), 0,
        b"",
        args.cmdline.encode()[:511],
        ident,
        b"",
    )
    img = hdr + b"\0" * pad_align(len(hdr))
    for blob in (kernel, ramdisk, dt):
        img += blob + b"\0" * pad_align(len(blob))
    with open(args.out, "wb") as f:
        f.write(img)
    print(f"Wrote {args.out}: {len(img)} bytes (zImage={len(kernel)}, ramdisk={len(ramdisk)}, dt={len(dt)})")

if __name__ == "__main__":
    main()
