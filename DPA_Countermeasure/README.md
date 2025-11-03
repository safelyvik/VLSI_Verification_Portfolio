# Project 2: DPA Countermeasure (Masked S-Box) Verification

This project demonstrates both offensive and defensive hardware security. It is composed of two distinct parts:

1.  **The Attack (`cpa_attack_simulation.py`):** A Python script that simulates a Correlation Power Analysis (CPA) attack to prove the threat model and recover a secret key from a "leaky" (non-masked) device.
2.  **The Defense (UVM Project):** A complete UVM testbench that verifies the **functional correctness** of a Boolean-masked AES S-Box, which is a standard RTL countermeasure against this exact attack.

---

## 1. The Threat: Correlation Power Analysis (CPA)

A "naive" AES implementation (like a simple ROM-based S-Box) is vulnerable to side-channel attacks. An attacker can monitor the chip's power consumption, correlate it against the data being processed, and statistically extract the secret key.

### Attack Simulation (`cpa_attack_simulation.py`)

This Python script models the entire "hacking" process:
* **Power Model:** It uses the **Hamming Weight (HW)** model, which assumes that the power consumed by the S-Box is proportional to the number of '1's in its output bits.
* **Trace Simulation:** It generates a set of 100 simulated power traces, injecting a small "leak" (the HW of the *actual* S-Box output) into a large amount of random noise.
* **Correlation:** The script iterates through all 256 possible key guesses. For each guess, it calculates a *hypothetical* power consumption vector and correlates it (using the Pearson coefficient) against the measured traces.
* **Result:** The key guess that produces the highest correlation is the correct one. This script successfully recovers the secret key, proving the viability of the attack.


---

## 2. The Defense: Boolean Masking (The DUT)

To prevent this attack, we can't process the real data `x`. We must use **Boolean Masking**.

1.  A random 8-bit **mask (`m`)** is generated.
2.  The input is "split" into two random-looking shares:
    * `x_m = x ^ m` (the masked data)
    * `m` (the mask itself)
3.  The `masked_sbox` (our DUT) is a complex piece of RTL designed to take `x_m` and `m` as inputs and compute the *masked output* (`y_m`) **without the secret value `x` ever existing on its own.**
4.  The final result `y = S(x)` can only be recovered by an *internal* part of the chip by computing `y = y_m ^ m`.

Since the internal values (`x_m`, `y_m`) are now statistically uncorrelated with the real data, the power analysis attack fails.

---

## 3. The Verification (UVM Environment)

This UVM project's goal is to prove that this complex `masked_sbox` (the defense) is **functionally correct**.

* **Test Sequence (`sbox_test_seq`):**
    * Runs a 256-iteration loop to test every possible S-Box input (`x = 0` to `255`).
    * For *each* test, it also generates a new, random 8-bit mask `m`.
    * It calculates `x_m = x ^ m` and sends `x_m` and `m` to the driver.

* **Scoreboard (`sbox_scoreboard.sv`):**
    This is the core of the verification. It receives the `y_m` (masked output) from the monitor and performs the following check:

    1.  **Unmask DUT Result:** It calculates the functional output from the DUT:
        `y_dut = y_m ^ m`

    2.  **Get Golden Model Result:** It calculates the *expected* output by passing the *original, unmasked* `x` to the `reference_sbox` (our golden model).
        `y_expected = reference_sbox.S(x)`

    3.  **Compare:** It checks `if (y_dut != y_expected)`, throwing a `UVM_ERROR` on any mismatch.

### Result

The simulation ran all 256 test cases and passed with **0 UVM_ERRORs** and **0 UVM_FATALs**, proving that the masked S-Box countermeasure is 100% functionally correct.

---

## 🗃️ Repository Contents

| File Group | Purpose | Notes |
| :--- | :--- | :--- |
| `design.sv` | **Design Source (DUT)** | Contains the `masked_sbox` (the defense) module. |
| `testbench.sv` | **Top-Level Setup** | Instantiates the DUT, interface, and `reference_sbox` (golden model). |
| `cpa_attack_simulation.py` | **Attack Simulation** | The Python/Numpy script that proves the CPA threat model. |
| `sbox_pkg.sv` | **UVM Package** | Central file linking all UVM classes. |
| `sbox_scoreboard.sv` | **Scoreboard** | Implements the `y_dut = y_expected` check. |
| `sbox_base_test.sv` | **UVM Test** | Runs the 256-iteration functional coverage sequence. |