# Experiments with assembly only PRU coding
#
# Tom Trebisky  12-22-2026

PRU_SWPKG = /usr/lib/ti/pru-software-support-package

CC = clpru
LD = lnkpru

CFLAGS = --include_path=$(PRU_SWPKG)/include

# ====================================================
# -V3 specifies the PRU in the am335x
# -z says compile options before this, linker options after

all:	focus2.pru tester

focus2.obj: focus2.asm
	clpru -v3 -c focus2.asm

# It didn't run right until I added the linker cmd script.
focus2.pru: focus2.obj
	lnkpru focus2.obj tiny.cmd --entry_point=_start -o focus2.pru
	strippru focus2.pru
	dispru focus2.pru >focus2.dump

# =====================================
tester: tester.c
	cc -o tester tester.c

# Must be done as root for mmap
test:
	sudo ./tester

run:
	sudo ./tester r
	sudo ./tester

halt:
	sudo ./tester h
	sudo ./tester

count:
	sudo ./tester 0
	#sudo ./tester

rtest:
	echo "stop" > /sys/class/remoteproc/remoteproc1/state
	echo "start" > /sys/class/remoteproc/remoteproc1/state
	sudo ./tester

# =====================================
# Must be done as root
install: focus2.pru
	sudo cp focus2.pru /lib/firmware

# The start will reload firmware
start:
	echo "focus2.pru" > /sys/class/remoteproc/remoteproc1/firmware
	echo "start" > /sys/class/remoteproc/remoteproc1/state
	cat /sys/class/remoteproc/remoteproc1/state

restart:
	echo "stop" > /sys/class/remoteproc/remoteproc1/state
	echo "start" > /sys/class/remoteproc/remoteproc1/state
	cat /sys/class/remoteproc/remoteproc1/state

stop:
	echo "stop" > /sys/class/remoteproc/remoteproc1/state

check:
	cat /sys/class/remoteproc/remoteproc1/state

clean:
	rm -f focus2.obj focus2.pru focus2.dump tester
