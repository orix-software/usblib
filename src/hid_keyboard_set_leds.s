.include "telestrat.inc"
.include "hid.inc"

.export hid_keyboard_set_leds

.import hid_kbd_interface
.import usb_control

.proc hid_keyboard_set_leds
    ;;@brief Set the leds of the keyboard. hid_keyboard_init must be called before
    ;;@inputA Leds : HID_LED_* (hid.inc)
    ;;@modifyX
    ;;@modifyY
    ;;@modifyMEM_RES
    ;;@modifyMEM_RESB
    ;;@returnsA 0 if success, USB_ERR_* if error
    ;;@```asm
    ;;@`  lda       #HID_LED_CAPS_LOCK
    ;;@`  jsr       hid_keyboard_set_leds
    ;;@```
    sta     leds
    lda     hid_kbd_interface
    sta     request_leds + 4
    lda     #<leds
    sta     RESB
    lda     #>leds
    sta     RESB + 1
    lda     #<request_leds
    ldx     #>request_leds
    jmp     usb_control
.endproc

.data
request_leds: ; SET_REPORT output, 1 byte
    .byte $21, $09, $00, $02, $00, $00, $01, $00

.bss
leds:
    .res 1
