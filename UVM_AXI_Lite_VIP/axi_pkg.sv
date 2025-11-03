// axi_pkg.sv
// Central package to import UVM and include all
// of our testbench class files.

package axi_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // Transaction
    `include "axi_tx.sv"
    
    // UVM Components (We will create these)
    `include "axi_sequencer.sv"
    `include "axi_driver.sv"
    `include "axi_monitor.sv"
    `include "axi_scoreboard.sv"
    `include "axi_agent.sv"
    `include "axi_env.sv"
    `include "axi_base_test.sv"

endpackage : axi_pkg