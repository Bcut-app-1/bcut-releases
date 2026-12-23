# BCUT downloads

BCUT is a video editor. This repository holds its downloads and the update feeds that
installed copies read; the source code is developed elsewhere.

**[Download BCUT 0.1.0-alpha.2 for Linux](linux/BCUT-0.1.0-alpha.2.AppImage?raw=true)** (98 MB)

> **Alpha.** These are early versions for testing, so expect rough edges. Every copy
> updates itself: it checks for a new version when it starts and every few hours,
> downloads it in the background, checks its signature, and installs it when you close
> BCUT. Nothing needs reinstalling.

## Linux (AppImage): Ubuntu 24.04 or newer, Arch, CachyOS and others as recent

1. Download the file above.
2. Put it where it can stay, for example a folder called `Applications` in your home
   folder. Updates replace this file in place.
3. Make it executable: right-click it → Properties → Permissions → **Is executable**,
   or in a terminal:

   ```bash
   chmod +x ~/Applications/BCUT-*.AppImage
   ```

4. Double-click it.

FFmpeg is inside, so nothing else has to be installed. If the file does not open, install
FUSE 3, which AppImages use:

```bash
sudo pacman -S --needed fuse3
```

On Ubuntu and Debian: `sudo apt install fuse3`.

## Checking a download

`SHA256SUMS.txt` lists the SHA-256 of every file, and `updates/preview.json` holds the
signature that BCUT itself checks.

## Free software inside

The download contains free software such as WebKitGTK, GStreamer and FFmpeg, each under its
own licence. Inside the file, `usr/share/doc/bcut/SOURCES.md` lists every one of them with a
link to its exact source code. To read it:

```bash
./BCUT-0.1.0-alpha.2.AppImage --appimage-extract usr/share/doc/bcut
```

---

<div dir="rtl">

# הורדת BCUT

BCUT היא תוכנה לעריכת וידאו. במאגר הזה נמצאים רק קובצי ההורדה ועדכוני הגרסאות שהתוכנה
המותקנת קוראת.

**[הורדת BCUT 0.1.0-alpha.2 ללינוקס](linux/BCUT-0.1.0-alpha.2.AppImage?raw=true)** (98 מ״ב)

> **אלפא.** אלה גרסאות מוקדמות לבדיקה, ולכן ייתכנו תקלות. כל עותק מתעדכן לבד: הוא בודק
> אם יש גרסה חדשה כשהוא נפתח וכל כמה שעות, מוריד אותה ברקע, בודק את החתימה שלה ומתקין
> אותה כשסוגרים את BCUT. לא צריך להתקין מחדש.

## לינוקס (AppImage): Ubuntu 24.04 ומעלה, Arch, CachyOS והפצות עדכניות אחרות

1. הורידו את הקובץ שלמעלה.
2. שימו אותו במקום קבוע, למשל בתיקייה `Applications` בתיקיית הבית. העדכונים מחליפים את
   הקובץ הזה במקומו.
3. סמנו אותו כקובץ הפעלה: לחיצה ימנית ← מאפיינים ← הרשאות ← **ניתן להפעלה**, או בטרמינל:

   ```bash
   chmod +x ~/Applications/BCUT-*.AppImage
   ```

4. לחצו עליו פעמיים.

‏FFmpeg כבר בפנים, ולא צריך להתקין שום דבר נוסף. אם הקובץ לא נפתח, התקינו את FUSE 3,
שבו משתמשים קובצי AppImage:

```bash
sudo pacman -S --needed fuse3
```

ב־Ubuntu וב־Debian: `sudo apt install fuse3`.

## תוכנות חופשיות שבפנים

הקובץ כולל תוכנות חופשיות כמו WebKitGTK, ‏GStreamer ו־FFmpeg, כל אחת ברישיון שלה. בתוך
הקובץ, `usr/share/doc/bcut/SOURCES.md` מפרט את כולן עם קישור לקוד המקור המדויק.

</div>
