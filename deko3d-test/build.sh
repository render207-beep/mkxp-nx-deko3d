#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
DKP=/opt/devkitpro
mkdir -p build/romfs
$DKP/tools/bin/uam -s vert -o build/romfs/vsh.dksh ../shader/deko3d/simple.vert.glsl
$DKP/tools/bin/uam -s frag -o build/romfs/fsh.dksh ../shader/deko3d/simple.frag.glsl
$DKP/devkitA64/bin/aarch64-none-elf-g++ \
  -march=armv8-a+crc+crypto -mtune=cortex-a57 -mtp=soft -fPIE \
  -O2 -Wall -std=gnu++17 -D__SWITCH__ -I$DKP/libnx/include \
  -specs=$DKP/libnx/switch.specs main.cpp \
  -L$DKP/libnx/lib -ldeko3dd -lnx -o build/test.elf
$DKP/tools/bin/nacptool --create "Prueba deko3d" "mkxp-z" "0.1" build/test.nacp
$DKP/tools/bin/elf2nro build/test.elf build/deko3d-test.nro --nacp=build/test.nacp --romfsdir=build/romfs
