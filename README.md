# Kinesis Advantage 360 Pro ZMK Config

## Custom JIS layout

Use **firmware-no-clique** for the layout in this repository. Both halves
come from the same GitHub Actions artifact. The four layers in
[adv360.keymap](config/adv360.keymap) retain the bindings from
[5d43f47](https://github.com/saralilyb/Adv360-Pro-ZMK/commit/5d43f47).
The JSON files are editor data. The firmware builds from the keymap.

The board definitions come from [Kinesis V3.0 at 97f5d73](https://github.com/KinesisCorporation/Adv360-Pro-ZMK/tree/97f5d7394d36f60754a483bf5551e16d996fe406).
[west.yml](config/west.yml) pins its
[adv360-z3.5-2 engine](https://github.com/ReFil/zmk/commit/d93499bb877f2711989e6cbbe1feed9e9a792ca3).
Recheck that revision when syncing with Kinesis. The branch can advance
without a change to the configuration repo.

**firmware-clique** enables live editing over USB. In this build only,
Mod + 半/全 (top left) unlocks the editor. This uses the previously empty position
proposed in [#2](https://github.com/saralilyb/Adv360-Pro-ZMK/pull/2).
Edits saved on the keyboard can override bindings compiled into later
Clique builds. Keep a copy of any edits you want to preserve.

## Editing the layout

Edit [adv360.keymap](config/adv360.keymap) or use the
[ZMK keymap editor](https://nickcoutsos.github.io/keymap-editor/).
Inspect the diff before building, especially the conditional Mod + 半/全
binding. [Key positions](assets/key-positions.md) follow the split
keyboard's matrix order. The [ZMK documentation](https://zmk.dev/docs)
covers keycodes. Kinesis customizes the LED and power behavior in its
[firmware fork](#note).

## Building both halves

### GitHub Actions

In a fork with Actions enabled, push a commit. Open the successful
**Build** run for that push and download **firmware-no-clique**.
Unzip it before copying the files. For live editing, download
**firmware-clique** instead. Keep both files from a single artifact.

### Local container

Use Make and a running Podman or Docker engine that supports the
[ZMK ARM image](Dockerfile). Make prefers Podman when both are present.
Run `make` for both halves or `make clique` to enable live editing.
`make left` produces a single development image. Use a full pair for
upgrades.

Local and GitHub builds run the same [build script](bin/build.sh).
Use files in `firmware/` with the same UTC timestamp, commit and variant.
The final `-left.uf2` or `-right.uf2` identifies the module. A `dirty`
suffix on the revision means the local build includes uncommitted changes.

### Cleanup

`make clean_firmware` removes all UF2 files from `firmware/`. Keep any
rollback pair elsewhere. `make clean_image` removes the local build image.
`make clean` does both.

## Flashing firmware

Use a matched pair of custom UF2 files. The two drives have the same
name. Open only one at a time and keep USB connected while blue lights
flash. A normal update needs no settings reset.

1. Connect the left half directly to the computer with a USB data cable.
   Unplug the right half and switch its battery off (toward the port).
2. With a straightened paperclip, quickly double-click the recessed
   switch in the gap where **Delete, thumb Control and white Esc** meet.
   White flashes followed by solid green mean the drive is ready.
3. Copy only the left UF2 to the root of ADV360PRO. Wait for the blue
   flashes to stop and the drive to disappear. A macOS ejection warning
   at that point is normal.
4. Switch the left battery on (away from the port) before moving the
   cable to the right half. Tap left Fn every 20 seconds to keep it awake.
5. Double-click the right switch between **Enter, かな and black Esc**.
   Wait for green, copy only the right UF2 and let it finish as above.
6. Hold Mod. Both layer LEDs should turn green. Turn the right battery
   on before unplugging it. Connect left USB to test wired typing, then
   test wireless with both batteries on and USB unplugged.

If the right LEDs flash red, power both halves down, right first,
including USB. Wait five seconds. Power up left, wait five seconds, then
power up right. Recheck before considering a reset, which erases Bluetooth
pairings and on-device edits. See the [button photos and steps](https://kinesis-ergo.com/wp-content/uploads/Advantage360-Professional-Firmware-Update-Instructions-9.5.24-KB360-PRO.pdf#page=2)
and [Kinesis troubleshooting](https://kinesis-ergo.com/support/kb360pro/#troubleshooting).

## Layout checks

- Test 英数 and かな on the right thumb, both Esc keys, ¥ and ろ, then
  PgUp/PgDn on the left and Home/End on the right.
- Mod + PgUp and Mod + Home request the left and right bootloaders when
  the halves are linked. Mod + 1 through 5 selects a Bluetooth profile.
  **Mod + either Command key or 英数 clears the current pairing.**
- Mod + V is unassigned here. Identify the build by the commit in its
  file names. Leave the extended NKRO report enabled in the
  [left config](config/boards/arm/adv360/adv360_left_defconfig) for
  LANG1, LANG2, LANG3, INT_YEN and INT_RO.

### Verify the firmware generation on macOS

With the left half reconnected by USB, check its device release number.

```sh
ioreg -p IOUSB -r -n 'Adv360 Pro' -l | grep bcdDevice
```

Expect 773 (0x0305) for Zephyr 3.5. The previous Zephyr 3.2 build reports
770 (0x0302). [Zephyr encodes the major and minor versions](https://github.com/zmkfirmware/zephyr/blob/dacab4875df72109b96cc8977547a0dc04875bcd/include/zephyr/usb/usb_ch9.h#L259-L263)
in the [USB descriptor](https://github.com/zmkfirmware/zephyr/blob/dacab4875df72109b96cc8977547a0dc04875bcd/subsys/usb/device/usb_descriptor.c#L73-L76).
This check cannot identify the exact commit, keymap or right-hand build.

The halves still communicate by Bluetooth when the left uses USB.
If the right half alone drops out in both modes, check the link between
halves. If both work on USB and fail together wirelessly, check the
active profile and the host connection first.

## Battery reporting

By default reporting the battery level over BLE is disabled as this can cause some computers to spontaneously wake up repeatedly. If you'd like to enable this functionality change `CONFIG_BT_BAS=n` to  `CONFIG_BT_BAS=y` in [adv360_left_defconfig](/config/boards/arm/adv360/adv360_left_defconfig#L58).

## Modifier indicator color

The color of the CAPS/NUM/SCROLL LOCK indicator LEDs may be configured by specifying a hexadecimal RGB color code. For example, `CONFIG_ZMK_RGB_UNDERGLOW_MOD_COLOR=0xFF0000` would give red indicator colors. In order to set the indicator color on both modules, ensure that both [adv360_left_defconfig](/config/boards/arm/adv360/adv360_left_defconfig) and [adv360_right_defconfig](/config/boards/arm/adv360/adv360_right_defconfig) have been updated.

## Layer colors

A total of 32 layers are supported by ZMK, with the highest currently active layer displayed using the layer LEDs on each of the left and right modules. All possible colors are listed below; for the first 8 layers the same color is displayed on both modules. After that, only the right module color will cycle through until "rolling over", which will cause the left module color to change as well (and this then repeats). To avoid confusion, the black/off LED color is only used for layer 0.

| Layer # | L/R | Layer # | L/R | Layer # | L/R | Layer # | L/R |
| ---: | :---: | ---: | :---: | ---: | :---: | ---: | :---: |
| 0 | <img valign='middle' src='assets/swatches/000000.svg'/> <img valign='middle' src='assets/swatches/000000.svg'/> | 8 | <img valign='middle' src='assets/swatches/FFFFFF.svg'/> <img valign='middle' src='assets/swatches/0000FF.svg'/> | 16 | <img valign='middle' src='assets/swatches/0000FF.svg'/> <img valign='middle' src='assets/swatches/FF0000.svg'/> | 24 | <img valign='middle' src='assets/swatches/00FF00.svg'/> <img valign='middle' src='assets/swatches/00FFFF.svg'/> |
| 1 | <img valign='middle' src='assets/swatches/FFFFFF.svg'/> <img valign='middle' src='assets/swatches/FFFFFF.svg'/> | 9 | <img valign='middle' src='assets/swatches/FFFFFF.svg'/> <img valign='middle' src='assets/swatches/00FF00.svg'/> | 17 | <img valign='middle' src='assets/swatches/0000FF.svg'/> <img valign='middle' src='assets/swatches/FF00FF.svg'/> | 25 | <img valign='middle' src='assets/swatches/00FF00.svg'/> <img valign='middle' src='assets/swatches/FFFF00.svg'/> |
| 2 | <img valign='middle' src='assets/swatches/0000FF.svg'/> <img valign='middle' src='assets/swatches/0000FF.svg'/> | 10 | <img valign='middle' src='assets/swatches/FFFFFF.svg'/> <img valign='middle' src='assets/swatches/FF0000.svg'/> | 18 | <img valign='middle' src='assets/swatches/0000FF.svg'/> <img valign='middle' src='assets/swatches/00FFFF.svg'/> | 26 | <img valign='middle' src='assets/swatches/FF0000.svg'/> <img valign='middle' src='assets/swatches/FFFFFF.svg'/> |
| 3 | <img valign='middle' src='assets/swatches/00FF00.svg'/> <img valign='middle' src='assets/swatches/00FF00.svg'/> | 11 | <img valign='middle' src='assets/swatches/FFFFFF.svg'/> <img valign='middle' src='assets/swatches/FF00FF.svg'/> | 19 | <img valign='middle' src='assets/swatches/0000FF.svg'/> <img valign='middle' src='assets/swatches/FFFF00.svg'/> | 27 | <img valign='middle' src='assets/swatches/FF0000.svg'/> <img valign='middle' src='assets/swatches/0000FF.svg'/> |
| 4 | <img valign='middle' src='assets/swatches/FF0000.svg'/> <img valign='middle' src='assets/swatches/FF0000.svg'/> | 12 | <img valign='middle' src='assets/swatches/FFFFFF.svg'/> <img valign='middle' src='assets/swatches/00FFFF.svg'/> | 20 | <img valign='middle' src='assets/swatches/00FF00.svg'/> <img valign='middle' src='assets/swatches/FFFFFF.svg'/> | 28 | <img valign='middle' src='assets/swatches/FF0000.svg'/> <img valign='middle' src='assets/swatches/00FF00.svg'/> |
| 5 | <img valign='middle' src='assets/swatches/FF00FF.svg'/> <img valign='middle' src='assets/swatches/FF00FF.svg'/> | 13 | <img valign='middle' src='assets/swatches/FFFFFF.svg'/> <img valign='middle' src='assets/swatches/FFFF00.svg'/> | 21 | <img valign='middle' src='assets/swatches/00FF00.svg'/> <img valign='middle' src='assets/swatches/0000FF.svg'/> | 29 | <img valign='middle' src='assets/swatches/FF0000.svg'/> <img valign='middle' src='assets/swatches/FF00FF.svg'/> |
| 6 | <img valign='middle' src='assets/swatches/00FFFF.svg'/> <img valign='middle' src='assets/swatches/00FFFF.svg'/> | 14 | <img valign='middle' src='assets/swatches/0000FF.svg'/> <img valign='middle' src='assets/swatches/FFFFFF.svg'/> | 22 | <img valign='middle' src='assets/swatches/00FF00.svg'/> <img valign='middle' src='assets/swatches/FF0000.svg'/> | 30 | <img valign='middle' src='assets/swatches/FF0000.svg'/> <img valign='middle' src='assets/swatches/00FFFF.svg'/> |
| 7 | <img valign='middle' src='assets/swatches/FFFF00.svg'/> <img valign='middle' src='assets/swatches/FFFF00.svg'/> | 15 | <img valign='middle' src='assets/swatches/0000FF.svg'/> <img valign='middle' src='assets/swatches/00FF00.svg'/> | 23 | <img valign='middle' src='assets/swatches/00FF00.svg'/> <img valign='middle' src='assets/swatches/FF00FF.svg'/> | 31 | <img valign='middle' src='assets/swatches/FF0000.svg'/> <img valign='middle' src='assets/swatches/FFFF00.svg'/> |

## Changelog

The changelog for both the config repo and the underlying ZMK fork that the config repo builds against can be found [here](CHANGELOG.md).

## Beta testing

The Advantage 360 Pro is always getting updates and refinements. If you are willing to beta test you can follow [this guide from ZMK](https://zmk.dev/docs/features/beta-testing#testing-features) on how to change where your config repo points to. The `west.yml` file that is mentioned is located in config/. [This link](config/west.yml) can take you to the file. Typically you will only need to change the `revision: ` to match the beta branch. There is currently no beta branch available for testing.

Feedback on beta branches should be submitted as a GitHub issue on the base ZMK repository as opposed to this config repository.

In the event of a major update the beta branch may not be compatible with the current mainline version of the config repository. If this is the case it will be detailed here along with instructions on how to update.

## Note

By default this config repository references [a customised version of ZMK](https://github.com/ReFil/zmk/tree/adv360-z3.5-2) with Advantage 360 Pro specific functionality and changes over [base ZMK](https://github.com/zmkfirmware/zmk). The Kinesis fork is regularly updated to bring the latest updates and changes from base ZMK however will not always be completely up to date, some features such as new keycodes will not be immediately available on the 360 Pro after they are implemented in base ZMK.

Whilst the Advantage 360 Pro is compatible with base ZMK (The pull request to merge it can be seen [here](https://github.com/zmkfirmware/zmk/pull/1454) if you want to see how to implement it) some of the more advanced features (the indicator RGB leds) will not work, and Kinesis cannot provide customer service for usage of base ZMK. Likewise the ZMK community cannot provide support for either the Kinesis keymap editor, nor any usage of the Kinesis custom fork.

## Other support

Further support resources can be found on Kinesis.com:

* https://kinesis-ergo.com/support/kb360pro/#firmware-updates
* https://kinesis-ergo.com/support/kb360pro/#manuals

In the event of a hardware issue it may be necessary to open a support ticket directly with Kinesis as opposed to a GitHub issue in this repository.
* https://kinesis-ergo.com/support/kb360pro/#ticket
