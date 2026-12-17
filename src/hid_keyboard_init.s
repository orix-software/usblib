.include "telestrat.inc"
.include "ch376.inc"
.include "usb.inc"
.include "hid.inc"

.export hid_keyboard_init

; Shared with get_hid_keyboard_state and hid_keyboard_set_leds
.export hid_kbd_endpoint
.export hid_kbd_interface

.import usb_device_open
.import usb_set_config
.import usb_control
.import usb_set_retry
.import usb_token
.import usb_control_setup

; hid_keyboard_init returns these usb_device_open errors unchanged
.assert HID_ERR_NO_DEVICE = USB_ERR_NO_DEVICE, error
.assert HID_ERR_NO_RESPONSE = USB_ERR_NO_RESPONSE, error

.proc hid_keyboard_init
    ;;@brief Reset the usb bus and configure the keyboard plugged on the usb port (boot protocol).
    ;;@brief It must be called again after a file access : the kernel switches the ch376 to the storage
    ;;@modifyX
    ;;@modifyY
    ;;@modifyMEM_RES
    ;;@modifyMEM_RESB
    ;;@returnsA HID_OK or HID_ERR_* (hid.inc), Z = 1 if HID_OK
    ;;@```asm
    ;;@`  jsr       hid_keyboard_init
    ;;@`  bne       error
    ;;@```
    jsr     usb_device_open
    beq     @opened
    cmp     #USB_ERR_NO_DEVICE
    beq     @out
    lda     #HID_ERR_NO_RESPONSE
@out:
    rts

@opened:
    lda     #CH376_RETRY_NAK_3S
    jsr     usb_set_retry
    jsr     find_keyboard
    php
    lda     #CH376_RETRY_NAK_FOREVER ; Default value
    jsr     usb_set_retry
    plp
    beq     @found
    lda     #HID_ERR_NOT_KEYBOARD
    rts

@found:
    lda     config_value
    jsr     usb_set_config
    bne     @error_config

    lda     hid_kbd_interface
    sta     request_protocol + 4
    sta     request_idle + 4

    lda     #<request_protocol
    ldx     #>request_protocol
    jsr     usb_control
    bne     @error_config

    ; Send a report only when a key changes. This request is optional for a device : result not checked
    lda     #<request_idle
    ldx     #>request_idle
    jsr     usb_control
    lda     #HID_OK
    rts

@error_config:
    lda     #HID_ERR_CONFIG
    rts
.endproc

; Read the configuration descriptor and look for a boot keyboard and its interrupt IN endpoint.
; The descriptors are parsed while they are received : composite keyboards have more than
; 64 bytes, it does not fit in the ch376 buffer (GET_DESCR command can not be used)
; Returns Z = 1 if found
.proc find_keyboard
    lda     #$00
    sta     hid_kbd_endpoint
    sta     is_keyboard
    sta     received
    sta     descr_pos
    lda     #$FF
    sta     total

    lda     #<request_config
    sta     RES
    lda     #>request_config
    sta     RES + 1
    jsr     usb_control_setup
    bne     @out

    lda     #$80 ; First data packet is DATA1
    sta     toggle

@next_packet:
    lda     toggle
    ldx     #USB_PID_IN
    jsr     usb_token
    bne     @out
    lda     toggle
    eor     #$80
    sta     toggle

    lda     #CH376_RD_USB_DATA0
    sta     CH376_COMMAND
    nop
    nop
    lda     CH376_DATA
    beq     @end ; Empty packet : no more data
    sta     counter
@next_byte:
    lda     CH376_DATA
    jsr     parse_byte
    inc     received
    dec     counter
    bne     @next_byte

    lda     received
    cmp     total
    bcc     @next_packet

@end:
    ; Status stage : empty OUT packet, DATA1
    lda     #CH376_WR_USB_DATA
    sta     CH376_COMMAND
    lda     #$00
    sta     CH376_DATA
    lda     #$40
    ldx     #USB_PID_OUT
    jsr     usb_token

    lda     hid_kbd_endpoint
    beq     @not_found
    lda     #$00
    rts
@not_found:
    lda     #$01
@out:
    rts
.endproc

; A : next byte of the configuration descriptor
.proc parse_byte
    ldx     descr_pos
    cpx     #$08
    bcs     @stored ; Only the first 8 bytes of each descriptor are useful
    sta     descr,x
@stored:
    inx
    stx     descr_pos
    cpx     #$02
    bcc     @out ; Length and type are not known yet
    cpx     descr ; End of this descriptor ?
    bcc     @out

    lda     #$00
    sta     descr_pos
    lda     descr + 1
    cmp     #USB_DESCR_CONFIG
    beq     @config
    cmp     #USB_DESCR_INTERFACE
    beq     @interface
    cmp     #USB_DESCR_ENDPOINT
    beq     @endpoint
@out:
    rts

@config:
    lda     descr + 5
    sta     config_value
    lda     descr + 3 ; Total length : 255 max requested
    bne     @out
    lda     descr + 2
    sta     total
    rts

@interface:
    lda     #$00
    sta     is_keyboard
    lda     descr + 3 ; Alternate setting
    bne     @out
    lda     descr + 5 ; Class HID, sub class boot, protocol keyboard
    cmp     #$03
    bne     @out
    lda     descr + 6
    cmp     #$01
    bne     @out
    lda     descr + 7
    cmp     #$01
    bne     @out
    lda     hid_kbd_endpoint
    bne     @out ; Keep the first keyboard
    lda     descr + 2
    sta     hid_kbd_interface
    inc     is_keyboard
    rts

@endpoint:
    lda     is_keyboard
    beq     @out
    lda     descr + 2
    bpl     @out ; OUT endpoint
    lda     descr + 3
    and     #$03
    cmp     #$03 ; Interrupt
    bne     @out
    lda     descr + 2
    and     #$0F
    sta     hid_kbd_endpoint
    lda     #$00
    sta     is_keyboard
    rts
.endproc

.data
request_config: ; GET_DESCRIPTOR configuration, 255 bytes max
    .byte $80, $06, $00, USB_DESCR_CONFIG, $00, $00, $FF, $00
request_protocol: ; SET_PROTOCOL 0 : boot
    .byte $21, $0B, $00, $00, $00, $00, $00, $00
request_idle: ; SET_IDLE 0 : no repeat
    .byte $21, $0A, $00, $00, $00, $00, $00, $00

.bss
hid_kbd_endpoint:
    .res 1
hid_kbd_interface:
    .res 1
config_value:
    .res 1
counter:
    .res 1
toggle:
    .res 1
total:
    .res 1
received:
    .res 1
is_keyboard:
    .res 1
descr_pos:
    .res 1
descr:
    .res 8
