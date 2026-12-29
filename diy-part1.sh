#!/usr/bin/env bash
# OpenWrt DIY script part 1: run before feeds update.
set -euo pipefail

# Add optional third-party feeds here only after verifying that they support
# the selected LEDE source revision. Do not add feeds blindly: package ABI and
# LuCI branch mismatches can break the build.
