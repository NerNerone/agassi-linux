# agassi-linux

Work in progress: mainline Linux on the Huawei MediaPad T3 10 (AGS-L09, `huawei-agassi`, Snapdragon 425 / MSM8917).

Newer work, on Linux 7.3: see [linux-7.3/](linux-7.3/). The table below is from 7.1.

## Status

| Item | State |
|---|---|
| lk2nd flashed to `boot` | works |
| Linux 7.1.3 (`msm89x7-mainline`, tag `v7.1.3-r1`), loaded with `fastboot boot` | boots |
| Screen (framebuffer inherited from lk2nd) | works |
| eMMC | detected, all partitions listed |
| USB gadget (serial shell and network) | works |
| Touchscreen | events received (the driver logs errors at probe) |
| Battery / charger (SMB1360) | reports charge and status |
| Reboot to bootloader (`reboot-bootloader`) | works with lk2nd flashed |
| kexec | does not work: the new kernel stops before its first log line |
| Wi-Fi, GPU, native display driver, audio | not tested |

Flashing needs a third-party unlocked bootloader, which this repo does not ship. With it, the stock Android no longer boots: back up every partition first.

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

From the unlocked bootloader's fastboot mode (Volume Down + Power while plugging USB), after backing up `boot`:

```sh
fastboot flash boot lk2nd/build-lk2nd-msm8952/lk2nd.img
fastboot reboot                 # comes back in lk2nd
fastboot boot boot-test.img     # runs from RAM
```

A root shell is then on `/dev/ttyACM0`, and the tablet is `172.16.42.1` on the USB network. Run `reboot-bootloader` to get back to lk2nd.

## Note on kernel size

lk2nd on msm8952 places the DTB at +0x3400000 while the kernel loads at +0x80000, so the arm64 `image_size` (including BSS) must stay below 0x3380000 bytes. A plain `defconfig` kernel is larger and dies silently; `build-kernel.sh` checks this.

## Credits

Device tree and panel driver by Vasiliy Doylov (NekoCWD); kernel by [msm89x7-mainline](https://github.com/msm89x7-mainline/linux); bootloader [lk2nd](https://github.com/msm8916-mainline/lk2nd).

## License

GPL-2.0.
