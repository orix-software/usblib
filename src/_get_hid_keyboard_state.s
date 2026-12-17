.export _get_hid_keyboard_state
.import get_hid_keyboard_state

.proc _get_hid_keyboard_state
    ;;@proto unsigned char get_hid_keyboard_state(struct hid_keyboard_report *report);
    ;;@brief Read the keyboard without waiting for a key
    ;;@returns HID_KBD_NONE, HID_KBD_REPORT, HID_KBD_DISCONNECTED or HID_KBD_ERROR
    jsr     get_hid_keyboard_state
    ldx     #$00
    rts
.endproc
