#!/bin/bash -e
# mikrotik-chr-installer.sh
# Purpose: convert the running Ubuntu VPS into MikroTik CHR (system disk is overwritten, no backup).

echo
echo "=== MikroTik CHR Installer ==="
echo

VERSION="${VERSION:-7.25.3}"
BASE="https://github.com/abessi69/Install-MikroTik-CHR-P-unlimited-on-VPS/releases/download"

# Fully automatic: if not root, re-run with sudo (when started from a script file).
if [ "$(id -u)" -ne 0 ] && [ -f "$0" ] && command -v sudo >/dev/null 2>&1; then
  echo "Not root - re-running with sudo..."
  exec sudo env VERSION="$VERSION" bash "$0" "$@"
fi
[ "$(id -u)" -eq 0 ] || { echo "Root access is required. Run: sudo bash $0" >&2; exit 1; }

# The x86 image is split into UEFI / Legacy-BIOS files.
# Pick the file matching this machine before downloading anything.
case "$(uname -m)" in
  x86_64|amd64)
    if [ -d /sys/firmware/efi ]; then
      IMAGE_URL="${BASE}/${VERSION}/chr-${VERSION}.img.zip"            # UEFI
    else
      IMAGE_URL="${BASE}/${VERSION}/chr-${VERSION}-legacy-bios.img.zip" # Legacy BIOS
    fi
    ;;
  *)
    echo "Unsupported architecture: $(uname -m) (this release only includes x86_64 images)" >&2
    exit 1
    ;;
esac

echo "IMAGE_URL is $IMAGE_URL"

# Check every required tool and auto-install whatever is missing (apt, Ubuntu/Debian).
PKGS=""
command -v wget >/dev/null 2>&1 || command -v curl >/dev/null 2>&1 || PKGS="$PKGS curl"
command -v unzip >/dev/null 2>&1 || command -v python3 >/dev/null 2>&1 || PKGS="$PKGS unzip"
command -v ip >/dev/null 2>&1 || PKGS="$PKGS iproute2"
command -v lsblk >/dev/null 2>&1 && command -v findmnt >/dev/null 2>&1 || PKGS="$PKGS util-linux"

if [ -n "$PKGS" ]; then
  echo "Installing missing packages:$PKGS"
  export DEBIAN_FRONTEND=noninteractive
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update
    apt-get install -y $PKGS
  else
    echo "apt-get not found. Install manually:$PKGS" >&2
    exit 1
  fi
fi

# Verify everything needed is available before touching the disk.
command -v wget >/dev/null 2>&1 || command -v curl >/dev/null 2>&1 || { echo "wget/curl still missing" >&2; exit 1; }
command -v unzip >/dev/null 2>&1 || command -v python3 >/dev/null 2>&1 || { echo "unzip/python3 still missing" >&2; exit 1; }
command -v ip >/dev/null 2>&1 || { echo "iproute2 still missing" >&2; exit 1; }
command -v lsblk >/dev/null 2>&1 || { echo "util-linux (lsblk) still missing" >&2; exit 1; }
command -v findmnt >/dev/null 2>&1 || { echo "util-linux (findmnt) still missing" >&2; exit 1; }

# NOTE: this .img.zip is a real ZIP archive (PK header), unlike the official
# MikroTik .img.zip which is gzip data with a .zip name. So `gunzip` will not work here.

if command -v wget >/dev/null 2>&1; then
  wget "$IMAGE_URL" -O chr.img.zip
else
  curl -fL -o chr.img.zip "$IMAGE_URL"
fi

if command -v unzip >/dev/null 2>&1; then
  unzip -p chr.img.zip > chr.img
else
  python3 -c "import zipfile,sys; z=zipfile.ZipFile(sys.argv[1]); n=[x for x in z.namelist() if x.lower().endswith('.img')][0]; open(sys.argv[2],'wb').write(z.read(n))" chr.img.zip chr.img
fi

# Target disk = disk holding the running Ubuntu root filesystem (the disk being converted).
# Fall back to the first disk from lsblk if it cannot be detected.
ROOT_SRC="$(findmnt -no SOURCE / 2>/dev/null || true)"
STORAGE="$(lsblk -no PKNAME "$ROOT_SRC" 2>/dev/null | head -n 1)"
[ -n "$STORAGE" ] || STORAGE="$(lsblk | grep disk | cut -d ' ' -f 1 | head -n 1)"
echo "STORAGE is $STORAGE"

ETH="$(ip route show default | sed -n 's/.* dev \([^\ ]*\) .*/\1/p')"
echo "ETH is $ETH"
ADDRESS="$(ip addr show "$ETH" | grep global | cut -d' ' -f 6 | head -n 1)"
echo "ADDRESS is $ADDRESS"
GATEWAY="$(ip route list | grep default | cut -d' ' -f 3)"
echo "GATEWAY is $GATEWAY"

sleep 5
dd if=chr.img of=/dev/$STORAGE bs=4M oflag=sync
sync

echo "Ok, reboot"
echo 1 > /proc/sys/kernel/sysrq
echo b > /proc/sysrq-trigger
