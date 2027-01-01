#!/usr/bin/env bash
# Which way of drawing is the fastest on this computer?
#
# Kontracut's window is drawn by the page engine that comes with it, and there are several ways in which a picture can go
# from that engine to the screen. This opens a small test window in one way after the other (about a minute and a half),
# counts the pictures, and copies the lines it found, so that they can be pasted to us.
#
# It needs an installed Kontracut (its engine is used), installs nothing, changes nothing, sends nothing anywhere, and
# takes its own files away at the end. What it reads of the computer: the graphics cards, the desktop's settings for
# drawing, and how busy the card is meanwhile.
#
#   curl -fsSL https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main/measure/measure.sh | bash

main() {
set -u
FROM="${MEASURE_FROM:-https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main/measure}"
SUMS="8cb25ec10cb37cd1cf14ef557371a1ba22abec4b17df1537c0ff93256b74a9de  window\n4c39501557ec9632d8c7a41689dfd9d362622c5f02f39ffbf647498fb26108e1  page.html\n"
LONG="${LONG:-1.6}"

T="$(mktemp -d "${TMPDIR:-/tmp}/kontracut-measure-XXXXXX")" || exit 1
OUT="$T/out.txt"; MOUNT=""; SMI=""
leave() {
  [ -n "$SMI" ] && kill "$SMI" 2>/dev/null
  [ -n "$MOUNT" ] && kill "$MOUNT" 2>/dev/null
  rm -rf "$T"
}
trap leave EXIT
say() { printf '%s\n' "$*" >> "$OUT"; }
stop() { printf '\n  %s\n\n' "$*"; exit 1; }

# The installed Kontracut.
share="${XDG_DATA_HOME:-$HOME/.local/share}"; app="${KONTRACUT:-}"
for f in "$share/kontracut/Kontracut.AppImage" "$share/bcut/BCUT.AppImage" "$share/kontracut/BCUT.AppImage" "$share/bcut/Kontracut.AppImage"; do
  [ -z "$app" ] && [ -f "$f" ] && app="$f"
done
if [ -z "$app" ]; then
  app="$(grep -hi '^Exec=.*\(kontracut\|bcut\)[^/]*\.AppImage' "$share"/applications/*.desktop 2>/dev/null | head -1 | sed 's/^Exec=//; s/^"\([^"]*\)".*/\1/; s/ %.*//')"
fi
[ -f "$app" ] || stop "Kontracut was not found on this computer."

# A running Kontracut would take part of the card's time.
runs() { readlink /proc/[0-9]*/exe 2>/dev/null | grep -q '/usr/bin/bcut$'; }
if [ -z "${KONTRACUT:-}" ] && runs; then
  printf '\n  Please close Kontracut. This goes on by itself.\n'
  while runs; do sleep 1; done; sleep 1
fi

for f in window page.html; do
  if [ -f "$FROM/$f" ]; then cp "$FROM/$f" "$T/$f"; else curl -fsSL --retry 3 -o "$T/$f" "$FROM/$f" || stop "No way to fetch $f. Is there an internet connection?"; fi
done
(cd "$T" && printf '%b' "$SUMS" | sha256sum -c --quiet >/dev/null 2>&1) || [ -n "${MEASURE_FROM:-}" ] || stop "What was fetched is not whole. Please try once more."
chmod +x "$T/window"

"$app" --appimage-mount > "$T/mount" 2>/dev/null & MOUNT=$!
for _ in $(seq 60); do M="$(head -1 "$T/mount" 2>/dev/null)"; [ -n "$M" ] && [ -d "$M/usr/lib" ] && break; sleep 0.1; done
if [ ! -d "${M:-}/usr/lib" ]; then # no FUSE here: the file unpacks itself
  kill "$MOUNT" 2>/dev/null; MOUNT=""; (cd "$T" && "$app" --appimage-extract > /dev/null 2>&1); M="$T/squashfs-root"
fi
[ -d "$M/usr/lib" ] || stop "Kontracut's file could not be opened."

# The engine finds everything the way it does in Kontracut (see AppRun in its file).
inside() (
  cd "$M/usr" || exit 1
  this_dir="$M"; export APPDIR="$M"
  for hook in "$M"/apprun-hooks/*.sh; do . "$hook" >/dev/null 2>&1; done
  export LD_LIBRARY_PATH="$M/usr/lib:$M/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  exec env "$@"
)

short() { tr -s ' \t\n' ' ' | sed 's/^ //; s/ $//'; }
card() { # how busy the card was: the lines of nvidia-smi
  awk -F', *' 'NF >= 4 { s[$1]++; if ($2 > a) a = $2; if (b == "" || $2 < b) b = $2; if ($3 > c) c = $3; u += $4; n++ }
    END { if (n) { for (k in s) if (s[k] > m) { m = s[k]; p = k } printf " | gpu %s %d-%d MHz, memory %d MHz, busy %d%%", p, b, a, c, u / n } }' "$1" 2>/dev/null
}

say "kontracut measure 1 · $(basename "$app") · $(uname -r | cut -c1-40)"
if command -v hyprctl >/dev/null 2>&1 && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
  say "hyprland: $(hyprctl version 2>/dev/null | grep -im1 -o 'hyprland [0-9][^ ]*\|tag: [^ ,]*' | short)"
  say "screens: $(hyprctl monitors -j 2>/dev/null | grep -E '"(width|height|refreshRate|scale|vrr|activelyTearing|currentFormat|directScanoutTo|solitary)"' | tr -d '",' | short)"
  o=""; for k in misc:vrr misc:vfr render:direct_scanout render:explicit_sync render:new_render_scheduling render:cm_enabled decoration:blur:enabled decoration:blur:size decoration:blur:passes decoration:blur:xray decoration:blur:new_optimizations decoration:active_opacity decoration:inactive_opacity decoration:shadow:enabled decoration:rounding cursor:no_hardware_cursors general:allow_tearing opengl:nvidia_anti_flicker animations:enabled; do
    v="$(hyprctl getoption "$k" 2>/dev/null | head -1 | sed 's/^[a-z]*: *//')"; case "$v" in *"no such"*|"") ;; *) o="$o ${k##*:}=$v";; esac
  done; say "settings:$o"
fi
say "desktop: ${XDG_CURRENT_DESKTOP:-?} ${XDG_SESSION_TYPE:-?} · words: $(env | grep -E '^(GBM_|__GL|__NV|__EGL|WLR_|AQ_|LIBVA|WEBKIT|GDK_|EGL|MESA|DRI_|NVD_)' | sort | short)"
d=""; for s in /sys/class/drm/card*-*/status; do [ "$(cat "$s" 2>/dev/null)" = connected ] && { c="$(basename "$(dirname "$s")")"; d="$d $c($(basename "$(readlink -f "/sys/class/drm/${c%%-*}/device/driver" 2>/dev/null)"))"; }; done
say "plugged into:$d · $(ls /usr/lib/libnvidia-egl-wayland* /usr/lib64/libnvidia-egl-wayland* 2>/dev/null | xargs -rn1 basename | grep -v '\.so\.[0-9]*$\|\.so$' | sort -u | short)"
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>/dev/null | head -2 | short >> "$OUT"; echo >> "$OUT"
  timeout 1.4 nvidia-smi --query-gpu=pstate,clocks.sm,clocks.mem,utilization.gpu --format=csv,noheader,nounits -lms 250 > "$T/gpu" 2>/dev/null
  say "before$(card "$T/gpu")"
fi

A="WEBKIT_FORCE_DMABUF_RENDERER=1"; C="WEBKIT_FORCE_VBLANK_TIMER=1"; F="__GL_MaxFramesAllowed=1"; E="__NV_DISABLE_EXPLICIT_SYNC=1"
M1="WEBKIT_DMABUF_RENDERER_FORCE_SHM=1"; P="WEBKIT_SKIA_ENABLE_CPU_RENDERING=1"; X="GDK_BACKEND=x11"; D="FEATURES=UseDamagingInformationForCompositing=on"
MESA="__EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json"
WAYS=(
  "now|1440 900|$A $C $F $E $D"
  "now, only pictures|1440 900|$A $C $F $E $D PAGE=#light"
  "now, small|440 280|$A $C $F $E $D"
  "sync|1440 900|$A $C $F $D"
  "frames|1440 900|$A $C $E $D"
  "sync, frames|1440 900|$A $C $D"
  "own beat|1440 900|$A $F $E $D"
  "painted by the processor|1440 900|$A $C $F $E $P $D"
  "memory|1440 900|$A $C $F $E $M1 $D"
  "memory, painted by the processor|1440 900|$A $C $F $E $M1 $P $D"
  "x11|1440 900|$X $A $C $F $D"
  "x11, memory|1440 900|$X $A $C $F $M1 $D"
  "opaque|1440 900|$A $C $F $E $D OPAQUE=1"
  "nothing set|1440 900|"
  "no card|1440 900|WEBKIT_DISABLE_DMABUF_RENDERER=1 $C"
  "mesa|1440 900|$MESA $C $D"
  "now, again|1440 900|$A $C $F $E $D"
)
n=0; all=${#WAYS[@]}
printf '\n  Please do not touch the mouse or the keyboard. Windows open and close by themselves.\n\n'
for way in "${WAYS[@]}"; do
  n=$((n + 1)); IFS='|' read -r name size words <<< "$way"
  if [ -n "${ONLY:-}" ]; then case ",$ONLY," in *",$n,"*) ;; *) continue;; esac; fi
  printf '\r  %d / %d ' "$n" "$all"; page=""; case "$words" in *PAGE=#light*) page="#light";; esac
  if command -v nvidia-smi >/dev/null 2>&1; then nvidia-smi --query-gpu=pstate,clocks.sm,clocks.mem,utilization.gpu --format=csv,noheader,nounits -lms 300 > "$T/gpu" 2>/dev/null & SMI=$!; fi
  # shellcheck disable=SC2086
  inside $words timeout -k 2 16 "$T/window" "file://$T/page.html$page" $size "$LONG" > "$T/said" 2> "$T/wrong"; code=$?
  [ -n "$SMI" ] && { kill "$SMI" 2>/dev/null; wait "$SMI" 2>/dev/null; SMI=""; }
  line="$(grep -a '^ | ' "$T/said" | head -1)"
  [ -z "$line" ] && line=" | nothing came (exit $code) $(grep -aiE 'error|fail|protocol' "$T/wrong" | tail -2 | short | cut -c1-220)"
  say "$n $name$line$(card "$T/gpu")"
  sleep 0.3
done

printf '\r  %d / %d  done\n\n' "$all" "$all"
cat "$OUT"; echo
copied=""
if [ -n "${WAYLAND_DISPLAY:-}" ] && command -v wl-copy >/dev/null 2>&1; then wl-copy < "$OUT" && copied=1
elif command -v xclip >/dev/null 2>&1; then xclip -selection clipboard < "$OUT" && copied=1
elif command -v xsel >/dev/null 2>&1; then xsel -ib < "$OUT" && copied=1; fi
if [ -n "$copied" ]; then printf '  DONE. The lines are copied: press Ctrl+V in the chat.\n\n'; else printf '  DONE. Please mark the lines above, copy them, and paste them in the chat.\n\n'; fi
}

# In one piece, so that half a download does nothing, and with nothing to read from the pipe it came through.
main < /dev/null
