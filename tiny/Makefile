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

all:	tiny.pru tester

tiny.obj: tiny.asm
	clpru -v3 -c tiny.asm

# It didn't run right until I added the linker cmd script.
tiny.pru: tiny.obj
	lnkpru tiny.obj tiny.cmd --entry_point=_start -o tiny.pru
	strippru tiny.pru
	dispru tiny.pru >tiny.dump

# =====================================
tester: tester.c
	cc -o tester tester.c

# Must be done as root for mmap
test:
	sudo ./tester

rtest:
	echo "stop" > /sys/class/remoteproc/remoteproc1/state
	echo "start" > /sys/class/remoteproc/remoteproc1/state
	sudo ./tester

# =====================================
# Must be done as root
install: tiny.pru
	sudo cp tiny.pru /lib/firmware

# The start will reload firmware
start:
	echo "tiny.pru" > /sys/class/remoteproc/remoteproc1/firmware
	echo "start" > /sys/class/remoteproc/remoteproc1/state
	cat /sys/class/remoteproc/remoteproc1/state

restart:
	echo "start" > /sys/class/remoteproc/remoteproc1/state
	cat /sys/class/remoteproc/remoteproc1/state

stop:
	echo "stop" > /sys/class/remoteproc/remoteproc1/state

check:
	cat /sys/class/remoteproc/remoteproc1/state

clean:
	rm -f tiny.obj tiny.pru tiny.dump tester
