; *****************************************************************************
; Tom Trebisky  12-17-2013  wrote original code
;  converted to new clpru syntax
; ****************************************************************************

; .origin 0
; .entrypoint start

	.global _start
	.sect ".text:_start"

; #define CONST_PRUCFG	C4
; #define CONST_PRUDRAM	C24
; CONST_PRUCFG	.set	C4
; CONST_PRUDRAM	.set	C24
	.asg "C4", CONST_PRUCFG
	.asg "C24", CONST_PRUDRAM

; #define PRU0_ARM_INTERRUPT      19
	.asg "19", PRU0_ARM_INTERRUPT

; #define GPIO0 0x44e07000
; #define GPIO1 0x4804c000
; #define GPIO2 0x481ac000
; #define GPIO3 0x481ae000

	.asg "0x44e07000", GPIO0
	.asg "0x4804c000", GPIO1
	.asg "0x481ac000", GPIO2
	.asg "0x481ae000", GPIO3

; See page 4640-4666 in the reference manual
; #define GPIO_DATAIN     0x138
; #define GPIO_CLEARDATAOUT 0x190
; #define GPIO_SETDATAOUT 0x194
	.asg "0x138", GPIO_DATAIN
	.asg "0x190", GPIO_CLEARDATAOUT
	.asg "0x194", GPIO_SETDATAOUT

; Here are the settings to blink the
; onboard usr0 LED
; -- no longer used.
;---#define GPIO    GPIO1
;---#define PIN     21

; =============================================
; The whole purpose of this code is to generate
;  stepper motor pulses on P8_11

; Here are the settings to send pulses
; to a motor via P8_11
; #define GPIO    GPIO1
; #define PIN     13
	.asg "GPIO1", GPIO
	.asg "13", PIN

; =============================================
; At present, no limit status is ever signaled
;  but we are ready if we ever wire one up.
;
; watch for a limit status on this bit
; #define LGPIO    GPIO1
; #define LPIN     12
	.asg "GPIO1", LGPIO
	.asg "12", LPIN

; Never used
; #define DELAY_COUNT 0x00800000
; #define DELAY_COUNT 0x00f00000
;  DELAY_COUNT	.set	 0x00f00000

; Data RAM has commands and status
;  0 (00) = command
;  1 (04) = parameter
;  2 (08) = hi delay
;  3 (12) = lo delay
;  4 (16) = lower limit
;  5 (20) = upper limit
; ---
;  6 (24) = current position
;  7 (28) = status
;
; Command has low byte:
;  0 = idle
;  1 = continuous pulses
;  2 = count pulses as param
;  3 = match position as param
; Flags:
;  0x100 = reverse direction
;  0x200 = override hard limit

; start:
; main:
_start:

    ; Enable OCP master port
    ;  - this is needed to access external/shared memory
    ;  - also so we get an interrupt when we finish
    lbco &r0, CONST_PRUCFG, 4, 4
    clr r0, r0, 4  ; clear SYSCFG[STANDBY_INIT] to enable
    sbco &r0, CONST_PRUCFG, 4, 4

    ldi r11, 0x13
    sbco &r11, CONST_PRUDRAM, 28, 4       ; status

;	jmp _start

    ; get param from dataram
    lbco &r1, CONST_PRUDRAM, 4, 4
    ; get high delay from dataram
    lbco &r5, CONST_PRUDRAM, 8, 4
    ; get low delay from dataram
    lbco &r7, CONST_PRUDRAM, 12, 4

    ; mov r2, 1<<PIN
    ldi r2, 1<<PIN

	.eval GPIO + GPIO_SETDATAOUT, SET_REG
    ldi32 r3, SET_REG
	.eval GPIO + GPIO_CLEARDATAOUT, CLR_REG
    ldi32 r4, CLR_REG

	.eval LGPIO + GPIO_DATAIN, LIM_REG
    ldi32 r8, LIM_REG


LLOOP:

    ; get mode from dataram
    lbco &r6, CONST_PRUDRAM, 0, 4
    and r6, r6, 0xff
    qbeq exit, r6, 0

    lbco &r6, CONST_PRUDRAM, 0, 4
    qbbs nohwlim, r6, 9

; check for the hw limit before starting a pulse
    lbbo        &r9, r8, 0, 4
    qbbs        exit, r9, LPIN

nohwlim:

    lbco &r10, CONST_PRUDRAM, 0, 4        ; mode
    qbbs        checklow, r10, 8

    ; Check upper limit
    lbco &r9, CONST_PRUDRAM, 24, 4       ; position
    lbco &r10, CONST_PRUDRAM, 20, 4      ; ulim
    sub r9, r9, r10
    qbeq  exit, r9, 0
    jmp dopulse

checklow:
    ; Check lower limit
    lbco &r9, CONST_PRUDRAM, 24, 4       ; position
    lbco &r10, CONST_PRUDRAM, 16, 4      ; llim
    sub r9, r9, r10
    qbeq  exit, r9, 0

dopulse:
    ; call pulse
    jal r29.w2, pulse

    lbco &r9, CONST_PRUDRAM, 24, 4       ; position

    ; Adjust position
    lbco &r10, CONST_PRUDRAM, 0, 4        ; mode
    qbbs        countdown, r10, 8
    add r9, r9, 1
    jmp  endcount
countdown:
    sub r9, r9, 1
endcount:
    sbco &r9, CONST_PRUDRAM, 24, 4

    ; get mode from dataram
    lbco &r6, CONST_PRUDRAM, 0, 4
    and r6, r6, 0xff

    ; maybe we are looping forever
    qbeq LLOOP, r6, 1

    ; check total count
    sub r1, r1, 1
    qbne LLOOP, r1, 0

exit:
    ; Send notification to Host for program completion
    ldi       r31.b0, PRU0_ARM_INTERRUPT+16

    ldi r11, 0xcd
    sbco &r11, CONST_PRUDRAM, 28, 4       ; status

    halt

; ----------------------------

pulse:
    sbbo &r2, r3, 0, 4   ; set bit high

; Commenting out the delay loop, I get pulses
; too narrow to measure with a 100 Mhz scope.
;  I am using the Tektronix 7603 in 2013.
;  I see them, but their shape is distorted
;    by probe and scope bandwidth

    ; Delay keeping pin high
    mov r0, r5
DEL1:
    sub r0, r0, 1
    qbne DEL1, r0, 0

    sbbo &r2, r4, 0, 4   ; set bit low

    ; Delay keeping pin low
    mov r0, r7
DEL2:
    sub r0, r0, 1
    qbne DEL2, r0, 0

    ; ret
    jmp r29.w2

; ---------------------------------------------------------------------------
; Minimal Resource Table (Required by Linux remoteproc driver)
; ---------------------------------------------------------------------------
    .sect   ".resource_table:retain", RW
    .retain
    .align  4
    .global resource_table
resource_table:
    .word   1                       ; Version (must be 1)
    .word   0                       ; Number of resource entries (0 for empty)
    .word   0, 0                    ; Reserved (must be 0)

; THE END
