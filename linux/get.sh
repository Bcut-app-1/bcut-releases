#!/usr/bin/env bash
# Kontracut for Linux in one line: brings the newest version, checks it, and puts it where Kontracut lies on this computer.
# Whoever has none yet finds it among their downloads; it opens, and installs itself from there.
#
#   curl -fsSL https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main/linux/get.sh | bash
#
# Films, settings and everything that was made with Kontracut lie somewhere else and stay as they are. A Kontracut that is open
# is closed for it; its film has been saved all the while. KONTRACUT_OPEN=no: it is not opened afterwards.
set -euo pipefail

say() { printf '%s\n' "$*"; }
die() { printf 'Kontracut: %s\n' "$*" >&2; exit 1; }

# The ones that run out of this file, by their numbers.
open_from() {
  local p
  for p in /proc/[0-9]*; do
    case $(readlink "$p/exe" 2>/dev/null || true) in */usr/bin/bcut | */usr/bin/bcut\ \(deleted\)) ;; *) continue ;; esac
    grep -qzxF "APPIMAGE=$1" "$p/environ" 2>/dev/null && printf '%s\n' "${p#/proc/}" || true
  done
}

# Everything is in here, so that half a script does nothing when the line breaks off.
main() {
  local base=https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main share=${XDG_DATA_HOME:-$HOME/.local/share} tool
  [ "$(uname -s) $(uname -m)" = "Linux x86_64" ] || die "this version is for Linux on x86_64 computers."
  for tool in curl sha256sum grep mktemp; do command -v "$tool" >/dev/null || die "$tool is needed for this, and it is not here."; done

  # The list of what there is: the part that speaks of Linux.
  local list version sum parts
  list=$(curl -fsSL --retry 3 "$base/updates/downloads.json" | tr -d ' \n') || die "the list of versions did not come. Is this computer online?"
  list=${list#*'"system":"linux"'}
  list=${list%%'"system":'*}
  version=$(grep -o '"version":"[^"]*"' <<<"$list" | head -n 1 | cut -d'"' -f4)
  sum=$(grep -o '"sha256":"[0-9a-f]\{64\}"' <<<"$list" | head -n 1 | cut -d'"' -f4)
  parts=$(grep -o "$base/linux/[A-Za-z0-9._-]*" <<<"$list")
  [ -n "$version" ] && [ -n "$sum" ] && [ -n "$parts" ] || die "the list of versions could not be read."

  # Where it lies, under its name or under its former one.
  local app='' there=yes f
  for f in "$share/kontracut/Kontracut.AppImage" "$share/bcut/BCUT.AppImage"; do
    if [ -f "$f" ]; then app=$f; break; fi
  done
  if [ -z "$app" ]; then
    there=no
    f=$(xdg-user-dir DOWNLOAD 2>/dev/null || true)
    [ -n "$f" ] && [ -d "$f" ] || f=$HOME
    app=$f/Kontracut.AppImage
  fi

  if [ -f "$app" ] && sha256sum -- "$app" | grep -q "^$sum "; then
    say "Kontracut $version is here already."
  else
    say "Kontracut $version"
    tmp=$(mktemp -d "$(dirname "$app")/.kontracut-new.XXXXXX") || die "there is no place to put it in $(dirname "$app")."
    trap 'rm -rf -- "$tmp"' EXIT
    local n=0 part
    for part in $parts; do
      n=$((n + 1))
      curl -fL --retry 3 --progress-bar -o "$tmp/$n" "$part" || die "it did not come whole. Run the line again."
      cat "$tmp/$n" >>"$tmp/app"
      rm -f "$tmp/$n"
    done
    echo "$sum  $tmp/app" | sha256sum -c --status || die "what came is not what was sent. Run the line again."
    chmod 755 "$tmp/app"
  fi

  # Whoever is open would only be woken, and not the new one.
  local pids i real
  real=$(readlink -f -- "$app" 2>/dev/null || printf "%s" "$app")
  pids=$(open_from "$real")
  if [ -n "$pids" ]; then
    say "Closing the one that is open."
    kill $pids 2>/dev/null || true
    for i in $(seq 1 40); do
      [ -n "$(open_from "$real")" ] || break
      if [ "$i" = 30 ]; then kill -KILL $(open_from "$real") 2>/dev/null || true; fi
      sleep 0.25
    done
  fi
  if [ -n "${tmp:-}" ]; then mv -f -- "$tmp/app" "$app"; fi

  if [ "${KONTRACUT_OPEN:-yes}" = no ]; then
    say "It lies in $app"
  else
    if [ $there = yes ]; then say "It is in its place, and opens now."; else say "It opens now, and installs itself from there."; fi
    # It goes on when the terminal is closed.
    cd "$HOME"
    setsid "$app" </dev/null >/dev/null 2>&1 &
  fi
}
main
