#!/usr/bin/env bash
# Prints "busy_ms sectors_written" for whichever disk holds the root filesystem.
part=$(findmnt -nvo SOURCE /)
DEV=$(lsblk -no PKNAME "$part" | head -1)
awk -v d="$DEV" '$3 == d {print $13, $10}' /proc/diskstats
