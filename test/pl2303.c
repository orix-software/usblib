#include <stdio.h>
#include <string.h>
#include "../src/include/libusb.h"

/* Test of a usb / rs232 cable : Prolific PL2303 (067B:2303), HX, TA and TB chips.
   - reads the descriptors
   - sets the line to 9600 8N1 and reads it back
   - sends a text. With pins 2 and 3 of the rs232 connector linked, the text must come back.
   Init sequence : same as drivers/usb/serial/pl2303.c (Linux) */

#define EP_OUT 0x02
#define EP_IN  0x83

#define PACKET_SIZE 64

#define GET_LINE_CODING        0x21
#define SET_LINE_CODING        0x20
#define SET_CONTROL_LINE_STATE 0x22
#define LINE_DTR_RTS           0x03

static unsigned char buffer[PACKET_SIZE];
static unsigned char line[7] = { 0x80, 0x25, 0x00, 0x00, 0, 0, 8 }; /* 9600 bauds, 1 stop bit, no parity, 8 bits */
static char text[] = "Hello from Orix";

static int request(unsigned char type, unsigned char req, unsigned int value, unsigned char length)
{
    static struct usb_setup setup;

    setup.bmRequestType = type;
    setup.bRequest = req;
    setup.wValue = value;
    setup.wIndex = 0;
    setup.wLength = length;
    return usb_control(&setup, buffer);
}

static int vendor_read(unsigned int value)
{
    return request(0xC0, 0x01, value, 1);
}

static int vendor_write(unsigned int value, unsigned char index)
{
    static struct usb_setup setup;

    setup.bmRequestType = 0x40;
    setup.bRequest = 0x01;
    setup.wValue = value;
    setup.wIndex = index;
    setup.wLength = 0;
    return usb_control(&setup, buffer);
}

static unsigned char pl2303_init(void)
{
    if (vendor_read(0x8484) < 0) return 1;
    if (vendor_write(0x0404, 0) < 0) return 2;
    if (vendor_read(0x8484) < 0) return 3;
    if (vendor_read(0x8383) < 0) return 4;
    if (vendor_read(0x8484) < 0) return 5;
    if (vendor_write(0x0404, 1) < 0) return 6;
    if (vendor_read(0x8484) < 0) return 7;
    if (vendor_read(0x8383) < 0) return 8;
    if (vendor_write(0, 1) < 0) return 9;
    if (vendor_write(1, 0) < 0) return 10;
    if (vendor_write(2, 0x44) < 0) return 11;
    /* Reset of the data pipes */
    if (vendor_write(8, 0) < 0) return 12;
    if (vendor_write(9, 0) < 0) return 13;
    return 0;
}

int main(void)
{
    int ret;
    unsigned char i;
    unsigned char received;
    unsigned int tries;

    ret = usb_device_open();
    if (ret != USB_OK)
    {
        printf("Usb open error : %d\n", ret);
        return 1;
    }

    ret = request(0x80, 0x06, 0x0100, 18);
    if (ret != 18)
    {
        printf("Device descriptor error : %d\n", ret);
        return 1;
    }
    printf("Device %02x%02x:%02x%02x rev %02x%02x\n", buffer[9], buffer[8], buffer[11], buffer[10], buffer[13], buffer[12]);
    if (buffer[8] != 0x7B || buffer[9] != 0x06 || buffer[10] != 0x03 || buffer[11] != 0x23)
    {
        printf("Not a PL2303 (067b:2303)\n");
        return 1;
    }

    ret = usb_set_config(1);
    if (ret != USB_OK)
    {
        printf("Configuration error : %d\n", ret);
        return 1;
    }

    ret = pl2303_init();
    if (ret != 0)
    {
        printf("PL2303 init error, step %d\n", ret);
        return 1;
    }

    memcpy(buffer, line, 7);
    ret = request(0x21, SET_LINE_CODING, 0, 7);
    if (ret != 7)
    {
        printf("Set line error : %d\n", ret);
        return 1;
    }
    memset(buffer, 0, 7);
    ret = request(0xA1, GET_LINE_CODING, 0, 7);
    if (ret != 7 || memcmp(buffer, line, 7) != 0)
    {
        printf("Get line error : %d\n", ret);
        return 1;
    }
    ret = request(0x21, SET_CONTROL_LINE_STATE, LINE_DTR_RTS, 0);
    if (ret < 0)
    {
        printf("DTR/RTS error : %d\n", ret);
        return 1;
    }
    printf("Line set to 9600 8N1\n");

    ret = usb_bulk_out(EP_OUT, text, sizeof(text) - 1);
    if (ret != USB_OK)
    {
        printf("Send error : %d\n", ret);
        return 1;
    }
    printf("Sent : %s\n", text);

    received = 0;
    for (tries = 0; tries < 1000 && received < sizeof(text) - 1; tries++)
    {
        ret = usb_bulk_in(EP_IN, buffer, PACKET_SIZE);
        if (ret < 0)
        {
            printf("Read error : %d\n", ret);
            return 1;
        }
        for (i = 0; i < (unsigned char)ret; i++) putchar(buffer[i]);
        received += ret;
    }
    printf("\nReceived : %d bytes\n", received);
    if (received == 0) printf("(normal if nothing is connected)\n");
    return 0;
}
