# Cobalt Browser

Cobalt is a Linux Firefox fork for development work. It keeps Firefox compatibility while adding Cobalt branding and developer-focused interface improvements.

## Included changes

- GNOME/system colors for tabs, toolbars, panels, and Firefox Developer Tools
- Original Cobalt light and dark wallpapers for new-tab, home, and private-browsing pages
- Color-coded Network Monitor statuses: 200 remains green, 204 is teal, 4xx is red, and 5xx is orange-red
- Expanded Network Monitor request inspection and offline handling
- A Firefox-compatible user agent so Mozilla Accounts recognizes Cobalt as Firefox
- Linux portable-package installer and desktop launcher

## Build

Clone Mozilla Firefox, check out the source revision used by Cobalt, then apply the patches in order:

```sh
git clone https://github.com/mozilla-firefox/firefox.git
cd firefox
git am /path/to/cobalt-browser/patches/*.patch
cp /path/to/cobalt-browser/mozconfig cobalt/mozconfig
MOZCONFIG=cobalt/mozconfig ./mach build
MOZCONFIG=cobalt/mozconfig ./mach package
```

The second patch creates the remaining `cobalt/` build and installer files needed by the mozconfig.

## Install a package

```sh
sh installer/install.sh /path/to/cobalt-*.tar.xz
```

The installer places Cobalt under your XDG data directory and creates a launcher in your XDG bin directory. See `installer/RELEASE.md` for release and security-update notes.

Cobalt is based on Mozilla open-source technology and is not officially associated with Mozilla.
