# Install-MikroTik-CHR-P-unlimited-on-VPS

Convert a running Ubuntu VPS into MikroTik CHR 7.25.3 by overwriting the system disk with a CHR disk image, then rebooting into MikroTik.

> **Warning:** Running this script **completely erases the target disk**. No backup or snapshot is taken. Only run it on a VPS you are willing to lose, and record your IP address, netmask and gateway before you start.

## Quick Install

One command — downloads the installer script and the CHR image, installs any missing packages, converts the system and reboots. No confirmation or manual steps:

```bash
curl -fsSL https://raw.githubusercontent.com/abessi69/Install-MikroTik-CHR-P-unlimited-on-VPS/main/quick-install.sh | sudo bash
```

## نصب سریع

یک دستور — اسکریپت نصب‌کننده و ایمیج CHR را دانلود می‌کند، پکیج‌های لازم را نصب می‌کند، سیستم را تبدیل می‌کند و ریبوت می‌کند. بدون هیچ تأیید یا مرحله دستی:

```bash
curl -fsSL https://raw.githubusercontent.com/abessi69/Install-MikroTik-CHR-P-unlimited-on-VPS/main/quick-install.sh | sudo bash
```

## English

### What it does

1. Detects whether the VPS boots via UEFI or Legacy BIOS.
2. Downloads the matching MikroTik CHR 7.25.3 x86 image from the **Releases** section of this repository (`chr-7.25.3.img.zip` for UEFI, `chr-7.25.3-legacy-bios.img.zip` for Legacy BIOS).
3. Prints the detected network interface, IP address and gateway for your reference.
4. Writes the image to the disk that contains the running root filesystem (`/`).
5. Reboots the VPS into MikroTik CHR.

### Requirements

