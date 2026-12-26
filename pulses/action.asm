		.global blink
		.sect ".text:blink"

; Pulses.asm
; Tom Trebisky  12-26-2026
;
; This delay yields a nice 50 kHz waveform.
; pulses are 10 uS in size, spaced by 10 uS
; (measured with my scope)
;
; Why does 1000 give us 10 uS?
; The PRU has a 200 Mhz clock.
; One click of our delay loop uses 2 instructions
; so 1000 clicks uses 2000 instructions.
; Each instruction is 5 nS, so 5*2000 = 10 uS
		; .asg "1000", DELAY

; Reducing the deal to 100 gives us 1 us pulses,
; so a 500 kHz waveform.
		.asg "100", DELAY

		.asg "0x44e07000", GPIO0
		.asg "0x4804c000", GPIO1
		.asg "0x481ac000", GPIO2
		.asg "0x481ae000", GPIO3

		.asg "0x190", GPIO_CLEARDATAOUT
		.asg "0x194", GPIO_SETDATAOUT
		.asg "0x134", GPIO_OE

		.asg "C24", CONST_PRUDRAM

; We will get pulses on P8_11
		.asg "GPIO1", GPIO
		.asg "13", PIN

blink:
		; configure p8_11 as output
		; (just clear the correct bit)
		; HWREG(GPIO1_BASE + GPIO_OE) &= ~PIN_MASK;
		; We can do this on the ARM side before
		;  starting this code in the PRU
		; (conserving valuable space in the PRU)

		.eval GPIO + GPIO_OE, CONFIG_REG
		ldi32 r3, CONFIG_REG

		LBBO &R1.b0, R3, 0, 4
		CLR R1, R1, PIN
		SBBO &R1.b0, R3, 0, 4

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
