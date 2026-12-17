#include <stdio.h>
#include "../src/include/libusb.h"

/* Displays the reports of a usb keyboard. Esc on the usb keyboard to quit, Caps lock toggles its led */

#define KEY_ESC       0x29
#define KEY_CAPS_LOCK 0x39

int main(void)
{
    static struct hid_keyboard_report report;
    unsigned char ret;
    unsigned char i;
    unsigned char leds = 0;

    ret = hid_keyboard_init();
    if (ret != HID_OK)
    {
        printf("Keyboard init error : %d\n", ret);
        return 1;
    }
    printf("Keyboard found, Esc to quit\n");

    while (1)
    {
        ret = get_hid_keyboard_state(&report);
        if (ret == HID_KBD_NONE) continue;
        if (ret != HID_KBD_REPORT)
        {
            printf("Keyboard read error : %d\n", ret);
            return 1;
        }

        printf("mod:%02x keys:", report.modifiers);
        for (i = 0; i < 6; i++) printf(" %02x", report.keys[i]);
        printf("\n");

        if (report.keys[0] == KEY_ESC) return 0;
        if (report.keys[0] == KEY_CAPS_LOCK)
        {
            leds ^= HID_LED_CAPS_LOCK;
            hid_keyboard_set_leds(leds);
        }
    }
}
