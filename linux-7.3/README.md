# Linux 7.3 on agassi

Base: `msm89x7-mainline/linux`, branch `barni2000/msm89x7/7.3-develop`, commit
`c305af3802df` (version 7.3.11). The branch is rebased upstream, so that exact
commit may no longer be there; the patches have only been applied to it.

```sh
git apply patches/*.patch
cp config .config
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig Image.gz vmlinuz.efi dtbs modules
```

| Patch | What | Tried on the tablet |
|---|---|---|
| 0001 iio qcom_smgr | accelerometer on the older ADSP, sampling rate | rotation works |
| 0002 agassi device tree | red and green LEDs, charger limits (no charging below 0 C, lower current when cool), touchscreen as wake source, backlight node | LEDs appear; charging limits, tap to wake and backlight node not tested |
| 0003 cyttsp5 | longer reset and retry when the touch controller stays mute at boot (its supplies are always on, so this does not cut power) | recovered it on the boot it was tried |

This tablet currently boots through U-Boot, which passes its own device tree:
0002 only takes effect if the boot image carries the DTB built from it.
