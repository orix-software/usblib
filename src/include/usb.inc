; Low level usb

; Values returned by usb_* routines
USB_OK                  = $00
USB_ERR_NO_DEVICE       = $01 ; Nothing plugged on the usb port
USB_ERR_NO_RESPONSE     = $02 ; The device does not accept its address
USB_ERR_STALL           = $03 ; Request refused, or endpoint halted (see usb_clear_halt)
USB_ERR_TIMEOUT         = $04 ; The device is still busy after 3 seconds
USB_ERR_DISCONNECTED    = $05
USB_ERR_TRANSFER        = $06 ; No answer or wrong packet
USB_ERR_PARAM           = $07 ; Length too big

USB_DEVICE_ADDRESS      = $01 ; Address given to the device by usb_device_open

USB_PID_OUT             = $01
USB_PID_IN              = $09
USB_PID_SETUP           = $0D

USB_DESCR_DEVICE        = $01
USB_DESCR_CONFIG        = $02
USB_DESCR_INTERFACE     = $04
USB_DESCR_ENDPOINT      = $05

; Other ch376 status after a transaction
USB_INT_NAK             = $2A
USB_INT_STALL           = $2E
USB_INT_DATA0           = $23 ; Packet already received (toggle mismatch)
USB_INT_DATA1           = $2B

; CH376_WRITE_VAR8 values for VAR_RETRY_TIMES
CH376_RETRY_NAK_FOREVER = $8F ; ch376 default value
CH376_RETRY_NAK_3S      = $CF
CH376_RETRY_NAK_NEVER   = $0F

.struct usb_setup
  bmRequestType .byte ; bit 7 : 1 = device to host
  bRequest      .byte
  wValue        .word
  wIndex        .word
  wLength       .word ; 255 max
.endstruct
