#!/usr/bin/env bash
# Re-records assets/demo.gif from a real run: assets/demo/record.sh
#
# Needs Linux (a private mount shows the session at /home/dev, not a temp
# path; run as root or where `unshare -rm` works), python3, a release build
# of pare (cargo build --release), asciinema 2.4 (pip install asciinema==2.4.0)
# and agg 1.5 (cargo install --git https://github.com/asciinema/agg --tag v1.5.0).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
pare=${PARE_BIN:-$repo/target/release/pare}
for t in python3 asciinema agg unshare; do
  command -v "$t" >/dev/null || { echo "record.sh: $t is not installed" >&2; exit 1; }
done
[ -x "$pare" ] || { echo "record.sh: no pare at $pare (cargo build --release)" >&2; exit 1; }

home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
mkdir -p "$home/bin" && cp "$pare" "$home/bin/pare"
cp -r "$here/shop" "$home/shop" && cp "$here/demo.sh" "$home/demo.sh"
unshare_flags=-m; [ "$(id -u)" -eq 0 ] || unshare_flags=-rm

# The venv is built inside the mount so its paths read /home/dev/shop/.venv.
# shellcheck disable=SC2016 # $1 is the inner shell's argument
unshare $unshare_flags sh -ec '
  mkdir -p /home/dev && mount --bind "$1" /home/dev && cd /home/dev
  python3 -m venv shop/.venv && shop/.venv/bin/pip install -q pytest
  HOME=/home/dev TERM=xterm-256color SHELL=/bin/bash \
    asciinema rec -q --overwrite --cols 112 --rows 50 -c ./demo.sh /home/dev/demo.cast
' sh "$home"
agg --theme github-dark --font-size 15 --idle-time-limit 9 --last-frame-duration 4 \
  "$home/demo.cast" "$repo/assets/demo.gif"
echo "record.sh: wrote assets/demo.gif"
