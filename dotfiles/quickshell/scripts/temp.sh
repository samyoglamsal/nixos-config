#!/usr/bin/env bash
# Prints "cpu gpu" in millidegrees. Looks sensors up by name; hwmon numbers can change between boots.
cpu=-- gpu=-- best=-1
for h in /sys/class/hwmon/hwmon*; do
    case $(<"$h/name") in
        k10temp) cpu=$(<"$h/temp1_input") ;;
        amdgpu)  # several GPUs may exist; use the one with the most VRAM
            vram=$(cat "$h/device/mem_info_vram_total" 2>/dev/null || echo 0)
            if (( vram > best )); then best=$vram; gpu=$(<"$h/temp1_input"); fi ;;
    esac
done
echo "$cpu $gpu"
