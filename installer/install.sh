#!/bin/sh

set -eu

usage() {
  echo "Usage: $0 ARCHIVE.tar.xz"
  echo "       $0 --url PACKAGE_URL SHA256_URL"
}

fail() {
  echo "cobalt-install: $*" >&2
  exit 1
}

download_dir=""
archive_path=""

if [ "${1:-}" = "--url" ]; then
  [ "$#" -eq 3 ] || {
    usage
    exit 2
  }
  command -v curl >/dev/null 2>&1 || fail "curl is required for URL installs"
  download_dir=$(mktemp -d)
  archive_path="$download_dir/cobalt.tar.xz"
  curl --fail --location --output "$archive_path" "$2"
  command -v sha256sum >/dev/null 2>&1 || fail "sha256sum is required for checksum verification"
  curl --fail --location --output "$download_dir/cobalt.sha256" "$3"
  expected_hash=$(awk '{print $1; exit}' "$download_dir/cobalt.sha256")
  actual_hash=$(sha256sum "$archive_path" | awk '{print $1}')
  [ "$expected_hash" = "$actual_hash" ] || fail "package checksum does not match"
elif [ "$#" -eq 1 ]; then
  archive_path=$1
else
  usage
  exit 2
fi

[ -f "$archive_path" ] || fail "package not found: $archive_path"
tar -tf "$archive_path" >/dev/null 2>&1 || fail "package is not a readable tar archive"

data_root=${XDG_DATA_HOME:-"$HOME/.local/share"}
bin_root=${XDG_BIN_HOME:-"$HOME/.local/bin"}
install_root="$data_root/cobalt"
desktop_root="$data_root/applications"
launcher_path="$bin_root/cobalt"

if [ -e "$launcher_path" ] && [ ! -L "$launcher_path" ]; then
  fail "$launcher_path exists and is not a symbolic link"
fi

mkdir -p "$data_root" "$bin_root" "$desktop_root"
staging_root=$(mktemp -d "$data_root/.cobalt-install.XXXXXX")

cleanup() {
  [ -z "$download_dir" ] || rm -rf -- "$download_dir"
  [ ! -d "$staging_root" ] || rm -rf -- "$staging_root"
}
trap cleanup EXIT HUP INT TERM

tar -xJf "$archive_path" -C "$staging_root"
[ -x "$staging_root/cobalt/cobalt" ] || fail "archive does not contain cobalt/cobalt"

if [ -e "$install_root" ]; then
  previous_root="$data_root/cobalt.previous.$(date +%Y%m%d%H%M%S)"
  mv "$install_root" "$previous_root"
  echo "Previous installation moved to $previous_root"
fi
mv "$staging_root/cobalt" "$install_root"

ln -sfn "$install_root/cobalt" "$launcher_path"

desktop_path="$desktop_root/cobalt.desktop"
sed \
  -e "s|@EXEC@|$install_root/cobalt|g" \
  -e "s|@ICON@|$install_root/browser/chrome/icons/default/default128.png|g" \
  "$(dirname "$0")/cobalt.desktop.in" > "$desktop_path"
chmod 644 "$desktop_path"

command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$desktop_root" >/dev/null 2>&1 || true

echo "Cobalt installed in $install_root"
echo "Run $launcher_path or open Cobalt from the applications menu."
