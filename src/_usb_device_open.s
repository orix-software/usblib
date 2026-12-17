.export _usb_device_open
.import usb_device_open

.proc _usb_device_open
    ;;@proto unsigned char usb_device_open(void);
    ;;@brief Reset the usb bus and give an address to the device plugged on the usb port. Must be called again after a file access
    ;;@returns USB_OK or USB_ERR_*
    jsr     usb_device_open
    ldx     #$00
    rts
.endproc
