# VLSI Design & Verification Portfolio

This repository contains a collection of high-value hardware design and verification projects developed in SystemVerilog, UVM, and Verilog. The projects demonstrate a complete, end-to-end skillset: from RTL design of high-performance FSMs and security countermeasures to the UVM-based verification of SoC bus protocols (AXI) and the C-drivers required for hardware/software co-design.

---

## 1. Professional Summary

A results-oriented VLSI Engineer specializing in the full-stack verification of secure, high-performance SoCs. This portfolio demonstrates end-to-end project execution, from RTL-level countermeasure design for hardware security to the development of reusable, protocol-level UVM VIPs for SoC integration.
Proficient in developing robust, reusable UVM testbenches from scratch to ensure functional correctness and security resilience of RTL designs. Proven expertise in:

* **RTL Design:** Implementing pipelined FSMs for streaming data (AES-GCM) and advanced hardware countermeasures (Boolean Masking) for side-channel attack mitigation.
* **Verification IP (VIP) Development:** Building protocol-compliant, reusable UVM AXI4-Lite Master VIP to validate custom IP.
* **SoC Integration:** Verifying AXI-based register maps and control logic, bridging the gap between hardware accelerators and embedded processors.
* **Hardware Security:** Simulating and defending against Differential Power Analysis (DPA/CPA) attacks.
* **HW/SW Co-Design:** Writing the equivalent bare-metal C-drivers for verified AXI peripherals, demonstrating a full-stack understanding from software to gates.

---

## 2. Technical Skills

| Domain | Skills & Technologies |
| :--- | :--- |
| **Verification** | SystemVerilog, UVM (Universal Verification Methodology), OVM |
| **Methodology** | UVM Testbench Architecture, VIP Development, Scoreboarding, Functional Coverage |
| **Design** | Verilog, RTL Design, Pipelined FSMs, AXI4-Lite Slave Design, HW/SW Co-Design |
| **Protocols** | AXI4-Lite, AMBA, I2C, SPI, UART |
| **Security** | Side-Channel Analysis (DPA/CPA), Hardware Masking, Authenticated Encryption (AEAD) |
| **Tools** | Cadence Xcelium, Synopsys VCS, Siemens Questa/ModelSim |
| **Languages** | Python (Numpy, Matplotlib), C, SystemVerilog, Verilog, Tcl |
| **Domains** | SoC Integration, Hardware Security, Signal Processing (Radar/RF), Cryptography |

---

## 3. Project Showcase

Below are three high-impact projects. Each is self-contained in its own directory with a detailed technical README.

### Project 1: UVM Verification of AES-GCM Controller

**Folder:** `Project_1_AES_GCM_Controller/`

**Problem Solved:** Standard encryption (like AES-CTR) only provides confidentiality, not integrity. An attacker can flip bits in an encrypted stream, and the receiver will decrypt corrupted data without ever knowing. This is a catastrophic failure in defense and aerospace systems.

**My Solution:**
* **RTL:** Designed a pipelined, multi-state FSM (`gcm_controller`) that correctly sequences the parallel operation of an AES core (for encryption) and a GMAC core (for authentication).
* **UVM:** Built a UVM testbench that uses a Ready-Valid handshake to stream blocks of AAD and Plaintext data to the DUT, verifying its ability to handle continuous, high-throughput data.
* **Scoreboard:** The scoreboard verifies the final encrypted ciphertext and, most importantly, the Authentication Tag, proving the design guarantees both confidentiality and integrity.

**Industry Application (Aerospace & Defense):** This RTL logic is critical for COMSEC (Communications Security) in A&D systems. It is a required building block for secure military/government communication links (e.g., in an SDR signal chain) and ensures the integrity of firmware in secure boot processes. The verification proves its stability in a high-throughput, streaming data environment.

### Project 2: DPA Countermeasure (Masked S-Box) Verification

**Folder:** `Project_2_DPA_Countermeasure/`

**Problem Solved:** Hardware leaks information. A "secure" chip can have its secret keys stolen by an attacker who monitors its power consumption or electromagnetic (EM) field. This is known as a Side-Channel Attack (DPA/CPA).

**My Solution:** This project demonstrates the full "Attacker and Defender" cycle:
* **The Attack (Python):** I first wrote a Python script (`cpa_attack_simulation.py`) that simulates a Correlation Power Analysis (CPA) attack. It successfully recovers a secret key from simulated power traces, proving the threat is real.
* **The Defense (RTL):** I implemented the standard industry countermeasure: a Boolean-Masked AES S-Box. This `masked_sbox` (in `design.sv`) processes data in a "masked" form (`x_m = x ^ m`), making its power consumption statistically random and uncorrelated to the secret data.
* **The Verification (UVM):** I built a UVM testbench that runs a 256-iteration test. It sends every possible input (`x`) with a random mask (`m`) to the DUT and verifies that the unmasked output (`y = y_m ^ m`) is 100% functionally correct, proving the countermeasure works without corrupting the data.

**Industry Application (Aerospace & Defense):** This is a critical hardware security skill for A&D and government clients. It proves I can design and verify RTL that is resilient to physical, non-invasive attacks. This methodology is used to protect master keys, secure anti-tamper mechanisms, and validate the security of all cryptographic IP before tape-out.

### Project 3: Reusable UVM AXI4-Lite VIP for SoC Integration

**Folder:** `UVM_AXI_Lite_VIP/`

**Problem Solved:** Custom accelerators (like crypto engines, AI/ML cores, or radar signal processors) are useless unless they can be controlled by a main CPU. The #1 challenge in SoC design is integrating these custom IP blocks with a standard processor bus like AXI.

**My Solution:**
* **RTL:** I designed a synthesizable AXI4-Lite slave wrapper (`aes_axi_slave`) with a full register map (Control, Status, Data_In, Data_Out) around a generic crypto stub.
* **UVM (VIP):** I built a reusable AXI4-Lite Master VIP from scratch. The driver (`axi_driver.sv`) translates abstract READ/WRITE commands into the full, cycle-accurate AXI bus protocol.
* **HW/SW Co-Design:** My test sequence (`axi_test_seq.sv`) mimics the exact logic of an embedded software driver: it writes data to registers, starts the core, polls the status register for the done bit, and then reads the result. To prove this, I also wrote the equivalent `aes_soc_driver.c` file that an embedded engineer would run on the ARM processor.

**Industry Application (Aerospace & Defense):** This prokect is the exact workflow for a deep tech company. It proves I can understand reusable AXI-compliant VIPs, which are essential for verifying any SoC. The "AES stub" is a placeholder—it could be swapped out for any IP core, such as a Radar MTI filter (from a MATLAB/Python model), an RF Front-End (RFFE) controller, or a high-speed data converter, and this VIP would verify it without modification.