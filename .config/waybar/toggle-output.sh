#!/bin/bash
# usage: toggle-output.sh [toggle]
# Prints waybar JSON (return-type json) showing the current default sink.
# With "toggle", switches the default sink between the onboard (headphones)
# and the USB audio output first, like clicking the checkmark in pavucontrol.

usb_sink=$(pactl list short sinks | awk -F'\t' '$2 ~ /usb/ && $2 ~ /analog-stereo/ {print $2; exit}')
builtin_sink=$(pactl list short sinks | awk -F'\t' '$2 ~ /pci-/ && $2 ~ /analog-stereo/ {print $2; exit}')

current=$(pactl get-default-sink)

if [ "$1" = "toggle" ]; then
  if [ "$current" = "$usb_sink" ]; then
    pactl set-default-sink "$builtin_sink"
  else
    pactl set-default-sink "$usb_sink"
  fi
  current=$(pactl get-default-sink)
fi

if [ "$current" = "$usb_sink" ]; then
  icon=$'\uf028'
  label="USB speakers"
  tooltip="Output: USB Audio ($current) - click to switch to headphones"
  class="usb"
else
  icon=$'\uf025'
  label="Headphones"
  tooltip="Output: onboard audio ($current) - click to switch to USB speakers"
  class="headphones"
fi

printf '{"text": "%s", "tooltip": "%s", "class": "%s", "alt": "%s"}\n' "$icon" "$tooltip" "$class" "$label"
