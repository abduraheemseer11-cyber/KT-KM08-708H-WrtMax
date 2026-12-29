#!/usr/bin/env bash
# OpenWrt DIY script part 2: run after feeds are installed.
set -euo pipefail

CONFIG_FILE="${CONFIG_FILE:-.config}"
[[ -f "$CONFIG_FILE" ]] || { echo "ERROR: $CONFIG_FILE not found" >&2; exit 1; }

set_config() {
    local key="$1" value="$2"
    if grep -qE "^${key}=" "$CONFIG_FILE"; then
        sed -i -E "s|^${key}=.*|${key}=${value}|" "$CONFIG_FILE"
    else
        sed -i "/^# ${key} is not set$/d" "$CONFIG_FILE"
        printf '%s=%s\n' "$key" "$value" >> "$CONFIG_FILE"
    fi
}

unset_config() {
    local key="$1"
    sed -i -E "/^${key}=.*$/d; /^# ${key} is not set$/d" "$CONFIG_FILE"
    printf '# %s is not set\n' "$key" >> "$CONFIG_FILE"
}

echo 'Applying KT KM08-708H community-board build configuration fixes...'

# The submitted configuration selects the community-used Raisecom MSG1500-X-00
# board profile for the KM08-708H build. Keep this mapping explicit and guarded.
EXPECTED='CONFIG_TARGET_ramips_mt7621_DEVICE_raisecom_msg1500-x-00'
if ! grep -q "^${EXPECTED}=y$" "$CONFIG_FILE"; then
    echo "ERROR: Expected target profile ${EXPECTED}=y is missing." >&2
    exit 1
fi

# Remove the duplicate Argon variant; retain the regular Argon theme.
unset_config 'CONFIG_PACKAGE_luci-theme-argon-mod'
set_config 'CONFIG_PACKAGE_luci-theme-argon' 'y'

# The supplied config requested 400 MB for a device with 128 MB flash.
# Use a conservative 104 MB rootfs budget; final image compatibility still
# depends on the board's actual partition map and bootloader.
set_config 'CONFIG_TARGET_ROOTFS_PARTSIZE' '104'

# Avoid forcing MIPS16, which can cause incompatibilities with some packages.
unset_config 'CONFIG_USE_MIPS16'

# Enable UPnP LuCI page and the rpcd modules needed by LuCI.
set_config 'CONFIG_PACKAGE_luci-app-upnp' 'y'
for module in file iwinfo rpcsys ucode; do
    set_config "CONFIG_PACKAGE_rpcd-mod-${module}" 'y'
done

echo 'DIY part 2 completed.'
