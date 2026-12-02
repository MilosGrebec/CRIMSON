#!/usr/bin/env python3
"""Exchange clipboard history with QML without writing image previews to disk."""
import base64
import json
from pathlib import Path
import os
import subprocess
import sys


def run(*args, input=None):
    return subprocess.run(args, input=input, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                          check=True, timeout=3).stdout


def image_mime(data):
    if data.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if data.startswith(b"\xff\xd8\xff"):
        return "image/jpeg"
    if data.startswith((b"GIF87a", b"GIF89a")):
        return "image/gif"
    if data.startswith(b"RIFF") and data[8:12] == b"WEBP":
        return "image/webp"
    if data.startswith(b"BM"):
        return "image/bmp"
    return ""


def main():
    action, *args = sys.argv[1:]
    if action == "list":
        database = Path(os.environ["CLIPHIST_DB_PATH"])
        rows = run("cliphist", "list").decode(errors="replace").splitlines() if database.exists() else []
        entries = []
        for row in rows:
            identifier, _, value = row.partition("\t")
            if not identifier.isdecimal():
                continue
            image = value.startswith("[[ binary data")
            entries.append({
                "id": identifier, "title": value or "(empty)",
                "detail": "Image or binary data" if image else "",
                "icon": "image-x-generic" if image else "edit-copy",
                "image": image, "group": "RECENT",
            })
        print(json.dumps(entries))
        return

    if len(args) != 1 or not args[0].isascii() or not args[0].isdecimal():
        raise ValueError("Invalid clipboard entry")
    data = run("cliphist", "decode", args[0])
    mime = image_mime(data)
    if action == "copy":
        # Let wl-copy detect uncommon MIME types itself.
        command = ["wl-copy", "--type", mime] if mime else ["wl-copy"]
        subprocess.run(command, input=data, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                       check=True, timeout=3)
    elif action == "preview" and mime and len(data) <= 1_500_000:
        print(f"data:{mime};base64," + base64.b64encode(data).decode("ascii"))


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.SubprocessError):
        sys.exit(1)
