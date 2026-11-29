#!/bin/bash

sdir=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

source $sdir/secrets.sh

ln -sf /usr/share/zoneinfo/America/Los_Angeles /etc/localtime

hwclock --systohc

# cat <<EOF > /etc/locale.gen
# en_US.UTF-8 UTF-8
# EOF

locale-gen

# cat <<EOF > /etc/locale.conf
# LANG=en_US.UTF-8
# EOF
#
useradd -m dmr

# cat <<EOF > /etc/sudoers.d/00_wheel
# %wheel ALL=(ALL:ALL) NOPASSWD: ALL
# EOF

usermod dmr -G wheel

chpasswd <<EOF
$userpass
EOF

# mkdir -p /root/.ssh
# cat <<EOF > /root/.ssh/authorized_keys
# ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBC9e2ni1cJydyPJwntzUGc9Nni06SYBsElO+iWt5yIS1VcrC8mptl9kQ52/EN7uN6GWSZxQ+99lQ6uSgYehu95A= dmr@qlap
# EOF
#
# mkdir -p /home/dmr/.ssh
# cat <<EOF > /home/dmr/.ssh/authorized_keys
# ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBC9e2ni1cJydyPJwntzUGc9Nni06SYBsElO+iWt5yIS1VcrC8mptl9kQ52/EN7uN6GWSZxQ+99lQ6uSgYehu95A= dmr@qlap
# EOF

systemctl enable sshd
systemctl enable iwd

systemctl enable systemd-resolved

# ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
echo 'chroot done'
