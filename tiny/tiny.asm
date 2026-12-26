; *****************************************************************************
; Try to get the tiniest bit of assembly code to build
;  and run all by itself
; Tom Trebisky  12-26-2026
;
; OCP is "open core protocol" - a central interconnect in the am3358
; Fooling with the OCP master port allows the PRU to read/write
;  main system memory and/or peripherals via the main L3 bus
; The SYSCFG register is at offset 4 in PRUCFG
;  bit 4 is the "standby" bit, which must be zero for access
; ****************************************************************************

	.asg "C4", CONST_PRUCFG
	.asg "C24", CONST_PRUDRAM

	.global _start
	.sect ".text:_start"

_start:

    ; Enable OCP master port
    ;  - this is needed to access external/shared memory
    lbco &r0, CONST_PRUCFG, 4, 4
    clr r0, r0, 4  ; clear SYSCFG[STANDBY_INIT] to enable
    sbco &r0, CONST_PRUCFG, 4, 4

    ldi32 r11, 0xbeef0000
    sbco &r11, CONST_PRUDRAM, 0, 4

	jmp _start

; THE END
