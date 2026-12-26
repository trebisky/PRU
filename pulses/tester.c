/* Simple program to examine PRU shared memory.
 * Tom Trebisky  12-25-2026
 */

#include <stdio.h>
#include <stdlib.h>
// #include <stdint.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>

typedef unsigned int u32;

/*
PRU0 data ram  8K  local at 0x0        ARM sees it at 0x4a30_0000
PRU1 data ram  8K  local at 0x0        ARM sees it at 0x4a30_2000
PRU shared ram 12K local at 0x1_0000   ARM sees it at 0x4a31_0000
*/

#define PRU_ADDR        0x4A300000  // Start of PRU-ICSS memory
#define PRU_LEN         0x80000     // Length of PRU-ICSS memory (512 KB)

#define PRU_SHAREDMEM   0x10000     // Offset to 12 KB Shared RAM
// #define PRU0_DATAMEM     0x0000     // Offset to 8 KB Data RAM
#define PRU0_DATAMEM     0x10000     // Offset to 8 KB Data RAM
#define PRU1_DATAMEM     0x2000     // Offset to 8 KB Data RAM

#define PRU0_IMEM     0x34000
#define PRU1_IMEM     0x38000

static void *pru_base;

void
error ( char *msg )
{
    fprintf ( stderr, "%s\n", msg );
    exit ( 1 );
}

u32 *
setup_shmem ( void )
{
    int fd;

    fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd == -1)
	error ( "Cannot open /dev/mem" );

    pru_base = mmap(0, PRU_LEN, PROT_READ | PROT_WRITE, MAP_SHARED, fd, PRU_ADDR);
    close(fd);

    if (pru_base == MAP_FAILED)
	error ( "mmap failed" );

    return (u32 *) (pru_base + PRU0_DATAMEM);
}

void
cleanup ( void )
{
    if (munmap((void *)pru_base, PRU_LEN) == -1)
        error ( "munmap failed" );
}

void
post_defaults ( u32 *shmem )
{
	int limit = 3000;
	int hi_delay = 2500;
	int lo_delay = 250000;
	int center = 100000;
	int llim, ulim;

	llim = center - limit;
	ulim = center + limit;

	shmem[0] = 1;		// Command 1, run forever
	shmem[1] = 0;		// param, ignored

	shmem[2] = hi_delay;
	shmem[3] = lo_delay;

	shmem[4] = llim;
	shmem[5] = ulim;

	shmem[6] = center;
	// shmem[7] = 0xabcd;		// status
}

void
show_shmem ( u32 *shmem )
{
	int i;

	for ( i=0; i<8; i++ ) {
	    printf ( "shmem[%d] = %08x\n", i, shmem[i] );
	}
}

void
dead ( u32 *shmem )
{
	shmem[7] = 0xDEADBEEF;
    // printf("Value at shmem[7]: 0x%08X\n", shmem[7]);

}

void
zap ( u32 *shmem )
{
	int i;

	for ( i=0; i<16; i++ ) {
	    shmem[i] = 0;
	}
}

/* This yields all zeros, even when PRU0 is running and I
 * am watching an LED blinking.  Clearly something additional
 * needs to be done to access the Iram.  Even when the PRU
 * is stopped, I get all zeros.
 */
void
ishow ( char *map, int pru )
{
	volatile u32 *ctrl;
	volatile u32 *imem;
	int i;
	u32 val;

#define PRU0_CTRL	0x22000
#define PRU1_CTRL	0x24000

	/* clear bit to allow direct control */
	ctrl = (u32 *) (map + PRU0_CTRL);

	/* Does not seem to help */
	val = *ctrl;
	val &= ~2;
	*ctrl = val;

	if ( pru == 0 )
		imem = (u32 *) (map + PRU0_IMEM);
	else
		imem = (u32 *) (map + PRU1_IMEM);

	for ( i=0; i<2048; i++ ) {
		printf ( "Imem %5d %08x = %08x\n", i, imem, *imem );
		imem++;
	}
}

static int zopt = 0;

int
main ( int argc, char **argv )
{
    // volatile u32 *shmem;
    u32 *shmem;

    argc--;
    argv++;
    if ( argc > 0 ) {
		if ( **argv == 'z' )
			zopt = 1;
    }

    shmem = setup_shmem ();
    printf ( "Mapped to %08x\n", shmem );

    if ( zopt ) {
		printf ( "Zap!\n" );
		zap ( shmem );
		cleanup ();
		exit (0);
    }

    // ishow ( (char *) shmem, 0 );
    // ishow ( (char *) shmem, 1 );

    // post_defaults ( shmem );

    show_shmem ( shmem );
    // dead ( shmem );

    cleanup ();
    return 0;
}

/* THE END */
