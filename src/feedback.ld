SECTIONS {
  .ble_hook 0x1e0ee42 : { *(.ble_hook) }
  .usb_hook 0x1e101aa : { *(.usb_hook) }
  .switch   0x1e11616 : { *(.switch) }
  .m6init   0x1e11cc2 : { *(.m6init) }
  .cave_r   0x1e11cf2 : { *(.cave_r) }
  .cave_a   0x1e23e14 : { *(.cave_a) }
  .tbl      0x1e16b18 : { *(.tbl) }
}
midi_copy = 0x2117f74;
disp2     = 0x1e11106;
switch_done = 0x1e11660;
