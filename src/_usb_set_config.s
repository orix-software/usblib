.export _usb_set_config
.import usb_set_config

.proc _usb_set_config
    ;;@proto unsigned char usb_set_config(unsigned char config);
    ;;@brief Select the configuration of the device (usually 1)
    ;;@returns USB_OK or USB_ERR_*
    jsr     usb_set_config
    ldx     #$00
    rts
.endproc
