#!/bin/bash

sdir=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

source $sdir/secrets.sh

mkfs.ext4 $target -F

mount $target /mnt

mkdir -p /mnt/etc/iwd
cat <<EOF > /mnt/etc/iwd/main.conf
[General]
EnableNetworkConfiguration=true

[Network]
NameResolvingService=systemd
EOF

# genfstab -U /mnt >> /mnt/etc/fstab
hduuid=$(lsblk -n -o PARTUUID $target)
echo "PARTUUID=${hduuid}"
cat <<EOF > /mnt/etc/fstab
UUID=$hduuid /               ext4            rw,relatime     0 1
EOF

cat <<EOF > /mnt/etc/locale.gen
en_US.UTF-8 UTF-8
EOF

cat <<EOF > /mnt/etc/locale.conf
LANG=en_US.UTF-8
EOF

cat <<EOF > /mnt/etc/hostname
$new_hostname
EOF

strap_pkgs=(
  base
  linux-t2
  linux-t2-headers
  apple-t2-audio-config
  apple-bcm-firmware-fetcher
  linux-firmware
  t2fanrd
  sudo
  git
  base-devel
  lvm2
  iwd
  vim
  openssh
)

echo ${strap_pkgs[@]}
pacstrap -K -C $sdir/pacman.conf /mnt ${strap_pkgs[@]}

cat <<EOF > /mnt/etc/sudoers.d/00_wheel
%wheel ALL=(ALL:ALL) NOPASSWD: ALL
EOF

mkdir -p /mnt/root/.ssh
cat <<EOF > /mnt/root/.ssh/authorized_keys
ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBC9e2ni1cJydyPJwntzUGc9Nni06SYBsElO+iWt5yIS1VcrC8mptl9kQ52/EN7uN6GWSZxQ+99lQ6uSgYehu95A= dmr@qlap
EOF

mkdir -p /mnt/home/dmr/.ssh
cat <<EOF > /mnt/home/dmr/.ssh/authorized_keys
ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBC9e2ni1cJydyPJwntzUGc9Nni06SYBsElO+iWt5yIS1VcrC8mptl9kQ52/EN7uN6GWSZxQ+99lQ6uSgYehu95A= dmr@qlap
EOF

mkdir -p /mnt/var/lib/iwd
cp -a /var/lib/iwd/. /mnt/var/lib/iwd/

# ALMOST END
echo 'CHROOT TIME'

cp $sdir/{secrets.sh,from-chroot.sh} /mnt/root/

arch-chroot -S /mnt /root/from-chroot.sh
