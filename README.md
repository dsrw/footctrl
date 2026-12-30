# footctrl

Custom firmware patch for the **original M-VAVE Chocolate** MIDI foot controller (USB/firmware name
"FootCtrl", JieLi AC636N; not the Chocolate Plus). It adds **state feedback**: apps like Loopy Pro send a CC
back when a control changes, and the pedal shows it on its 2-digit display.

## What it does

In **Manufacturer Control** mode (CubeSuite), the four switches send fixed CCs on channel 1, 127 on press and
0 on release (stock behaviour):

| Switch | Sends | Lit by incoming CC (value >= 64 = on, < 64 = off) | Segment |
|---|---|---|---|
| 1 | CC 20 | CC 20, channel 1 | upper-left of the left digit |
| 2 | CC 21 | CC 21, channel 1 | upper-right of the left digit |
| 3 | CC 22 | CC 22, channel 1 | upper-left of the right digit |
| 4 | CC 23 | CC 23, channel 1 | upper-right of the right digit |

The display starts blank. Press a switch once to light its segment and again to clear it. Holding or
releasing a switch does not toggle it a second time. Combinations and the expression jack (CC 7)
leave the segments alone. Other modes behave as stock.

**USB MIDI** and **Bluetooth LE MIDI** can both synchronize the display. An incoming CC sets its
segment directly, even while the switch is held. The next press toggles that displayed state.
Send effect state changes for accurate feedback. Echoing the raw switch release will clear the light.

Without feedback, the lights remember your presses until you leave the mode or restart the controller.
They can drift from the actual effects if a preset changes or you adjust an effect on another device.

Version 103 is based on stock firmware 051. Local display toggling was tested on an original Chocolate paired over Bluetooth with an M-VAVE BlackBox running UltraRig.

## Build

You need:
- Python 3.
- The stock firmware `FootCtrl_051.fwsc` from M-VAVE: <https://www.cuvave.com/download.html>
  (FootCtrl, Mobile Firmware). The build checks its SHA-256.
- `fwsctool.py` from [dtnprt/chocolate-plus-re](https://github.com/dtnprt/chocolate-plus-re) (`firmware/`), for
  the `.fwsc` container, cipher and CRCs. It is not included here.

```
git clone https://github.com/dtnprt/chocolate-plus-re
python3 -I build.py FootCtrl_051.fwsc --tools chocolate-plus-re/firmware
```

`python3 -I build.py FootCtrl_051.fwsc stock --tools ...` rebuilds the stock file unchanged (a byte-identical
check of the pipeline). The default build produces `FootCtrl_103.fwsc`.

The patch bytes are embedded in `build.py`. To change the patch, edit `src/feedback.s` / `src/feedback.ld`,
assemble with JieLi's Linux toolchain (`tools/asm.sh`; x86-64 Linux, e.g. a VM), copy the new bytes into
`build.py` and check them with `python3 -I build.py --check-elf src/feedback.elf`.
`tools/mkelf.py` wraps a decrypted app area in an ELF so JieLi's `objdump` can disassemble it.

## Flash

1. Install **SincoOTA** (M-VAVE, iOS/Android).
2. Copy `FootCtrl_103.fwsc` to the phone (keep the file name; SincoOTA uses it to decode the header).
3. Flash it over Bluetooth with SincoOTA. If the app hangs on "connect back to the device" while the pedal shows
   a dim "-", give it time, or restart the app and Bluetooth; the pedal is in its update loader.
4. Updating resets the pedal's settings. In CubeSuite, select **Manufacturer Control**.

**Back to stock:** flash the original `FootCtrl_051.fwsc` with SincoOTA the same way.

Use at your own risk. This is not affiliated with or endorsed by M-VAVE / Cuvave.

## Check feedback

1. In Manufacturer Control with no MIDI connection, press and release each switch. Each segment should
   stay on. Hold each switch for two seconds and release it. Each segment should turn off once.
   Then connect a MIDI sender over Bluetooth LE MIDI only.
2. On channel 1, send CC 20, 21, 22 and 23 with value 127. Each message should add one segment.
3. Send CC 20 with value 63 and then 64. Only the first segment should turn off and back on.
4. Send CC 20 on channel 2 with value 0. The display should stay unchanged.
5. Send CC 20 through 23 on channel 1 with value 0. The display should go blank.
6. Hold switch 1, send CC 20 with value 0, then release. Its segment should stay off. Press again to
   turn it on. Repeat the feedback checks over USB alone and verify that switches still send 127 on
   press and 0 on release.

## How it works

- The mode 6 handler toggles the matching segment before sending the switch press.
- Both stock MIDI parsers call the same copy routine. The patch checks the decoded message at each
  call site, updates the display in Manufacturer Control mode and forwards the original copy arguments.
- The patch uses 40 bytes of padding after the data-init image and 58 bytes freed by sharing identical
  start screens for modes 9 and 7, and modes 11 and 1. Mode 10's start screen moves into the padding.
- Manufacturer Control's start screen ("CU") is blanked.
- The version reply becomes `FootCtrl_103`.

Details: [docs/firmware-051.md](docs/firmware-051.md).

## Credits

- [dtnprt/chocolate-plus-re](https://github.com/dtnprt/chocolate-plus-re): `.fwsc`/`.ufw` format, cipher, CRCs
  and the CubeSuite protocol, from the Chocolate Plus work.
- JieLi's pi32v2 toolchain for the disassembly and assembler.

## License

MIT for the code and notes in this repository (see LICENSE). M-VAVE's firmware is not included and remains
theirs.
