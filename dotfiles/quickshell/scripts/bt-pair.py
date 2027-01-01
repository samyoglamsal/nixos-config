#!/usr/bin/env python3
"""Pair, trust and connect one Bluetooth device by driving bluetoothctl.

Quickshell can start pairing but has no agent, which keyboards need to show their code.
Prints "code 123456" when a code must be typed on the device, then "ok" or "fail <reason>".
"""
import os
import re
import select
import subprocess
import sys
import time

TIMEOUT = 60
ANSI = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")

addr = sys.argv[1]
if not re.fullmatch(r"(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}", addr):
    sys.exit("usage: bt-pair.py AA:BB:CC:DD:EE:FF")

ctl = subprocess.Popen(
    ["stdbuf", "-o0", "bluetoothctl", "--agent", "DisplayOnly"],
    stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
)


def send(line):
    ctl.stdin.write(line.encode() + b"\n")
    ctl.stdin.flush()


def say(line):
    print(line, flush=True)


def wait_for(patterns, seconds):
    """Return (name, match) for the first pattern seen, or (None, None) on timeout or exit."""
    global buf
    deadline = time.monotonic() + seconds
    while True:
        text = ANSI.sub("", buf.decode(errors="replace"))
        found = [(m.start(), name, m) for name, p in patterns.items() if (m := re.search(p, text))]
        if found:
            _, name, m = min(found, key=lambda f: f[0])
            buf = text[m.end():].encode()
            return name, m
        left = deadline - time.monotonic()
        if left <= 0 or not select.select([ctl.stdout], [], [], left)[0]:
            return None, None
        chunk = os.read(ctl.stdout.fileno(), 4096)
        if not chunk:
            return None, None
        buf += chunk


def run():
    if wait_for({"ready": r"Agent registered"}, 8)[0] is None:
        return "fail Bluetooth is not responding"
    send("pair " + addr)
    shown = None
    while True:
        what, m = wait_for({
            "code": r"(?:Passkey|PIN code): (\d+)\s",
            "ask_pin": r"Enter PIN code:",
            "ask_yes": r"\(yes/no\):",
            "ok": r"Pairing successful",
            "gone": r"Device \S+ not available",
            "failed": r"Failed to pair: (\S+)",
        }, TIMEOUT)
        if what == "code":
            if m[1] != shown:
                shown = m[1]
                say("code " + shown)
        elif what == "ask_pin":
            send("0000")   # the usual fixed PIN of old devices without a keypad
        elif what == "ask_yes":
            send("yes")    # the user started this pairing from the menu
        elif what == "ok":
            break
        elif what == "gone":
            return "fail Device is out of range"
        elif what == "failed":
            if "AlreadyExists" in m[1]:
                break
            return "fail " + ("Wrong code or refused" if "Authentication" in m[1] else "Pairing failed")
        else:
            return "fail Pairing timed out"

    # Trusted devices may reconnect by themselves.
    send("trust " + addr)
    wait_for({"done": r"trust succeeded|Failed to"}, 5)
    send("connect " + addr)
    what, _ = wait_for({"ok": r"Connection successful", "bad": r"Failed to connect"}, 20)
    return "ok" if what == "ok" else "fail Paired, but could not connect"


buf = b""
try:
    say(run())
finally:
    ctl.stdin.close()   # bluetoothctl quits at end of input
    try:
        ctl.wait(3)
    except subprocess.TimeoutExpired:
        ctl.kill()
