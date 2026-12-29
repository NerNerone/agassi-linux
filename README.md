# agassi-linux

Work in progress: mainline Linux on the Huawei MediaPad T3 10 (AGS-L09, `huawei-agassi`, Snapdragon 425 / MSM8917).

## Status

| Item | State |
|---|---|
| lk2nd (loaded with `fastboot boot`) | works |
| Linux 7.1.3 (`msm89x7-mainline`, tag `v7.1.3-r1`) | boots |
| Screen (framebuffer inherited from lk2nd) | works |
| eMMC | detected, all partitions listed |
| USB gadget | not working yet |
| Touch, Wi-Fi, GPU, audio, battery | not tested |

Tested only from RAM: nothing here has been flashed. Flashing needs a third-party unlocked bootloader, which this repo does not ship.

## Build

On an x86_64 host with Nix:

```sh
git -c core.symlinks=true clone https://github.com/msm8916-mainline/lk2nd.git
(cd lk2nd && nix-shell ../shell-lk2nd.nix --run 'make TOOLCHAIN_PREFIX=arm-none-eabi- lk2nd-msm8952 LK2ND_ADTBS="msm8917-huawei-agassi.dtb" LK2ND_COMPATIBLE="huawei,agassi"')

git -c core.symlinks=true clone --depth 1 --branch v7.1.3-r1 https://github.com/msm89x7-mainline/linux.git linux-msm89x7
nix-shell shell-kernel.nix --run ./build-kernel.sh
```

Tested with lk2nd commit `de1b35f4` and kernel commit `50f9719b`.

## Try it

From the unlocked bootloader's fastboot mode:

```sh
fastboot boot lk2nd/build-lk2nd-msm8952/lk2nd.img
fastboot boot boot-test.img
```

## Note on kernel size

lk2nd on msm8952 places the DTB at +0x3400000 while the kernel loads at +0x80000, so the arm64 `image_size` (including BSS) must stay below 0x3380000 bytes. A plain `defconfig` kernel is larger and dies silently; `build-kernel.sh` checks this.

## Credits

Device tree and panel driver by Vasiliy Doylov (NekoCWD); kernel by [msm89x7-mainline](https://github.com/msm89x7-mainline/linux); bootloader [lk2nd](https://github.com/msm8916-mainline/lk2nd).

## License

GPL-2.0.
