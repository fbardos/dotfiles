#!/bin/bash

# starts xrandr with the desired screen positioning
# EDIT fbardos: not used anymore, was for 3 monitor setup
#xrandr --output HDMI-0 --mode 2560x1440 --pos 4880x0 --rotate right --output DP-2 --mode 2560x1440 --pos 0x0 --rotate left --output DP-1 --off --output DP-0 --primary --mode 3440x1440 --rate 99.98 --pos 1440x512 --rotate normal --output DP-3 --off --output USB-C-0 --off

# starts copyq for clipboard management
copyq &

# starts nitrogen for background images
# nitrogen --restore
# 2024-07-12 fbardos: instead, use solid background (for easier detecting borders of windows)
# xsetroot -solid "#222222"

# fbardos (2024-08-01): use hsetroot instead of xsetroot,
# otherwise picom will not understand this instruction and result into a gray background.
# hsetroot needs to be installed
hsetroot -solid "#222222"

# starts picom (ex compton) compositor for windows with opacity
# 2026-02-07: use with '--backend xrender', terminal will otherwise
#   start flickering and jumping around.
picom -b --backend xrender

# Start synology client
# synology-drive

# disable power suspending screen / pc
xset s off
xset -dpms

