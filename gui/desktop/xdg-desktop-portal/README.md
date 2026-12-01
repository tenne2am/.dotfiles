# xdg-desktop-portal settings for Hyprland

## Problem

Waybar logged:

```
Unable to receive desktop appearance: GDBus.Error:org.freedesktop.DBus.Error.UnknownMethod:
No such interface "org.freedesktop.portal.Settings" on object at path
/org/freedesktop/portal/desktop
```

- `xdg-desktop-portal-hyprland` does not implement `org.freedesktop.impl.portal.Settings`.
- `xdg-desktop-portal-gtk` does implement it, but the system `gtk.portal` has
  `UseIn=gnome`, so it is not selected when `XDG_CURRENT_DESKTOP=Hyprland`.
- As a result, GTK/Waybar cannot read the configured dark color scheme.

## Fix

`hyprland-portals.conf` keeps Hyprland as the default implementation but forces
the `Settings` interface to the GTK implementation. `portals/gtk.portal` is a
copy of the system file with `UseIn=gnome;Hyprland`, making the GTK portal
eligible in a Hyprland session.

Install with `make xdg-portal` (or `make linux-gui`), then set the color scheme
and restart the portal services:

```sh
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
systemctl --user restart xdg-desktop-portal.service xdg-desktop-portal-hyprland.service
```

## Verify

```sh
busctl --user introspect org.freedesktop.portal.Desktop \
  /org/freedesktop/portal/desktop | grep Settings
busctl --user call org.freedesktop.portal.Desktop \
  /org/freedesktop/portal/desktop org.freedesktop.portal.Settings Read \
  ss org.freedesktop.appearance color-scheme
```

The second command should return `v v u 1` (`1` = dark), and Waybar should log
`Received new appearance 'dark'` instead of the portal error.
