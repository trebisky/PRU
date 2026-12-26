# From the Glenn Klockwood example

PRU_SWPKG = /usr/lib/ti/pru-software-support-package

CC = clpru
LD = lnkpru

XCFLAGS = --include_path=$(PRU_SWPKG)/include \
         --include_path=$(PRU_SWPKG)/include/am335x

CFLAGS = --include_path=$(PRU_SWPKG)/include

#LDFLAGS = $(PRU_SWPKG)/labs/lab_2/AM335x_PRU.cmd
LDFLAGS = loader.cmd

all: split.pru split.dump

main.o: main.c
	$(CC) $(CFLAGS) $^ --output_file $@

blink.o: blink.asm
	$(CC) $(CFLAGS) $^ --output_file $@

split.pru: main.o blink.o
	$(LD) $(LDFLAGS) $^ -o $@

split.dump: split.pru
	dispru split.pru >split.dump

# Copy this here, so we will have it no matter what.
rip:
	cp $(PRU_SWPKG)/labs/lab_2/AM335x_PRU.cmd loader.cmd

# ===========================================================

#BB-PRU-PINS-00A0.dts 

#DTBINC =  -I /usr/include -I /opt/source/dtb-$(uname -r | cut -d- -f1,2)/include -undef
DTBINC =  -I /usr/include -I /opt/source/dtb-6.18.x/include -undef

dtbo:
	cpp -nostdinc $(DTBINC) -x assembler-with-cpp BB-PRU-PINS-00A0.dts > BB-PRU-PINS-00A0.preprocessed.dts
	dtc -O dtb -o BB-PRU-PINS-00A0.dtbo -b 0 -@ BB-PRU-PINS-00A0.preprocessed.dts
	rm BB-PRU-PINS-00A0.preprocessed.dts

dtb_install:
	cp BB-PRU-PINS-00A0.dtbo /lib/firmware/BB-PRU-PINS-00A0.dtbo

# Correct for P9_31
mode:
	grep 990 /sys/kernel/debug/pinctrl/44e10800.pinmux-pinctrl-single/pins

# ===========================================================

# Must be done as root
install: split.pru
	cp split.pru /lib/firmware/split.pru

start:
	echo "split.pru" > /sys/class/remoteproc/remoteproc1/firmware
	echo "start" > /sys/class/remoteproc/remoteproc1/state

restart:
	echo "start" > /sys/class/remoteproc/remoteproc1/state

stop:
	echo "stop" > /sys/class/remoteproc/remoteproc1/state

check:
	cat /sys/class/remoteproc/remoteproc1/state

clean:
	rm -f *.o split.pru split.dump

# THE END
