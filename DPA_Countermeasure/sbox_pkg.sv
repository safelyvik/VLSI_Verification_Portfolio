// sbox_pkg.sv
// Central package to import UVM and include all
// of our testbench class files.

package sbox_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // Include all UVM components
    `include "sbox_tx.sv"
    
    `include "sbox_sequencer.sv"
    `include "sbox_driver.sv"
    `include "sbox_monitor.sv"
    `include "sbox_scoreboard.sv"
    `include "sbox_agent.sv"
    `include "sbox_env.sv"
    `include "sbox_base_test.sv"

endpackage : sbox_pkg