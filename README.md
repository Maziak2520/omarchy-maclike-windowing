# Mac-like Windowing for Omarchy

| Action | Result |
|---|---|
| Three fingers up | Show every window on the current workspace |
| Three fingers down | Close the overview |
| Three fingers left / right | Next / previous workspace |
| Four fingers left / right | Move the window to the next / previous workspace |
| Super + O | Window follows you across workspaces, without staying on top |
| Touchpad | Natural scrolling |

## Install

    omarchy plugin add https://github.com/Maziak2520/omarchy-maclike-windowing --enable

For overlapping windows by default:

    omarchy hyprland workspace layout default floating

## What it replaces

While enabled, it takes over the default three-finger up (AI console) and down
(Omarchy menu) swipes, the left/right swipe directions, and Super + O (pop
window out). Disabling the plugin reloads Hyprland, restoring your settings.

## Limits

Password managers block screen capture, so their overview preview is blank.
Tested on Hyprland 0.57.2 on an Apple Silicon Mac.
