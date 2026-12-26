		.global blink
		.sect ".text:blink"

blink:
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
