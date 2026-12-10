#!/bin/bash
set -euo pipefail

# ISO path
ISO="${1:-kova-amd64.hybrid.iso}"
OVMF="/usr/share/ovmf/OVMF.fd"

# Checking if the ISO is there, printing error and exiting if not :(
if [ ! -f "$ISO" ]; then
	echo "can't find $ISO - did the build finish???"
	exit 1
fi

# Arguments for command based on select statement below
# Default: KVM, 4GB RAM, 2 CPU cores, VirtIO VGA @1600x900, using ISO path
ARGS=(
	-enable-kvm
	-m 4G
	-smp 2
	-device virtio-vga,xres=1600,yres=900
	-cdrom "$ISO"
)

# UEFI or BIOS?
PS3="Boot mode (ooh fancy :P): "
select mode in "BIOS" "UEFI"; do
	case "$mode" in
		BIOS) break ;;
		UEFI) ARGS+=(-bios "$OVMF"); break ;;
		*) echo "Pick BIOS or UEFI:" ;;
	esac
done

# Run the virtual machine using QEMU
qemu-system-x86_64 "${ARGS[@]}"
