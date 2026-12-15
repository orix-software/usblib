.export usb_return_length

; Return value of the C functions : length (Y) if A = USB_OK, else -A
.proc usb_return_length
    tax
    bne     @error
    tya
    rts
@error:
    eor     #$FF
    clc
    adc     #$01
    ldx     #$FF
    rts
.endproc
