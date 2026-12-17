; Transactions used by the other usb routines

.include "telestrat.inc"
.include "ch376.inc"
.include "usb.inc"

.export usb_set_retry
.export usb_token
.export usb_status_to_error
.export usb_control_setup

.import ch376_wait_response

.proc usb_set_retry
    ;;@brief Set how the ch376 handles NAK and timeout
    ;;@inputA CH376_RETRY_NAK_*
    ;;@modifyX
    ldx     #CH376_WRITE_VAR8
    stx     CH376_COMMAND
    ldx     #VAR_RETRY_TIMES
    stx     CH376_DATA
    sta     CH376_DATA
    rts
.endproc

.proc usb_token
    ;;@brief Execute a transaction and wait for its end
    ;;@inputA Toggle : bit 7 for IN, bit 6 for OUT
    ;;@inputX Endpoint (4 high bits) and PID (4 low bits)
    ;;@modifyX
    ;;@modifyY
    ;;@returnsA ch376 status, Z = 1 if success
    ldy     #CH376_ISSUE_TKN_X
    sty     CH376_COMMAND
    sta     CH376_DATA
    stx     CH376_DATA
    jsr     ch376_wait_response
    cmp     #$01
    bne     @done
    ; ch376_wait_response gives up after 1 second, but the ch376 still tries again :
    ; stop it, or the next command would be mixed with this transaction
    lda     #CH376_ABORT_NAK
    sta     CH376_COMMAND
    jsr     ch376_wait_response
    cmp     #CH376_USB_INT_SUCCESS
    beq     @done ; finished in the meantime
    lda     #USB_INT_NAK
@done:
    cmp     #CH376_USB_INT_SUCCESS
    rts
.endproc

.proc usb_status_to_error
    ;;@brief Convert a ch376 status into an USB_ERR_* value
    ;;@inputA ch376 status
    ;;@returnsA USB_OK or USB_ERR_*
    cmp     #CH376_USB_INT_SUCCESS
    beq     @ok
    cmp     #USB_INT_STALL
    beq     @stall
    cmp     #USB_INT_NAK
    beq     @timeout
    cmp     #CH376_USB_INT_DISCONNECT
    beq     @disconnected
    lda     #USB_ERR_TRANSFER
    rts
@ok:
    lda     #USB_OK
    rts
@stall:
    lda     #USB_ERR_STALL
    rts
@timeout:
    lda     #USB_ERR_TIMEOUT
    rts
@disconnected:
    lda     #USB_ERR_DISCONNECTED
    rts
.endproc

.proc usb_control_setup
    ;;@brief Send a SETUP packet on endpoint 0
    ;;@inputMEM_RES Ptr of the 8 bytes of the request
    ;;@modifyX
    ;;@modifyY
    ;;@returnsA ch376 status, Z = 1 if success
    lda     #CH376_WR_USB_DATA
    sta     CH376_COMMAND
    lda     #.sizeof(usb_setup)
    sta     CH376_DATA
    ldy     #$00
@loop:
    lda     (RES),y
    sta     CH376_DATA
    iny
    cpy     #.sizeof(usb_setup)
    bne     @loop
    lda     #$00
    ldx     #USB_PID_SETUP
    jmp     usb_token
.endproc
