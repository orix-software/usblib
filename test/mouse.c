extern int get_hid_mouse_state(signed char *x, signed char *y);
#include <stdio.h>
#include <conio.h>
#include <peekpoke.h>

#define addx 9

main() {
    int i;
    int pos;
    signed char x, y, oldx, oldy, deltaxg, deltaxd, deltayg, deltayd;
    unsigned char current_x, current_y;
    char moved = 0;
    deltaxg = 0;
    deltaxd = 0;
    current_x = 0;
    current_y = 1;

    oldx = current_x;
    oldy = current_y;

    clrscr();
    //gotoxy(0, 27);
    // POKE(0xbb80 + current_x + current_y * 40, 'A');
    while (1) {
        get_hid_mouse_state(&x, &y);


        //cgetc();

        moved = 0;
            if (x != 0)
            {

                if (x < 0)
                {
                    //x = x - 256;

                    deltaxg = deltaxg - x;
                    if (deltaxg <= - addx )
                    {

                        current_x = current_x - 1;
                        deltaxg = deltaxg - addx;
                        if (current_x <= 0) current_x = 0;
                        moved = 1;
                    }

                }
                else
                {
                    deltaxd = deltaxd + x;
                    if (deltaxd >= addx )
                    {
                        current_x = current_x + 1;
                        deltaxd = deltaxd - addx;
                        if (current_x > 39) current_x = 39;
                        moved = 1;

                    }

                }
            }

            if (y != 0)
            {

                if (y < 0)
                {
                    //x = x - 256;

                    deltayg = deltayg - y;
                    if (deltayg >= 16 )
                    {

                        current_y = current_y - 1;
                        deltayg = deltayg - 16;
                        if (current_y <= 0) current_y = 0;
                        moved = 1;
                    }

                }
                else
                {
                    deltayd = deltayd + y;
                    if (deltayd >= 16 )
                    {
                        current_y = current_y + 1;
                        deltayd = deltayd - 16;
                        if (current_y > 27) current_y = 27;
                        moved = 1;

                    }

                }
            }



            // gotoxy(10, 0);
            // cputhex8 (y);
            // 
            // oldy = current_y;

            // if (y > 127)
            // {
            //     y = y - 127;
            //     current_y = current_y - y;
            //     if (current_y <= 0) current_y = 0;

            // }
            // else
            // {
            //     current_y = current_y + y;
            //     if (current_x > 27) current_x = 27;
            // }
            if (moved == 1)
            {
                if (current_y > 27) current_y = 27;
                if (current_x > 39) current_x = 0;
                gotoxy(0, 0);
                cputhex8 (x);
                gotoxy(3, 0);
                cputhex8 (current_x);


                gotoxy(0, 27);
                cclear(39);
                gotoxy(1, 27);
                cprintf("x:%d y:%d curx:%d cury:%d\n", x, y, current_x, current_y);
                POKE(0xbb80 + oldx + oldy *40, ' ');
                POKE(0xbb80 + current_x + current_y * 40, 'X');
                oldx = current_x;
                oldy = current_y;

            }


        // }
        // else 
        // {
        //   x = x - 127;
        //   current_x = current_x - x;
        //   if (current_x <= 0) current_x = 0;
        // }        
        

            
        // if (x > 127) 
        // {
        //     x = x - 127;
        //     current_x = current_x - x;
        // }
        // else
        // {
        //     x = x - 127;
        //     current_x = current_x + x;
        // }
        // current_x = current_x % 40;

        // if (y > 127) 
        // {
        //     y = y - 127;
        //     current_y = current_y - y;
        // }
        // else
        // {
        //     y = y - 127;

        //     current_y = current_y + y;
        // }


        // current_y = current_y % 27;

        // printf("%d %d\n", current_x, current_y);
    }
}

