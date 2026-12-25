// Code provided by Google AI when I asked how to
// access PRU shared RAM from linx/ARM  12-22-2026
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>

#define PRU_ADDR        0x4A300000  // Start of PRU-ICSS memory
#define PRU_LEN         0x80000     // Length of PRU-ICSS memory (512 KB)
#define PRU_SHAREDMEM   0x10000     // Offset to 12 KB Shared RAM

int main(void) {
    int fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd == -1) {
        perror("Failed to open /dev/mem");
        return EXIT_FAILURE;
    }

    // Map the PRU memory space
    volatile void *pru_base = mmap(0, PRU_LEN, PROT_READ | PROT_WRITE, MAP_SHARED, fd, PRU_ADDR);
    if (pru_base == MAP_FAILED) {
        perror("mmap failed");
        close(fd);
        return EXIT_FAILURE;
    }
    close(fd); // Safe to close fd after mmap

    // Point directly to PRU Shared RAM (0x4A310000)
    volatile uint32_t *shared_mem = (volatile uint32_t *)((uint8_t *)pru_base + PRU_SHAREDMEM);

	printf ( "Mapped at %08x\n", shared_mem );

    // Example: Write and read back from index 0
    shared_mem[0] = 0xDEADBEEF;
    printf("Value at shared_mem[0]: 0x%08X\n", shared_mem[0]);

    // Cleanup
    if (munmap((void *)pru_base, PRU_LEN) == -1) {
        perror("munmap failed");
        return EXIT_FAILURE;
    }

    return EXIT_SUCCESS;
}
