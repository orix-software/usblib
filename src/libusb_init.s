.export libusb_init

.proc libusb_init
    lda     #$01
    rts

    ; Init ch376 for usb mode

    ; POKE(CH376_COMMAND,CH376_CMD_SET_USB_MODE);
    ; POKE(CH376_DATA, 6);

	; for ( i = 0xff; i != 0; i -- ) {  
	; 	c = PEEK(CH376_COMMAND);
	; 	if ( c == CH376_RET_SUCCESS ) break; 
	; }
	; if ( i != 0 ) return( CH376_INT_SUCCESS );  
	; else return( 0xff );  
.endproc
