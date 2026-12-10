#!/bin/sh
set -e

# ISO path
ISO="${1:-kova-amd64.hybrid.iso}"

# Checking if the ISO is there, printing error and exiting if not :(
if [ ! -f "$ISO" ]; then
	echo "can't find $ISO - did the build finish???"
	exit 1
fi

# Run the virtual machine using QEMU
# KVM enabled, 4GB RAM, 2 CPU cores, using VirtIO VGA @1600x900 with the ISO path
qemu-system-x86_64 \
	-enable-kvm \
	-m 4G \
	-smp 2 \
	-device virtio-vga,xres=1600,yres=900 \
	-cdrom "$ISO"
