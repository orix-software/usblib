.include "telestrat.inc"
.include "ch376.inc"
.include "usb.inc"

.export usb_set_config
.export usb_toggles

.import ch376_wait_response
.import usb_set_retry
.import usb_status_to_error

.proc usb_set_config
    ;;@brief Select the configuration of the device. Must be called before usb_bulk_in and usb_bulk_out
    ;;@inputA bConfigurationValue of the configuration descriptor (usually 1)
    ;;@modifyX
    ;;@modifyY
    ;;@returnsA USB_OK or USB_ERR_*, Z = 1 if USB_OK
    pha
    lda     #CH376_RETRY_NAK_3S
    jsr     usb_set_retry
    ; All endpoints start with DATA0
    ldx     #$0F
    lda     #$00
@loop:
    sta     usb_toggles,x
    dex
    bpl     @loop

    lda     #CH376_CMD_SET_CONFIG
    sta     CH376_COMMAND
    pla
    sta     CH376_DATA
    jsr     ch376_wait_response
    pha
    lda     #CH376_RETRY_NAK_FOREVER
    jsr     usb_set_retry
    pla
    jmp     usb_status_to_error
.endproc

.bss
usb_toggles: ; For each endpoint : bit 7 = IN, bit 6 = OUT
    .res 16
