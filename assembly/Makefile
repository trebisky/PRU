# Build my focus stacking PRU file
#
# Tom Trebisky  12-22-2026

PRU_SWPKG = /usr/lib/ti/pru-software-support-package

CC = clpru
LD = lnkpru

XCFLAGS = --include_path=$(PRU_SWPKG)/include \
         --include_path=$(PRU_SWPKG)/include/am335x

CFLAGS = --include_path=$(PRU_SWPKG)/include

LDFLAGS = $(PRU_SWPKG)/labs/lab_2/AM335x_PRU.cmd

# ====================================================
# -V3 specifies the PRU in the am335x
# -z says compile options before this, linker options after

all:	focus.pru tester

#focus.pru: focus.asm
#	#clpru -v3 --entry_point=_start focus.asm -z focus.cmd -o focus.pru
#	clpru -v3 focus.asm -z focus.cmd -o focus.pru

focus.obj: focus.asm
	clpru -v3 -c focus.asm

# It didn't run right until I added the linker cmd script.
focus.pru: focus.obj
	#lnkpru focus.obj AM335x_PRU.cmd -o Xfocus.pru -e main
	#lnkpru $(LDFLAGS) focus.obj -o Xfocus.pru -e main
	lnkpru focus.obj focus.cmd --entry_point=_start -o focus.pru

# It seems like I don't need this
rip:
	cp /opt/source/pru-software-support-package/labs/lab_1/AM335x_PRU.cmd .

tester: tester.c
	cc -o tester tester.c

# =====================================
# Must be done as root
install: focus.pru
	cp focus.pru /lib/firmware

# The start will reload firmware
start:
	echo "focus.pru" > /sys/class/remoteproc/remoteproc1/firmware
	echo "start" > /sys/class/remoteproc/remoteproc1/state

stop:
	echo "stop" > /sys/class/remoteproc/remoteproc1/state

check:
	cat /sys/class/remoteproc/remoteproc1/state


clean:
	rm -f focus.obj focus.pru