- x86_64 VPS running Ubuntu/Debian (ARM64 images are not included in this release)
- Root access (`sudo`)
- Internet access (the script downloads the CHR image from this repository's Releases)
- `wget` or `curl`, plus `unzip` or `python3` to extract the image (anything missing is installed automatically)
- VNC/console access to the VPS is strongly recommended
- Your IP address, netmask and default gateway written down before you start

### How to use

Download the installer script:

```bash
curl -sL -o mikrotik-chr-installer.sh https://raw.githubusercontent.com/abessi69/Install-MikroTik-CHR-P-unlimited-on-VPS/main/mikrotik-chr-installer.sh
```

(Recommended) Inspect the script before running it:

```bash
less mikrotik-chr-installer.sh
```

No manual preparation is needed: the script checks for `wget`/`curl`, `unzip`/`python3`, `ip`, `lsblk` and `findmnt`, and automatically installs anything missing with `apt-get` (Ubuntu/Debian) before downloading the image.

Run the installer as root:

```bash
sudo bash mikrotik-chr-installer.sh
```

The script detects the firmware type automatically, downloads the correct image, writes it to the system disk and reboots. The default MikroTik version is `7.25.3`; it can be overridden only if a matching release exists in this repository, for example:

```bash
VERSION=7.25.3 sudo -E bash mikrotik-chr-installer.sh
```

### After reboot

The script does **not** configure the MikroTik network automatically. After the VPS boots into MikroTik, connect via the VNC/console and set the address and gateway manually if needed (replace the placeholders with your values; the first Ethernet interface is usually `ether1`):

```text
/ip address add address=<IP>/<NETMASK> interface=ether1
/ip route add gateway=<GATEWAY>
```

Also set a strong admin password and review the enabled services (WinBox, SSH, Telnet) before exposing the router to the Internet.

### Notes

- This converts the **running** Ubuntu installation in place — the current OS and all data on the target disk are lost.
- Only x86_64 images are provided: UEFI (`chr-7.25.3.img.zip`) and Legacy BIOS (`chr-7.25.3-legacy-bios.img.zip`) in the `7.25.3` release.
- Make sure the VPS provider allows installing a custom disk image / changing the operating system.

---

## فارسی

### این اسکریپت چه کاری انجام می‌دهد

1. نوع بوت VPS (UEFI یا Legacy BIOS) را تشخیص می‌دهد.
2. ایمیج متناسب MikroTik CHR نسخه 7.25.3 برای معماری x86 را از قسمت **Releases** همین ریپو دانلود می‌کند (`chr-7.25.3.img.zip` برای UEFI و `chr-7.25.3-legacy-bios.img.zip` برای Legacy BIOS).
3. نام اینترفیس شبکه، آدرس IP و Gateway شناسایی‌شده را برای اطلاع شما چاپ می‌کند.
4. ایمیج را روی دیسکی که فایل‌سیستم ریشه (`/`) سیستم در حال اجرا روی آن است می‌نویسد.
5. VPS را ریبوت می‌کند تا با MikroTik CHR بالا بیاید.

### نیازمندی‌ها

- VPS از نوع x86_64 با سیستم‌عامل Ubuntu/Debian (ایمیج ARM64 در این ریلیز وجود ندارد)
- دسترسی root (با `sudo`)
- دسترسی به اینترنت (اسکریپت ایمیج CHR را از قسمت Releases همین ریپو دانلود می‌کند)
- ابزار `wget` یا `curl` و همچنین `unzip` یا `python3` برای استخراج ایمیج (اگر نباشند، به‌صورت خودکار نصب می‌شوند)
- دسترسی VNC/کنسول به VPS اکیداً توصیه می‌شود
- آدرس IP، نت‌ماسک و Gateway پیش‌فرض خود را قبل از شروع یادداشت کنید

### روش استفاده

اسکریپت نصب‌کننده را دانلود کنید:

```bash
curl -sL -o mikrotik-chr-installer.sh https://raw.githubusercontent.com/abessi69/Install-MikroTik-CHR-P-unlimited-on-VPS/main/mikrotik-chr-installer.sh
```

(توصیه می‌شود) قبل از اجرا، اسکریپت را بازبینی کنید:

```bash
less mikrotik-chr-installer.sh
```

نیازی به آماده‌سازی دستی نیست: اسکریپت وجود ابزارهای `wget`/`curl`، ‏`unzip`/`python3`، ‏`ip`، ‏`lsblk` و `findmnt` را بررسی می‌کند و هر چیزی را که کم باشد، قبل از دانلود ایمیج، به‌صورت خودکار با `apt-get` (اوبونتو/دبیان) نصب می‌کند.

نصب‌کننده را با دسترسی root اجرا کنید:

```bash
sudo bash mikrotik-chr-installer.sh
```

اسکریپت نوع فریمور را به‌صورت خودکار تشخیص می‌دهد، ایمیج درست را دانلود می‌کند، آن را روی دیسک سیستم می‌نویسد و ریبوت می‌کند. نسخه پیش‌فرض MikroTik برابر `7.25.3` است و فقط در صورتی می‌توان آن را تغییر داد که ریلیز متناظر در همین ریپو موجود باشد، برای مثال:

```bash
VERSION=7.25.3 sudo -E bash mikrotik-chr-installer.sh
```

### بعد از ریبوت

اسکریپت شبکه MikroTik را به‌صورت خودکار تنظیم نمی‌کند. بعد از اینکه VPS با MikroTik بالا آمد، از طریق VNC/کنسول وصل شوید و در صورت نیاز آدرس و Gateway را دستی تنظیم کنید (مقادیر داخل `< >` را با اطلاعات خودتان جایگزین کنید؛ اینترفیس اول اترنت معمولاً `ether1` است):

```text
/ip address add address=<IP>/<NETMASK> interface=ether1
/ip route add gateway=<GATEWAY>
```

همچنین یک رمز عبور امن برای مدیر تنظیم کنید و قبل از قرار دادن روتر روی اینترنت، سرویس‌های فعال (WinBox ،SSH ،Telnet) را بررسی کنید.

### نکات مهم

- این اسکریپت نصب فعلی اوبونتو را **درجا** تبدیل می‌کند — سیستم‌عامل فعلی و همه داده‌های روی دیسک مقصد از بین می‌روند.
- فقط ایمیج‌های x86_64 ارائه شده‌اند: نسخه UEFI‏ (`chr-7.25.3.img.zip`) و نسخه Legacy BIOS‏ (`chr-7.25.3-legacy-bios.img.zip`) در ریلیز `7.25.3`.
- مطمئن شوید ارائه‌دهنده VPS اجازه نصب ایمیج دیسک سفارشی / تغییر سیستم‌عامل را می‌دهد.
