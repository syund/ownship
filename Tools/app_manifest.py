#!/usr/bin/env python3 -I
# Copyright (c) 2026 Samuel Yund.
# This Source Code Form is subject to the terms of the Mozilla Public License,
# v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
# license was not distributed with this file, see the LICENSE file at
# https://github.com/syund/ownship.

"""Prints a manifest of a built app: one line per file, "SHA-256  path".

Two builds of the same source with the same Xcode give the same manifest, whether or not one
of them is signed. The manifest leaves out only what signing adds and what Apple's asset
compiler randomizes:

- The signature: _CodeSignature/ and embedded.mobileprovision, in the app and in each
  extension, and in each executable the
  LC_CODE_SIGNATURE load command, the signature data and the __LINKEDIT size that grows to
  hold it.
- The byte layout of binary plists, which exporting for the App Store rewrites. Their content
  is compared.
- In Assets.car: the build time, the order of its appearance table, and the random temporary
  names that the asset compiler gives the 1024-pixel app icon images it renders. The catalog is
  compared by its contents as `assetutil --info` lists them, and those icon images by their
  stored bytes without the name, with Tools/car_renditions.swift.

Compare manifests computed on the same Mac: reading Assets.car goes through macOS, so another
macOS version can list the same file differently. The build itself depends on the Xcode build
and the macOS build it runs on: macOS renders the app icons.

Usage: Tools/app_manifest.py Ownship.app
"""

import hashlib
import json
import os
import plistlib
import re
import struct
import subprocess
import sys

MH_MAGIC_64 = 0xFEEDFACF
LC_SEGMENT_64 = 0x19
LC_CODE_SIGNATURE = 0x1D
SIGNATURE_FILES = {"embedded.mobileprovision"}
SIGNATURE_DIRS = {"_CodeSignature"}
# AppIcon1024x1024_UIAppearanceAny_C618A96F-12C4-4E85-9F10-6A52CC480512-41515-00001D3B14D578C7.png
RANDOM_NAME = re.compile(r"_[0-9A-F]{8}(?:-[0-9A-F]{4}){3}-[0-9A-F]{12}-\d+-[0-9A-F]{16}(\.png)$")
HERE = os.path.dirname(os.path.abspath(__file__))


def macho_digest(data: bytes) -> str:
    """The executable without its signature, as if it had never been signed."""
    magic, cputype, cpusubtype, filetype, ncmds, sizeofcmds, flags, reserved = struct.unpack_from(
        "<8I", data
    )
    if magic != MH_MAGIC_64:
        sys.exit("app_manifest: only thin 64-bit executables are supported")
    kept, end, offset = [], len(data), 32
    for _ in range(ncmds):
        cmd, size = struct.unpack_from("<2I", data, offset)
        command = bytearray(data[offset : offset + size])
        if cmd == LC_CODE_SIGNATURE:
            end = struct.unpack_from("<I", command, 8)[0]
        else:
            if cmd == LC_SEGMENT_64 and command[8:24].rstrip(b"\0") == b"__LINKEDIT":
                command[32:40] = bytes(8)  # vmsize
                command[48:56] = bytes(8)  # filesize
            kept.append(bytes(command))
        offset += size
    commands = b"".join(kept)
    header = struct.pack("<8I", magic, cputype, cpusubtype, filetype, len(kept), len(commands), flags, reserved)
    # Signing puts LC_CODE_SIGNATURE in the zero padding after the load commands and aligns the
    # signature with zeros, so both are padding once the signature is gone.
    body = header + commands + bytes(sizeofcmds - len(commands)) + data[32 + sizeofcmds : end]
    return hashlib.sha256(body.rstrip(b"\0")).hexdigest()


def car_digest(path: str) -> str:
    """The asset catalog's contents, without the build time and the random icon names."""
    info = json.loads(subprocess.run(["xcrun", "assetutil", "--info", path], capture_output=True, check=True).stdout)
    randomized = set()
    for entry in info:
        entry.pop("Timestamp", None)
        name = entry.get("RenditionName", "")
        if RANDOM_NAME.search(name):
            entry["RenditionName"] = RANDOM_NAME.sub(r"\1", name)
            entry.pop("SHA1Digest", None)
            entry.pop("SizeOnDisk", None)
            randomized.add(entry["Name"])
    renditions = ""
    if randomized:
        renditions = subprocess.run(
            ["xcrun", "swift", os.path.join(HERE, "car_renditions.swift"), path, *sorted(randomized)],
            capture_output=True, check=True, text=True,
        ).stdout
    canonical = json.dumps(info, sort_keys=True) + renditions
    return hashlib.sha256(canonical.encode()).hexdigest()


def file_digest(path: str) -> str:
    with open(path, "rb") as f:
        data = f.read()
    if data[:4] == struct.pack("<I", MH_MAGIC_64):
        return macho_digest(data)
    if path.endswith(".car"):
        return car_digest(path)
    if data.startswith(b"bplist00"):
        # Exporting for the App Store rewrites binary plists with the same content.
        return hashlib.sha256(plistlib.dumps(plistlib.loads(data), sort_keys=True)).hexdigest()
    return hashlib.sha256(data).hexdigest()


def main() -> None:
    if len(sys.argv) != 2 or not os.path.isdir(sys.argv[1]):
        sys.exit("usage: Tools/app_manifest.py Ownship.app")
    app = sys.argv[1]
    for root, dirs, files in os.walk(app):
        dirs[:] = sorted(d for d in dirs if d not in SIGNATURE_DIRS)
        for name in sorted(files):
            rel = os.path.relpath(os.path.join(root, name), app)
            if name not in SIGNATURE_FILES:
                print(f"{file_digest(os.path.join(root, name))}  {rel}")


main()
