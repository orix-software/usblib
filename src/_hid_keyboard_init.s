.export _hid_keyboard_init
.import hid_keyboard_init

.proc _hid_keyboard_init
    ;;@proto unsigned char hid_keyboard_init(void);
    ;;@brief Reset the usb bus and configure the keyboard plugged on the usb port. Must be called again after a file access
    ;;@returns HID_OK or HID_ERR_*
    jsr     hid_keyboard_init
    ldx     #$00
    rts
.endproc
