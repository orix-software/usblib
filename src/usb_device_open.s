.include "telestrat.inc"
.include "ch376.inc"
.include "usb.inc"

.export usb_device_open
.export usb_ep0_size

.import ch376_wait_response
.import usb_set_retry
.import usb_control

.proc usb_device_open
    ;;@brief Reset the usb bus and give an address to the device plugged on the usb port.
    ;;@brief It must be called again after a file access : the kernel switches the ch376 to the storage
    ;;@modifyX
    ;;@modifyY
    ;;@modifyMEM_RES
    ;;@modifyMEM_RESB
    ;;@returnsA USB_OK or USB_ERR_* (usb.inc), Z = 1 if USB_OK
    ;;@```asm
    ;;@`  jsr       usb_device_open
    ;;@`  bne       error
    ;;@```
    lda     #$00 ; Full speed (12 Mbps)
    jsr     try_speed
    cmp     #USB_ERR_NO_RESPONSE
    bne     @opened
    lda     #$02 ; No response : try again at low speed (1.5 Mbps)
    jsr     try_speed
@opened:
    pha
    lda     #CH376_RETRY_NAK_FOREVER ; back to the default value
    jsr     usb_set_retry
    pla
    bne     @out

    ; The size of endpoint 0 is in the first 8 bytes of the device descriptor
    ldx     #$08 ; The smallest packet size
    stx     usb_ep0_size
    lda     #<descr
    sta     RESB
    lda     #>descr
    sta     RESB + 1
    lda     #<request_device
    ldx     #>request_device
    jsr     usb_control
    bne     @out
    lda     descr + 7
    sta     usb_ep0_size
    lda     #USB_OK
@out:
    rts
.endproc

; A : usb speed. Returns USB_OK or USB_ERR_*
.proc try_speed
    sta     speed

    lda     #CH376_USB_MODE_HOST_RESET
    jsr     set_mode
    ldx     #20
    jsr     wait_ms
    lda     #CH376_USB_MODE_CODE_USB_HOST_SOF_PACKAGE_AUTOMATICALLY
    jsr     set_mode

    ; Wait for the device (500 ms max)
    lda     #20
    sta     counter
@wait_device:
    ldx     #25
    jsr     wait_ms
    jsr     clear_interrupt
    lda     #CH376_TEST_CONNECT
    sta     CH376_COMMAND
    nop
    nop
    lda     CH376_DATA
    cmp     #CH376_USB_INT_DISCONNECT
    bne     @connected
    dec     counter
    bne     @wait_device
    lda     #USB_ERR_NO_DEVICE
    rts

@connected:
    ldx     #100 ; The device needs time before the first request
    jsr     wait_ms
    jsr     clear_interrupt ; the connection interrupt must not be read as the end of a transaction

    ; The speed must be set after the mode (set mode selects full speed)
    lda     speed
    beq     @speed_done
    ldx     #CH276_SET_USB_SPEED
    stx     CH376_COMMAND
    sta     CH376_DATA
    ; Same register as in get_hid_mouse_state
    lda     #CH376_SET_REGISTER
    sta     CH376_COMMAND
    lda     #$17
    sta     CH376_DATA
    lda     #$D8
    sta     CH376_DATA
@speed_done:

    lda     #CH376_RETRY_NAK_3S
    jsr     usb_set_retry

    ; The device is at address 0 after the reset
    lda     #$00
    jsr     set_host_addr
    lda     #CH376_SET_ADRESS
    sta     CH376_COMMAND
    lda     #USB_DEVICE_ADDRESS
    sta     CH376_DATA
    jsr     ch376_wait_response
    cmp     #CH376_USB_INT_SUCCESS
    beq     @address_ok
    lda     #USB_ERR_NO_RESPONSE
    rts

@address_ok:
    lda     #USB_DEVICE_ADDRESS
    jsr     set_host_addr
    ldx     #10
    jsr     wait_ms
    lda     #USB_OK
    rts
.endproc

.proc set_mode
    ldx     #CH376_SET_USB_MODE
    stx     CH376_COMMAND
    sta     CH376_DATA
    ldx     #$01
    jsr     wait_ms
    lda     CH376_DATA ; Answer of the command
    rts
.endproc

.proc set_host_addr
    ldx     #CH376_SET_USB_ADDR
    stx     CH376_COMMAND
    sta     CH376_DATA
    rts
.endproc

; Read the ch376 status if an interrupt is pending
.proc clear_interrupt
    lda     CH376_COMMAND
    bmi     @out
    lda     #CH376_GET_STATUS
    sta     CH376_COMMAND
    nop
    nop
    lda     CH376_DATA
@out:
    rts
.endproc

; X : number of ms (1 MHz)
.proc wait_ms
    ldy     #200
@loop:
    dey
    bne     @loop
    dex
    bne     wait_ms
    rts
.endproc

.data
request_device: ; GET_DESCRIPTOR device, first 8 bytes
    .byte $80, $06, $00, USB_DESCR_DEVICE, $00, $00, $08, $00

.bss
usb_ep0_size:
    .res 1
speed:
    .res 1
counter:
    .res 1
descr:
    .res 8
