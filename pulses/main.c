/* derived from the Glenn K Lockwood demo */

#include <stdint.h>
#include <rsc_types.h>  /* provides struct resource_table */

// AM335x GPIO Bank Base Addresses
#define GPIO0_BASE 0x44E07000
#define GPIO1_BASE 0x4804C000
#define GPIO2_BASE 0x481AC000
#define GPIO3_BASE 0x481AE000

// Register Offsets
#define GPIO_OE           0x134 // Output Enable (0 = output, 1 = input)
#define GPIO_CLEARDATAOUT 0x190 // Write 1 to clear pin LOW
#define GPIO_SETDATAOUT   0x194 // Write 1 to set pin HIGH

// Helper macro for volatile 32-bit register access
#define HWREG(x) (*((volatile uint32_t *)(x)))

// Example: GPIO1_12 (P8_12 on BeagleBone)
// #define PIN_MASK (1 << 12)
// Example: GPIO1_11 (P8_11 on BeagleBone)
#define PIN_MASK (1 << 13)

// ===========================================

void blink ( void );

void main(void)
{
		// Configure pin as output (clear bit in OE register)
		HWREG(GPIO1_BASE + GPIO_OE) &= ~PIN_MASK;

		blink ();
}

/* required by PRU */
#pragma DATA_SECTION(pru_remoteproc_ResourceTable, ".resource_table")
#pragma RETAIN(pru_remoteproc_ResourceTable)
struct my_resource_table {
    struct resource_table base;
    uint32_t offset[1];
} pru_remoteproc_ResourceTable = { 1, 0, 0, 0, 0 };

// THE END
