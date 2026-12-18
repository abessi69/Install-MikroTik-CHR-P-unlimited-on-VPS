#!/bin/bash -e
# mikrotik-chr-installer.sh
# Purpose: convert the running Ubuntu VPS into MikroTik CHR (system disk is overwritten, no backup).

echo
echo "=== MikroTik CHR Installer ==="
echo

VERSION="${VERSION:-7.25.3}"
BASE="https://github.com/elseif/MikroTikPatch/releases/download"

# The x86 image is split into UEFI / Legacy-BIOS files, and arm64 uses its own release tag.
# Pick the file matching this machine before downloading anything.
case "$(uname -m)" in
  x86_64|amd64)
    if [ -d /sys/firmware/efi ]; then
      IMAGE_URL="${BASE}/${VERSION}/chr-${VERSION}.img.zip"            # UEFI
    else
      IMAGE_URL="${BASE}/${VERSION}/chr-${VERSION}-legacy-bios.img.zip" # Legacy BIOS
    fi
    ;;
  aarch64|arm64)
    IMAGE_URL="${BASE}/${VERSION}-arm64/chr-${VERSION}-arm64.img.zip"
    ;;
  *)
    echo "Unsupported architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

echo "IMAGE_URL is $IMAGE_URL"
sleep 3

# NOTE: this .img.zip is a real ZIP archive (PK header), unlike the official
# MikroTik .img.zip which is gzip data with a .zip name. So `gunzip` will not work here.
command -v unzip >/dev/null 2>&1 || command -v python3 >/dev/null 2>&1 || {
  echo "Need 'unzip' or 'python3' to extract the image. Install one first, e.g.: apt-get install -y unzip" >&2
  exit 1
}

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
