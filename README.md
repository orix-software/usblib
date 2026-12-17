# libusb for Orix

## Use it in a project

```bash
bpm add usblib@2026.4
bpm install
```

## Build

Dependencies (ch376lib) are listed in `bpm.tml`.

```bash
bpm install    # get the dependencies in orixlibs/
bpm build      # usblib.lib, and the test binaries build/bin/mouse, build/bin/usbkbd and build/bin/pl2303
bpm package    # build the package
bpm run        # run the test binaries in Oricutron
```

## HID keyboard

```c
#include <libusb.h>

struct hid_keyboard_report report;

if (hid_keyboard_init() == HID_OK)
    while (1)
        if (get_hid_keyboard_state(&report) == HID_KBD_REPORT)
            printf("%02x %02x\n", report.modifiers, report.keys[0]);
```

Link with `usblib.lib` and `ch376lib.lib`. In assembly : `hid_keyboard_init`, `get_hid_keyboard_state`,
`hid_keyboard_set_leds` and `hid.inc`.

- Boot protocol : the report gives the modifiers and up to 6 pressed keys, as HID usage codes (not ASCII).
- The keyboard must be plugged directly on the usb port : hubs are not handled.
- `hid_keyboard_init` resets the usb bus. Call it again after each file access (`fopen`...) :
  the kernel switches the ch376 to the storage device.
- Keyboard and mouse can not be used at the same time.

## Low level USB

To drive a device which is not handled by the lib. In assembly : same names, and `usb.inc`.

| Function | Role |
| --- | --- |
| `usb_device_open()` | Resets the bus and gives an address to the device |
| `usb_control(&setup, data)` | Control transfer (descriptors, class and vendor requests), 255 bytes max |
| `usb_set_config(config)` | Selects the configuration, before using the other endpoints |
| `usb_bulk_in(endpoint, buffer, size)` | Reads one packet, without waiting |
| `usb_bulk_out(endpoint, data, length)` | Sends one packet, 64 bytes max |
| `usb_clear_halt(endpoint)` | Restarts an endpoint after `USB_ERR_STALL` |

Example : `test/pl2303.c` drives an usb / rs232 cable (Prolific PL2303 HX, TA or TB).
