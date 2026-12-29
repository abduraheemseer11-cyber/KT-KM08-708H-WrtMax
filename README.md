# KT KM08-708H – OpenWrt GitHub Actions Build

GitHub Actions project based on the supplied Actions-OpenWrt repository and its existing LEDE configuration.

## Important hardware note

The supplied `.config` selects:

```text
ramips / mt7621
CONFIG_TARGET_ramips_mt7621_DEVICE_raisecom_msg1500-x-00=y
```

This project intentionally retains that **community-used Raisecom MSG1500-X-00 board profile mapping** because a public project specifically titled `OpenWrt-KM08-708H-Actions` is also based on the MSG1500 family. This is **not an official OpenWrt device profile named KM08-708H**, and the CPU being MT7621 is not by itself proof of board compatibility.

Before flashing, verify that your exact router is the Mercury **KM08-708H** hardware revision and that its flash layout, Wi-Fi chips, Ethernet switch, bootloader, and recovery method match the board mapping used by this build. Do not flash this output to another KT model (for example DV01-901H or TI04-708H), nor to another Raisecom model, just because the SoC is similar.

**A successful GitHub Actions build does not prove that the image is safe to flash.** Do not upload an image through the stock web upgrade page unless you have confirmed that the image format and header are accepted by that exact bootloader. Keep a tested recovery method and a backup of the original firmware.

## Build configuration

- Source: `https://github.com/coolsnowwolf/lede`
- Branch: `master`
- Target: `ramips/mt7621`
- Selected profile: `raisecom_msg1500-x-00` (community board mapping; see warning above)
- Root filesystem size setting: 104 MB (reduced from the supplied 400 MB value)
- LuCI Argon theme retained; duplicate `argon-mod` theme disabled
- Existing package selections are preserved as much as possible

The build workflow validates that exactly one MT7621 device profile is selected, resolves `.config`, compiles, checks the target output directory, and uploads the firmware files plus SHA-256 checksums as a GitHub Actions artifact.

## Repository layout

```text
.
├── .config
├── .github
│   └── workflows
│       ├── build-openwrt.yml
│       └── update-checker.yml
├── LICENSE
├── README.md
├── diy-part1.sh
└── diy-part2.sh
```

## How to build

1. Create a new GitHub repository and upload all files from this project, including the hidden `.config` file and `.github` directory.
2. Open the repository's **Actions** tab.
3. Select **Build OpenWrt - KT KM08-708H**.
4. Click **Run workflow**. Leave SSH disabled unless you specifically need a temporary debug session.
5. Wait for the workflow to finish, then download the artifact named `KT-KM08-708H-OpenWrt-...` from the run summary.
6. Check `SHA256SUMS` before transferring files.

## Before any installation

- Confirm the board identity from the router label and board markings, not just the product family name.
- Confirm the exact bootloader and whether it expects a vendor-wrapped image, raw kernel/rootfs, UBI image, or another format.
- Confirm the partition table and image size against the actual device.
- Have serial/U-Boot or another proven recovery path. Do not experiment on your only working router.

## Build troubleshooting

- If a package symbol is unavailable in the current LEDE branch, review the first `make defconfig` warnings and remove/update only that package option; do not change the device profile to make the build pass.
- If the build reports root filesystem overflow, reduce optional packages. The original config contains many large services (including Python, qBittorrent and rclone-related options) and may exceed the available rootfs space even after correcting the 400 MB setting.
- The workflow retries a failed parallel compilation once in serial verbose mode. A failed serial build fails the workflow; it is not marked successful.

## Credits

- P3TERX Actions-OpenWrt project
- OpenWrt / LEDE project
- GitHub Actions

## License

MIT. See [LICENSE](LICENSE). Original copyright notices are retained.
