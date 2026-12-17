.include "telestrat.inc"
.include "usb.inc"
.include "hid.inc"

.export get_hid_keyboard_state

.import hid_kbd_endpoint

.import usb_bulk_in
.import usb_clear_halt

.proc get_hid_keyboard_state
    ;;@brief Read the keyboard, without waiting for a key. hid_keyboard_init must be called before
    ;;@inputA Low ptr to store the report (8 bytes, struct hid_keyboard_report)
    ;;@inputX High ptr to store the report
    ;;@modifyX
    ;;@modifyY
    ;;@modifyMEM_RES
    ;;@returnsA HID_KBD_* (hid.inc). The report is modified only with HID_KBD_REPORT
    ;;@```asm
    ;;@`  lda       #<report
    ;;@`  ldx       #>report
    ;;@`  jsr       get_hid_keyboard_state
    ;;@`  cmp       #HID_KBD_REPORT
    ;;@`  bne       no_change
    ;;@`  lda       report + hid_keyboard_report::keys
    ;;@`  rts
    ;;@`report: .res 8
    ;;@```
    sta     RES
    stx     RES + 1

    lda     hid_kbd_endpoint
    ldx     #HID_KBD_REPORT_SIZE
    jsr     usb_bulk_in
    bne     @error
    cpy     #$00
    beq     @none

    lda     #$00 ; Short report : clear the end
@clear:
    cpy     #HID_KBD_REPORT_SIZE
    bcs     @done
    sta     (RES),y
    iny
    bne     @clear
@done:
    lda     #HID_KBD_REPORT
    rts

@error:
    cmp     #USB_ERR_DISCONNECTED
    beq     @disconnected
    cmp     #USB_ERR_STALL
    beq     @stall
    lda     #HID_KBD_ERROR
    rts

@disconnected:
    lda     #HID_KBD_DISCONNECTED
    rts

@stall:
    lda     hid_kbd_endpoint
    ora     #$80
    jsr     usb_clear_halt
@none:
    lda     #HID_KBD_NONE
    rts
.endproc
