# Kontracut downloads

Kontracut is a video editor. This repository holds its downloads and the update feeds that
installed copies read; the source code is developed elsewhere.

Up to version 0.1.0-beta.4 it was called BCUT. It is the same app, and a copy that is installed
under the former name updates itself.

| | |
| --- | --- |
| Linux | [**Download Kontracut 0.1.0-beta.10**](#pieces) (121 MB) |
| Windows 10 and 11 | [**Download Kontracut 0.1.0-beta.10**](windows/Kontracut-0.1.0-beta.10-setup.exe?raw=true) (61 MB) |

> **Beta.** Kontracut is young, so expect a rough edge here and there. Every copy updates
> itself: it checks for a new version when it starts and every few hours, downloads it in
> the background, checks its signature, and installs it when you close Kontracut. Nothing needs
> reinstalling.

## Linux: Ubuntu 24.04 or newer, Arch, CachyOS and others as recent

**In one line in a terminal**, also when Kontracut is installed already and does not open, or to have
the newest version at once:

```bash
curl -fsSL https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main/linux/get.sh | bash
```

It brings the newest version, checks it, puts it in the place of the one that is there, and opens it.
Films and settings stay as they are.

**Or by hand:**

<a name="pieces"></a>
The file is larger than GitHub lets a file be, so it lies here in 3 pieces. Two lines in a terminal join and
check them:

```bash
curl -fL "https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main/linux/Kontracut-0.1.0-beta.10.AppImage.[1-3]" > Kontracut.AppImage
echo "9863febd0955e27066d3023bf480a0919a731f91a14d7a12f5a4bcfeda6e8de2  Kontracut.AppImage" | sha256sum -c && chmod +x Kontracut.AppImage
```

They make `Kontracut.AppImage`, which can be opened at once.

1. Download the file above.
2. Double-click it in the Downloads folder. If the computer asks whether it may run, say yes.
   If nothing happens: right-click it → Properties → Permissions → **Is executable**, and
   double-click it again.
3. Press **Install**. Kontracut stands on the desktop and in the menu, and the downloaded file is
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
3. Press **Install**. Kontracut opens by itself, and its sign stands on the desktop. FFmpeg is inside.

## Checking a download

`SHA256SUMS.txt` lists the SHA-256 of every file, and the feeds in `updates/` hold the
signatures that Kontracut itself checks.

## Free software inside

The downloads contain free software such as FFmpeg and, for Linux, WebKitGTK and GStreamer,
each under its own licence. The Linux file lists every one of them with a link to its exact
source code in `usr/share/doc/kontracut/SOURCES.md`. To read it:

```bash
./Kontracut-0.1.0-beta.10.AppImage --appimage-extract usr/share/doc/kontracut
```

`models/` holds EdgeTAM (Meta, Apache-2.0), DPDFNet (Ceva, Apache-2.0) and Depth Anything V2 Small
(Apache-2.0), unchanged, and the part of RIFE 4.25 lite (hzwer, MIT) that sees how everything moves:
Kontracut fetches the first when somebody asks for the finer way of cutting a figure out of a film,
the second when somebody makes a voice clear, the third when somebody gives a picture depth, the
fourth when somebody wants real slow motion. Their licences lie beside them.

---

<div dir="rtl">

# הורדת Kontracut

‏Kontracut הוא עורך וידאו. במאגר הזה נמצאים רק קובצי ההורדה ועדכוני הגרסאות שהתוכנה
המותקנת קוראת.

עד גרסה 0.1.0-beta.4 קראו לו BCUT. זו אותה תוכנה, ומי שהתקין אותה בשם הקודם מתעדכן לבד.

| | |
| --- | --- |
| לינוקס | [**הורדת Kontracut 0.1.0-beta.10**](#pieces-he) (121 מ״ב) |
| Windows 10 ו־11 | [**הורדת Kontracut 0.1.0-beta.10**](windows/Kontracut-0.1.0-beta.10-setup.exe?raw=true) (61 מ״ב) |

> **בטא.** ‏Kontracut עוד צעיר, ולכן פה ושם יכולה להיות תקלה. כל עותק מתעדכן לבד: הוא בודק
> אם יש גרסה חדשה כשהוא נפתח וכל כמה שעות, מוריד אותה ברקע, בודק את החתימה שלה ומתקין
> אותה כשסוגרים את Kontracut. לא צריך להתקין מחדש.

## לינוקס: Ubuntu 24.04 ומעלה, Arch, CachyOS והפצות עדכניות אחרות

**בשורה אחת במסוף**, גם כש־Kontracut כבר מותקן ולא נפתח, או כשרוצים את הגרסה החדשה מיד:

```bash
curl -fsSL https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main/linux/get.sh | bash
```

השורה מביאה את הגרסה החדשה, בודקת אותה, שמה אותה במקום הקודמת ופותחת אותה. הסרטונים וההגדרות
נשארים כמו שהם.

**או ביד:**

<a name="pieces-he"></a>
הקובץ גדול ממה ש־GitHub מקבל, ולכן הוא מונח כאן ב־3 חלקים. שתי שורות במסוף מחברות אותם ובודקות
את הקובץ:

```bash
curl -fL "https://raw.githubusercontent.com/Bcut-app-1/bcut-releases/main/linux/Kontracut-0.1.0-beta.10.AppImage.[1-3]" > Kontracut.AppImage
echo "9863febd0955e27066d3023bf480a0919a731f91a14d7a12f5a4bcfeda6e8de2  Kontracut.AppImage" | sha256sum -c && chmod +x Kontracut.AppImage
```

כך נוצר `Kontracut.AppImage`, ואפשר לפתוח אותו מיד.

1. מורידים את הקובץ שלמעלה.
2. לוחצים עליו פעמיים בתיקיית ההורדות. אם המחשב שואל אם מותר להפעיל אותו, מאשרים. אם לא קורה
   כלום: לחיצה ימנית ← מאפיינים ← הרשאות ← **ניתן להפעלה**, ושוב לחיצה כפולה.
3. לוחצים על **התקנה**. ‏Kontracut נמצא על שולחן העבודה ובתפריט, והקובץ שהורד כבר לא נחוץ.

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
3. לוחצים על **התקנה**. ‏Kontracut נפתח לבד, והסמל שלו נמצא על שולחן העבודה. ‏FFmpeg כבר בפנים.

## תוכנות חופשיות שבפנים

הקבצים כוללים תוכנות חופשיות כמו FFmpeg, ובלינוקס גם WebKitGTK ו־GStreamer, כל אחת ברישיון
שלה. בתוך הקובץ ללינוקס, `usr/share/doc/kontracut/SOURCES.md` מפרט את כולן עם קישור לקוד המקור
המדויק.

</div>
