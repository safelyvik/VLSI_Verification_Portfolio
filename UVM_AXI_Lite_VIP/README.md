# UVM Verification IP (VIP) for AXI4-Lite Master

This project demonstrates the design and verification of a synthesizable AXI4-Lite slave component. The primary deliverable is a reusable **UVM-based AXI4-Lite Master Verification IP (VIP)** built from scratch to perform robust, automated testing of the DUT.

This project represents a complete hardware/software co-design workflow, including the RTL design, the UVM verification environment, and the equivalent bare-metal C-driver for software integration.

***

## Core Design Architecture (`design.sv`)

### 1. DUT: AXI4-Lite Slave (`aes_axi_slave`)

The Design Under Test (DUT) is a complete AXI4-Lite slave module written in synthesizable Verilog. It serves as a wrapper that connects a custom IP core to a processor bus.

* **AXI FSM:** Implements the full AXI4-Lite protocol (AW, W, B, AR, R channels) to handle read/write requests from the master.
* **Register Map:** Exposes a software-accessible memory map for controlling the IP:
    * `0x00 (CONTROL)`: Write `1` to `start` (bit 0), Read `1` from `done` (bit 1).
    * `0x04 (KEY)`: Read/Write register for the encryption key.
    * `0x08 (DATA_IN)`: Read/Write register for the plaintext data.
    * `0x0C (DATA_OUT)`: Read-only register for the ciphertext result.

### 2. IP Core Stub (`aes_stub`)

To simulate a real-world accelerator (like a crypto or signal processing core), the AXI slave instantiates a simple, single-cycle AES stub that performs `data_out = data_in ^ key`.

***

## Verification Methodology (UVM)

The testbench is a complete, reusable AXI4-Lite Master VIP designed to test any AXI-compliant slave.

### 1. AXI Master VIP Components

* **`axi_driver.sv`:** This is the core of the VIP. It translates high-level, abstract commands (e.g., "Write 0xDEADBEEF to address 0x04") into the full, cycle-accurate AXI4-Lite bus protocol, managing all channel handshakes (`AWVALID`/`AWREADY`, `WVALID`/`WREADY`, etc.).
* **`axi_monitor.sv`:** Passively snoops the AXI bus and reconstructs `axi_tx` transactions, capturing both read and write operations, which it forwards to the scoreboard.
* **`axi_tx.sv`:** The transaction class defining the abstract `READ` or `WRITE` operations.

### 2. Test Sequence (`axi_base_test.sv`)

The test sequence (`axi_test_seq`) mimics the exact control flow a software driver would execute:

1.  **WRITE** `0xDEADBEEF` to the `KEY` register.
2.  **WRITE** `0x12345678` to the `DATA_IN` register.
3.  **WRITE** `1` to the `CONTROL` register to start the core.
4.  **POLL** the `CONTROL` register (with a delay) in a loop until the `done` bit (bit 1) is high.
5.  **READ** the final result from the `DATA_OUT` register.

### 3. Scoreboard (`axi_scoreboard.sv`)

The scoreboard validates the entire system. It maintains an internal, high-level "golden model" of the DUT's registers.

* On a **WRITE**, it updates its internal registers.
* On a **READ** from `DATA_OUT`, it calculates the expected result (`0xDEADBEEF ^ 0x12345678`) and compares it to the data read back from the DUT, flagging a `UVM_ERROR` on any mismatch.

***

## Software Driver (`aes_soc_driver.c`)

To prove the system's readiness for **hardware/software co-design**, this project includes a bare-metal C-driver. This file contains the C functions (e.g., `aes_encrypt_blocking`) that an embedded software engineer would write to run on an ARM processor (like in a Xilinx Zynq SoC) to control this exact Verilog module.

This C-driver's logic **perfectly mirrors** the UVM test sequence, proving the verification strategy directly corresponds to the real-world software use case.

## Final Result

The test **PASSED** with **0 UVM_ERRORs**, confirming that the AXI Master VIP, the AXI Slave RTL, the register map, and the core IP logic are all functioning correctly.