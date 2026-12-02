#!/usr/bin/env python3
"""Choose a PipeWire Pulse-compatible output and move current playback."""
import json
import subprocess
import sys
import time

CARD = "alsa_card.pci-0000_04_00.1"
GPU = "alsa_output.pci-0000_04_00.1."
DISPLAY_ROUTES = (
    ("hdmi-stereo-extra2", "ASUS monitor", "HDMI 3 · speakers"),
    ("hdmi-stereo-extra1", "LG TV", "HDMI 2"),
    ("hdmi-stereo", "ASUS monitor", "HDMI 1"),
)


def pactl(*args):
    result = subprocess.run(["pactl", *args], capture_output=True, text=True, timeout=4)
    if result.returncode:
        raise RuntimeError(result.stderr.strip() or "pactl failed")
    return result.stdout.strip()


def listing(kind):
    return json.loads(pactl("--format=json", "list", kind))


def name_of(value):
    return value.get("name") if isinstance(value, dict) else value


def profiles(card):
    indexed = card.get("profiles", [])
    if isinstance(indexed, dict):
        return indexed
    return {profile["name"]: profile for profile in indexed}


def options():
    sinks = listing("sinks")
    cards = listing("cards")
    default = pactl("get-default-sink")
    card = next((item for item in cards if item["name"] == CARD), None)
    result = []
    for sink in sinks:
        name = sink["name"]
        if "Razer_BlackShark" in name:
            result.append({"name": name, "label": "Razer", "detail": "BlackShark V2 Pro"})
    if card:
        available = profiles(card)
        for suffix, label, detail in DISPLAY_ROUTES:
            profile = "output:" + suffix
            if profile in available and str(available[profile].get("available")).lower() not in {"no", "false"}:
                result.append({"name": GPU + suffix, "label": label, "detail": detail, "profile": profile})
    for sink in sinks:
        if any(option["name"] == sink["name"] for option in result):
            continue
        result.append({"name": sink["name"], "label": sink.get("description") or sink["name"], "detail": ""})
    return {"default": default, "outputs": result}, card


def wait_for_sink(name):
    for _ in range(16):
        if any(item["name"] == name for item in listing("sinks")):
            return
        time.sleep(0.12)
    raise RuntimeError("The selected audio output did not appear.")


def select(name):
    state, card = options()
    option = next((item for item in state["outputs"] if item["name"] == name), None)
    if option is None:
        raise RuntimeError("This output is no longer available.")

    previous = name_of(card["active_profile"]) if card else None
    profile = option.get("profile")
    changed = profile is not None and profile != previous
    previous_sinks = {sink["index"]: sink["name"] for sink in listing("sinks")}
    previous_streams = {stream["index"]: previous_sinks.get(stream["sink"])
                        for stream in listing("sink-inputs")}
    try:
        if changed:
            pactl("set-card-profile", CARD, profile)
            wait_for_sink(name)
        pactl("set-default-sink", name)
    except (OSError, RuntimeError, subprocess.TimeoutExpired):
        if changed and previous:
            pactl("set-card-profile", CARD, previous)
            for sink in {state["default"], *previous_streams.values()}:
                if sink and sink.startswith(GPU):
                    wait_for_sink(sink)
        pactl("set-default-sink", state["default"])
        for stream in listing("sink-inputs"):
            sink = previous_streams.get(stream["index"])
            if sink:
                pactl("move-sink-input", str(stream["index"]), sink)
        raise

    target = next(sink["index"] for sink in listing("sinks") if sink["name"] == name)
    failed = 0
    for stream in listing("sink-inputs"):
        if stream["sink"] == target:
            continue
        try:
            pactl("move-sink-input", str(stream["index"]), name)
        except RuntimeError:
            if any(current["index"] == stream["index"] and current["sink"] != target
                   for current in listing("sink-inputs")):
                failed += 1
    if failed:
        return f"Output changed. {failed} stream(s) could not be moved."
    return ""


if __name__ == "__main__":
    try:
        if sys.argv[1:] == ["list"]:
            print(json.dumps(options()[0]))
        elif len(sys.argv) == 3 and sys.argv[1] == "select":
            print(json.dumps({"warning": select(sys.argv[2])}))
        else:
            raise ValueError("Expected list or select OUTPUT")
    except (OSError, RuntimeError, ValueError, KeyError, StopIteration, subprocess.TimeoutExpired) as error:
        print(str(error), file=sys.stderr)
        sys.exit(1)
