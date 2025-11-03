/**
 * =============================================================================
 * @file    aes_soc_driver.c
 * @brief   Bare-metal C-driver for the custom AES AXI4-Lite peripheral.
 * @author  Vikramaditya Nagendra Singh
 * @version 1.0
 *
 * @details
 * This file demonstrates the software-side control for the Verilog
 * AXI slave (`aes_axi_slave`). An embedded software engineer at a company
 * like CoreEL or its clients (e.g., in Aerospace & Defense) would use
 * this exact logic to control the FPGA/ASIC.
 *
 * This driver logic directly mirrors the UVM sequence (`axi_test_seq.sv`)
 * used for hardware verification.
 * =============================================================================
 */

#include <stdint.h> // For standard types like uint32_t

// --- AXI Register Map (Must match Verilog localparams) ---
// This is the "memory map" for the peripheral.
#define AES_AXI_BASE_ADDR   0x43C00000 // Example base address in Zynq/ARM memory map

#define ADDR_CONTROL_OFFSET   0x00
#define ADDR_KEY_OFFSET       0x04
#define ADDR_DATA_IN_OFFSET   0x08
#define ADDR_DATA_OUT_OFFSET  0x0C

// --- Register Bit Definitions ---
#define CONTROL_START_BIT   (1 << 0) // Bit 0: start (Write)
#define CONTROL_DONE_BIT    (1 << 1) // Bit 1: done (Read)

// --- Volatile Pointers for Register Access ---
// We use 'volatile' to tell the C compiler not to optimize away
// these memory accesses, as they are hardware registers.
#define REG_CONTROL   (*(volatile uint32_t *)(AES_AXI_BASE_ADDR + ADDR_CONTROL_OFFSET))
#define REG_KEY       (*(volatile uint32_t *)(AES_AXI_BASE_ADDR + ADDR_KEY_OFFSET))
#define REG_DATA_IN   (*(volatile uint32_t *)(AES_AXI_BASE_ADDR + ADDR_DATA_IN_OFFSET))
#define REG_DATA_OUT  (*(volatile uint32_t *)(AES_AXI_BASE_ADDR + ADDR_DATA_OUT_OFFSET))

/**
 * @brief  Initializes the AES core.
 * @note   (In a real driver, this might set up interrupts, but for polling,
 * we just ensure the core is not busy.)
 */
void aes_init() {
    // Wait for any previous operation to be done
    while (!(REG_CONTROL & CONTROL_DONE_BIT)) {
        // Wait...
    }
}

/**
 * @brief  Performs a single, blocking encryption.
 * @param  key       The 32-bit key.
 * @param  plaintext The 32-bit data to encrypt.
 * @return The 32-bit encrypted ciphertext.
 *
 * @note   This function perfectly matches the 'axi_test_seq' UVM sequence.
 */
uint32_t aes_encrypt_blocking(uint32_t key, uint32_t plaintext) {
    
    // 1. Write the Key
    // (Corresponds to: start_item(tx); tx.op = AXI_WRITE; tx.addr = ADDR_KEY; ...)
    REG_KEY = key;

    // 2. Write the Data
    // (Corresponds to: start_item(tx); tx.op = AXI_WRITE; tx.addr = ADDR_DATA_IN; ...)
    REG_DATA_IN = plaintext;

    // 3. Start the AES Core
    // (Corresponds to: start_item(tx); tx.op = AXI_WRITE; tx.addr = ADDR_CONTROL; ...)
    REG_CONTROL = CONTROL_START_BIT; // Write '1' to the start bit

    // 4. Poll for completion
    // (Corresponds to: while (read_status[1] == 0) ... )
    while ( (REG_CONTROL & CONTROL_DONE_BIT) == 0 ) {
        // This 'while' loop is identical to the one in our UVM sequence.
        // It continuously reads the control register until bit 1 is high.
    }

    // 5. Read the final encrypted data
    // (Corresponds to: start_item(tx); tx.op = AXI_READ; tx.addr = ADDR_DATA_OUT; ...)
    return REG_DATA_OUT;
}

/**
 * @brief  Main function example for an embedded system.
 */
int main() {
    
    // Test vectors from our UVM sequence
    uint32_t key       = 0xDEADBEEF;
    uint32_t plaintext = 0x12345678;
    uint32_t expected_ciphertext = 0xCC99E897; // (0xDEADBEEF ^ 0x12345678)
    uint32_t actual_ciphertext;

    // Initialize the hardware
    aes_init();

    // Run the encryption
    actual_ciphertext = aes_encrypt_blocking(key, plaintext);

    // Check the result
    if (actual_ciphertext == expected_ciphertext) {
        // Success!
        // (In a real system, you'd set a green LED or send a UART "PASS" message)
    } else {
        // Failure!
        // (Set a red LED, enter error loop)
    }

    // Loop forever
    while(1);

    return 0;
}

