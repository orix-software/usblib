; HID keyboard (boot protocol)

; Values returned by hid_keyboard_init
HID_OK                  = $00
HID_ERR_NO_DEVICE       = $01 ; Nothing plugged on the usb port
HID_ERR_NO_RESPONSE     = $02 ; The device does not accept its address
HID_ERR_NOT_KEYBOARD    = $03 ; No boot keyboard in the configuration descriptor (or not readable)
HID_ERR_CONFIG          = $04 ; The device refuses the configuration or the boot protocol

; Values returned by get_hid_keyboard_state
HID_KBD_NONE            = $00 ; Nothing new since the last call
HID_KBD_REPORT          = $01 ; A new report had been stored
HID_KBD_DISCONNECTED    = $02
HID_KBD_ERROR           = $03

; Modifiers bits
HID_MOD_LCTRL           = $01
HID_MOD_LSHIFT          = $02
HID_MOD_LALT            = $04
HID_MOD_LGUI            = $08
HID_MOD_RCTRL           = $10
HID_MOD_RSHIFT          = $20
HID_MOD_RALT            = $40
HID_MOD_RGUI            = $80

; Leds bits for hid_keyboard_set_leds
HID_LED_NUM_LOCK        = $01
HID_LED_CAPS_LOCK       = $02
HID_LED_SCROLL_LOCK     = $04

HID_KBD_REPORT_SIZE     = 8

.struct hid_keyboard_report
  modifiers .byte
  reserved  .byte
  keys      .res 6
.endstruct
