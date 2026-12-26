		.global blink
		.sect ".text:blink"

		.asg "1000", DELAY

		.asg "0x44e07000", GPIO0
		.asg "0x4804c000", GPIO1
		.asg "0x481ac000", GPIO2
		.asg "0x481ae000", GPIO3

		.asg "0x190", GPIO_CLEARDATAOUT
		.asg "0x194", GPIO_SETDATAOUT

		.asg "C24", CONST_PRUDRAM

; We will get pulses on P8_11
		.asg "GPIO1", GPIO
		.asg "13", PIN

blink:
		.eval GPIO + GPIO_SETDATAOUT, SET_REG
		ldi32 r3, SET_REG
		.eval GPIO + GPIO_CLEARDATAOUT, CLR_REG
		ldi32 r4, CLR_REG

		ldi r2, 1<<PIN

		ldi r7, DELAY

		; post a status in DataRAM
		; ldi r11, 0x3456
		ldi32 r11, 0xdead0001
		; sbco &r11, CONST_PRUDRAM, 28, 4
		sbco &r11, CONST_PRUDRAM, 0, 4

big_loop:
		sbbo &r2, r3, 0, 4   ; set bit high
	   ; Delay keeping pin high
		mov r0, r7
DEL1:
		sub r0, r0, 1
		qbne DEL1, r0, 0

		sbbo &r2, r4, 0, 4   ; set bit low
		; Delay keeping pin low
		mov r0, r7
DEL2:
		sub r0, r0, 1
		qbne DEL2, r0, 0

		ldi32 r11, 0xdead0002
		sbco &r11, CONST_PRUDRAM, 0, 4

		JMP big_loop
