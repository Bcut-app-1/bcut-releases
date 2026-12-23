# BCUT downloads

BCUT is a video editor. This repository holds its downloads and the update feeds that
installed copies read; the source code is developed elsewhere.

| | |
| --- | --- |
| Linux | [**Download BCUT 0.1.0-beta.1**](linux/BCUT-0.1.0-beta.1.AppImage?raw=true) (101 MB) |
| Windows 10 and 11 | [**Download BCUT 0.1.0-beta.1**](windows/BCUT-0.1.0-beta.1-setup.exe?raw=true) (40 MB) |

> **Beta.** BCUT is young, so expect a rough edge here and there. Every copy updates
> itself: it checks for a new version when it starts and every few hours, downloads it in
> the background, checks its signature, and installs it when you close BCUT. Nothing needs
> reinstalling.

## Linux: Ubuntu 24.04 or newer, Arch, CachyOS and others as recent

1. Download the file above.
2. Double-click it in the Downloads folder. If the computer asks whether it may run, say yes.
   If nothing happens: right-click it → Properties → Permissions → **Is executable**, and
   double-click it again.
3. Press **Install**. BCUT stands on the desktop and in the menu, and the downloaded file is
   not needed any more.

FFmpeg is inside, so nothing else has to be installed. If the file does not open, install
FUSE 3, which AppImages use:

```bash
sudo pacman -S --needed fuse3
```

On Ubuntu and Debian: `sudo apt install fuse3`.

## Windows 10 and 11

1. Download the file above and open it. If the browser asks whether to keep it, keep it.
2. Windows may show a blue window, because it does not know the maker yet: press **More info**
   and then **Run anyway**. (The certificate that takes this window away costs money every year.)
3. Press **Install**. BCUT opens by itself, and its sign stands on the desktop. FFmpeg is inside.

## Checking a download

`SHA256SUMS.txt` lists the SHA-256 of every file, and `updates/preview.json` holds the
signature that BCUT itself checks.

## Free software inside

The downloads contain free software such as FFmpeg and, for Linux, WebKitGTK and GStreamer,
each under its own licence. The Linux file lists every one of them with a link to its exact
source code in `usr/share/doc/bcut/SOURCES.md`. To read it:

```bash
./BCUT-0.1.0-beta.1.AppImage --appimage-extract usr/share/doc/bcut
```

`models/` holds EdgeTAM (Meta, Apache-2.0), unchanged: BCUT fetches it when somebody asks for
the finer way of cutting a figure out of a film.

---

<div dir="rtl">

# הורדת BCUT

‏BCUT היא תוכנה לעריכת וידאו. במאגר הזה נמצאים רק קובצי ההורדה ועדכוני הגרסאות שהתוכנה
המותקנת קוראת.

| | |
| --- | --- |
| לינוקס | [**הורדת BCUT 0.1.0-beta.1**](linux/BCUT-0.1.0-beta.1.AppImage?raw=true) (101 מ״ב) |
| Windows 10 ו־11 | [**הורדת BCUT 0.1.0-beta.1**](windows/BCUT-0.1.0-beta.1-setup.exe?raw=true) (40 מ״ב) |

> **בטא.** ‏BCUT צעירה, ולכן פה ושם עוד יכולה להיות תקלה. כל עותק מתעדכן לבד: הוא בודק
> אם יש גרסה חדשה כשהוא נפתח וכל כמה שעות, מוריד אותה ברקע, בודק את החתימה שלה ומתקין
> אותה כשסוגרים את BCUT. לא צריך להתקין מחדש.

## לינוקס: Ubuntu 24.04 ומעלה, Arch, CachyOS והפצות עדכניות אחרות

1. מורידים את הקובץ שלמעלה.
2. לוחצים עליו פעמיים בתיקיית ההורדות. אם המחשב שואל אם מותר להפעיל אותו, מאשרים. אם לא קורה
   כלום: לחיצה ימנית ← מאפיינים ← הרשאות ← **ניתן להפעלה**, ושוב לחיצה כפולה.
3. לוחצים על **התקנה**. ‏BCUT עומדת על שולחן העבודה ובתפריט, והקובץ שהורד כבר לא נחוץ.

‏FFmpeg כבר בפנים, ולא צריך להתקין שום דבר נוסף. אם הקובץ לא נפתח, מתקינים את FUSE 3,
שבו משתמשים קובצי AppImage:

```bash
sudo pacman -S --needed fuse3
```

ב־Ubuntu וב־Debian: `sudo apt install fuse3`.

## Windows 10 ו־11

1. מורידים את הקובץ שלמעלה ופותחים אותו. אם הדפדפן שואל אם לשמור אותו, בוחרים לשמור.
2. ייתכן ש־Windows יראה חלון כחול, כי הוא עוד לא מכיר את מי שהכין את התוכנה: לוחצים על
   **More info** (״מידע נוסף״) ואז על **Run anyway** (״הפעל בכל זאת״). האישור שמעלים את החלון
   הזה עולה כסף כל שנה.
3. לוחצים על **התקנה**. ‏BCUT נפתח לבד, והסמל שלו נמצא על שולחן העבודה. ‏FFmpeg כבר בפנים.

## תוכנות חופשיות שבפנים

הקבצים כוללים תוכנות חופשיות כמו FFmpeg, ובלינוקס גם WebKitGTK ו־GStreamer, כל אחת ברישיון
שלה. בתוך הקובץ ללינוקס, `usr/share/doc/bcut/SOURCES.md` מפרט את כולן עם קישור לקוד המקור
המדויק.

</div>
