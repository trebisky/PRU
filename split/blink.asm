		.global blink
		.sect ".text:blink"

		.asg "C24", CONST_PRUDRAM


blink:
		; post a status in DataRAM
        ; ldi r11, 0x3456
        ldi32 r11, 0xdeaddead
        ; sbco &r11, CONST_PRUDRAM, 28, 4       ; status
        sbco &r11, CONST_PRUDRAM, 0, 4       ; status

		SET R30, R30, 0
		LDI R1.w2, 381
		LDI R1.w0, 30783
loop1:
		SUB R1, R1, 1
		QBNE loop1, R1, 0

		CLR R30, R30, 0
		LDI R0.w2, 381
		LDI R0.w0, 30783
loop2:
		SUB R0, R0, 1
		QBNE loop2, R0, 0
		JMP blink
