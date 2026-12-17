.export _hid_keyboard_set_leds
.import hid_keyboard_set_leds

.proc _hid_keyboard_set_leds
    ;;@proto unsigned char hid_keyboard_set_leds(unsigned char leds);
    ;;@brief Set the leds of the keyboard (HID_LED_*)
    ;;@returns 0 if success
    jsr     hid_keyboard_set_leds
    ldx     #$00
    rts
.endproc
