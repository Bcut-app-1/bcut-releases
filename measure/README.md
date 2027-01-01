# Which way of drawing is the fastest on this computer?

Kontracut's window is drawn by the page engine that comes with it (WebKitGTK), and on Linux there are several ways in
which a picture can go from that engine to the screen. Which one is fast depends on the graphics card, its driver and
the desktop. When Kontracut feels slow, this finds out where the time goes:

```bash
curl -fsSL https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main/measure/measure.sh | bash
```

A small test window opens and closes some fifteen times, for about a minute and a half. At the end the lines it found are
copied: paste them into a message to us.

It uses the engine of the installed Kontracut. It installs nothing, changes nothing and sends nothing anywhere, and takes
its own files away at the end. What it reads of the computer: the names of the graphics cards, the desktop's settings for
drawing, and how busy the card is meanwhile. All of it stands in the lines that are copied.

`window.c` is the source of `window`, built with

```bash
gcc -O2 -rdynamic window.c -o window $(pkg-config --cflags --libs gtk+-3.0 webkit2gtk-4.1 wayland-client) -ldl
```

## How to read a line

`1 now | moves 58/s (21) page 6.1 card 2.0 desktop 4.3 window 0.9+0.3+1.2 cpu 31 (...) | paints ... | gpu P5 ...`

- `moves`: pictures that the engine only puts together anew (a fade); `paints`: pictures whose content changes, too.
- `58/s (21)`: so many pictures a second, and the longest time between two of them, in ms.
- Then, in ms, where the time of one picture goes (the middle of all): `page` until the page's process hands it over, `card`
  until the card has finished it, `desktop` until the desktop has shown the one before, `window` what the window itself needs
  (to begin, to draw, to give away).
- `cpu`: the processor time of all parts, 100 = one core; `gpu`: what the card did meanwhile.
