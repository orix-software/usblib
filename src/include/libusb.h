struct libusb_device;

typedef struct libusb_device libusb_device;

typedef struct libusb_context libusb_context;



//unsigned char libusb_init(libusb_context **ctx);
/*
struct usb_device {
  unsigned char devnum;
};
*/
struct libusb_device_descriptor {
  unsigned char  bLength;
  unsigned char  bDescriptorType;
  unsigned int   bcdUSB;
  unsigned char  bDeviceClass;
  unsigned char  bDeviceSubClass;
  unsigned char  bDeviceProtocol;
  unsigned char  bMaxPacketSize0;
  unsigned int   idVendor;
  unsigned int   idProduct;
  unsigned int   bcdDevice;
  unsigned char  iManufacturer;
  unsigned char  iProduct;
  unsigned char  iSerialNumber;
  unsigned char  bNumConfigurations;
};

struct libusb_version {
    unsigned char minor;
/*
    const uint16_t major;
    const uint16_t micro;
    const uint16_t nano;
    const char *rc;
    const char *describe;
*/
};

enum libusb_class_code {
    LIBUSB_CLASS_PER_INTERFACE = 0x00,
    LIBUSB_CLASS_AUDIO = 0x01,
    LIBUSB_CLASS_COMM = 0x02,
    LIBUSB_CLASS_HID = 0x03,
    LIBUSB_CLASS_PHYSICAL = 0x05,
    LIBUSB_CLASS_IMAGE = 0x06,
    LIBUSB_CLASS_PTP = 0x06, /* legacy name from libusb-0.1 usb.h */
    LIBUSB_CLASS_PRINTER = 0x07,
    LIBUSB_CLASS_MASS_STORAGE = 0x08,
    LIBUSB_CLASS_HUB = 0x09,
    LIBUSB_CLASS_DATA = 0x0a,
    LIBUSB_CLASS_SMART_CARD = 0x0b,
    LIBUSB_CLASS_CONTENT_SECURITY = 0x0d,
    LIBUSB_CLASS_VIDEO = 0x0e,
    LIBUSB_CLASS_PERSONAL_HEALTHCARE = 0x0f,
    LIBUSB_CLASS_DIAGNOSTIC_DEVICE = 0xdc,
    LIBUSB_CLASS_WIRELESS = 0xe0,
    LIBUSB_CLASS_MISCELLANEOUS = 0xef,
    LIBUSB_CLASS_APPLICATION = 0xfe,
    LIBUSB_CLASS_VENDOR_SPEC = 0xff
};

//  unsigned char libusb_get_device_list(libusb_context *ctx, libusb_device ***list);

struct usb_device *usb_get_device_no_address();
//unsigned char usb_control_msg (struct usb_device *dev, unsigned int pipe, unsigned char request, unsigned char requesttype, unsigned int value, unsigned int index, void *data, unsigned int size, unsigned char timeout);
//unsigned char usb_get_descriptor(struct usb_device *dev, unsigned char desctype, unsigned char descindex, void *buf, unsigned char size);


unsigned char libusb_get_device_list(void *ctx, libusb_device ***list);
unsigned char libusb_init(void *param);
void          libusb_exit(void *param);


int 	libusb_get_device_descriptor (libusb_device *dev, struct libusb_device_descriptor *desc);
void 	libusb_free_device_list (libusb_device **list, int unref_devices);

/* HID mouse (boot protocol), low speed device.
   x, y : relative move since the last call. They are not modified when the mouse sends no data :
   set them to 0 before each call. The returned value is not significant. */
int get_hid_mouse_state(signed char *x, signed char *y);

/* HID keyboard (boot protocol), plugged directly on the usb port (no hub).

   hid_keyboard_init() resets the usb bus. It must be called again after each file access (fopen ...),
   because the kernel switches the ch376 to the storage device. */

/* hid_keyboard_init() */
#define HID_OK               0
#define HID_ERR_NO_DEVICE    1 /* Nothing plugged on the usb port */
#define HID_ERR_NO_RESPONSE  2 /* The device does not accept its address */
#define HID_ERR_NOT_KEYBOARD 3 /* No boot keyboard in the configuration descriptor (or not readable) */
#define HID_ERR_CONFIG       4 /* The device refuses the configuration or the boot protocol */

/* get_hid_keyboard_state() */
#define HID_KBD_NONE         0 /* Nothing new since the last call */
#define HID_KBD_REPORT       1 /* A new report had been stored */
#define HID_KBD_DISCONNECTED 2
#define HID_KBD_ERROR        3

#define HID_MOD_LCTRL  0x01
#define HID_MOD_LSHIFT 0x02
#define HID_MOD_LALT   0x04
#define HID_MOD_LGUI   0x08
#define HID_MOD_RCTRL  0x10
#define HID_MOD_RSHIFT 0x20
#define HID_MOD_RALT   0x40
#define HID_MOD_RGUI   0x80

#define HID_LED_NUM_LOCK    0x01
#define HID_LED_CAPS_LOCK   0x02
#define HID_LED_SCROLL_LOCK 0x04

struct hid_keyboard_report {
  unsigned char modifiers; /* HID_MOD_* */
  unsigned char reserved;
  unsigned char keys[6];   /* HID usage codes of the pressed keys (0x04 : A on a qwerty keyboard), 0 : none */
};

unsigned char hid_keyboard_init(void);
/* Does not wait for a key. The report is modified only when HID_KBD_REPORT is returned */
unsigned char get_hid_keyboard_state(struct hid_keyboard_report *report);
unsigned char hid_keyboard_set_leds(unsigned char leds);

/* Low level access to the device plugged directly on the usb port (no hub).
   usb_device_open() must be called again after each file access (see hid_keyboard_init). */

#define USB_OK               0
#define USB_ERR_NO_DEVICE    1 /* Nothing plugged on the usb port */
#define USB_ERR_NO_RESPONSE  2 /* The device does not accept its address */
#define USB_ERR_STALL        3 /* Request refused, or endpoint halted (see usb_clear_halt) */
#define USB_ERR_TIMEOUT      4 /* The device is still busy */
#define USB_ERR_DISCONNECTED 5
#define USB_ERR_TRANSFER     6 /* No answer or wrong packet */
#define USB_ERR_PARAM        7 /* Length too big */

struct usb_setup {
  unsigned char bmRequestType; /* bit 7 : 1 = device to host */
  unsigned char bRequest;
  unsigned int  wValue;
  unsigned int  wIndex;
  unsigned int  wLength; /* 255 max */
};

unsigned char usb_device_open(void);
unsigned char usb_set_config(unsigned char config);
unsigned char usb_clear_halt(unsigned char endpoint);
/* Returns the number of bytes transferred, or -USB_ERR_* */
int usb_control(struct usb_setup *setup, void *data);
/* One packet, without waiting. Returns the number of bytes read (0 : nothing to read), or -USB_ERR_* */
int usb_bulk_in(unsigned char endpoint, void *buffer, unsigned char size);
/* One packet, 64 bytes max */
unsigned char usb_bulk_out(unsigned char endpoint, void *data, unsigned char length);
