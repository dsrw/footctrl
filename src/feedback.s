.equ current_mode, 0x14a44
.equ display_buffer, 0x13502

    .section .usb_hook,"ax"
    call usb_feedback

    .section .ble_hook,"ax"
    call ble_feedback

    .section .switch,"ax"
    if (r0 == 0x80) goto expression
    r2 = 0x0
    if (r1 == 0) goto switch_cc
    if (r1 == 0x3) goto switch_cc
    if (r1 != 0x1) goto switch_done
    if (r0 >= 0x4) goto press_value
    r3 = display_buffer
    r1 = r0 << 0x2
    r2 = 0x8000
    r2 >>= r1
    r1 = h[r3+0x0] (u)
    r1 ^= r2
    h[r3+0x0] = r1
press_value:
    r2 = 0x7f
switch_cc:
    r0 += 0x14
    goto send_cc
expression:
    r0 = 0x7
    r2 = r1
send_cc:
    r1 = 0xb0
    b[sp+1] = r1
    b[sp+2] = r0
    b[sp+3] = r2

    .section .m6init,"ax"
    r0 = 0x20
    r1 = 0x20

    .section .cave_r,"ax"
ble_feedback:
    r3 = b[r7+r12] (u)
    goto check_message
usb_feedback:
    r3 = b[r1+-0x1] (u)
check_message:
    [--sp] = {r3-r0}
    if (r2 == 0x2) goto check_status
    if (r2 != 0x3) goto copy_message
    r3 = b[r1++=0x1] (u)
check_status:
    if (r3 != 0xb0) goto copy_message
    r3 = current_mode
    r0 = b[r3+0x0] (u)
    if (r0 != 0x6) goto copy_message
    r0 = b[r1+0x0] (u)
    r0 += -0x14
    if (r0 >= 0x4) goto copy_message
    r3 += (display_buffer - current_mode)
    goto display
copy_message:
    {r3-r0} = [sp++]
    goto midi_copy

    .section .cave_a,"ax"
display:
    r2 = b[r1+0x1] (u)
    if (r2 >= 0x80) goto skip_segment
    r0 = r0 << 0x2
    r1 = 0x8000
    r1 >>= r0
    r0 = h[r3+0x0] (u)
    r0 |= r1
    if (r2 >= 0x40) goto store_segment
    r0 ^= r1
store_segment:
    h[r3+0x0] = r0
skip_segment:
    goto copy_message

m10_init:
    r0 = 0x4e
    r1 = 0x34
    r2 = 0x0
    goto disp2

    .section .tbl,"a"
    .long 0x1e11ccc
    .long m10_init
    .long 0x1e11c86
