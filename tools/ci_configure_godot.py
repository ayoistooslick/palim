#!/usr/bin/env python3
"""Point Godot's editor settings at the JDK/Android SDK used by CI.

Godot stores export toolchain paths in the editor settings file, not in the
project, so headless export on a fresh machine needs this before exporting.
"""
import os
import pathlib
import re
import sys

VERSION = os.environ.get("GODOT_VERSION", "4.7.2")
SETTINGS = pathlib.Path.home() / ".config" / "godot" / f"editor_settings-{VERSION}.tres"


def main() -> int:
    if not SETTINGS.exists():
        print(f"{SETTINGS} not found; creating minimal settings file", file=sys.stderr)
        SETTINGS.parent.mkdir(parents=True, exist_ok=True)
        SETTINGS.write_text('[gd_resource type="EditorSettings" format=3]\n\n[resource]\n')
        print(f"created {SETTINGS}")

    home = pathlib.Path.home()
    java_home = os.environ.get("JAVA_HOME", str(home / "tools" / "jdk"))
    android_home = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    if not android_home:
        print("ANDROID_HOME is not set", file=sys.stderr)
        return 1

    values = {
        "export/android/java_sdk_path": java_home,
        "export/android/android_sdk_path": android_home,
        "export/android/debug_keystore": str(home / ".android" / "debug.keystore"),
        "export/android/debug_keystore_user": "androiddebugkey",
        "export/android/debug_keystore_pass": "android",
    }

    text = SETTINGS.read_text()
    for key, value in values.items():
        line = f'{key} = "{value}"'
        pattern = rf"^{re.escape(key)} = .*$"
        if re.search(pattern, text, re.M):
            text = re.sub(pattern, line, text, flags=re.M)
        elif "[resource]" in text:
            text = text.replace("[resource]\n", f"[resource]\n{line}\n", 1)
        else:
            text += f"\n[resource]\n{line}\n"
    SETTINGS.write_text(text)
    print(f"configured {SETTINGS}")
    for key, value in values.items():
        print(f"  {key} = {value}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
