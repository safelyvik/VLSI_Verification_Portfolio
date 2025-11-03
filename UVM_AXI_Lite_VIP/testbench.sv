// testbench.sv
// Defines the AXI-Lite interface and the top-level module

`include "uvm_macros.svh"
`include "axi_pkg.sv" 

import uvm_pkg::*;
import axi_pkg::*;

// --- 1. The AXI4-Lite Interface ---
// ACLK is the only input. ARESETn is now an internal signal.
interface axi_lite_if (input bit ACLK);

    logic        ARESETn; // <<< CHANGED: No longer an input port
    
    // Write Address Channel
    logic [31:0] AWADDR;
    logic [2:0]  AWPROT;
    logic        AWVALID;
    logic        AWREADY;
    
    // Write Data Channel
    logic [31:0] WDATA;
    logic [3:0]  WSTRB;
    logic        WVALID;
    logic        WREADY;
    
    // Write Response Channel
    logic [1:0]  BRESP;
    logic        BVALID;
    logic        BREADY;
    
    // Read Address Channel
    logic [31:0] ARADDR;
    logic [2:0]  ARPROT;
    logic        ARVALID;
    logic        ARREADY;
    
    // Read Data Channel
    logic [31:0] RDATA;
    logic [1:0]  RRESP;
    logic        RVALID;
    logic        RREADY;

    // Clocking block for the UVM Master (Driver)
    clocking master_cb @(posedge ACLK);
        default input #1 output #1;
        // Write channels
        output AWADDR, AWPROT, AWVALID;
        input  AWREADY;
        output WDATA, WSTRB, WVALID;
        input  WREADY;
        input  BRESP, BVALID;
        output BREADY;
        // Read channels
        output ARADDR, ARPROT, ARVALID;
        input  ARREADY;
        input  RDATA, RRESP, RVALID;
        output RREADY;
    endclocking
    
    // Clocking block for the UVM Monitor
    clocking monitor_cb @(posedge ACLK);
        default input #1 output #1;
        // Monitor ALL signals
        input AWADDR, AWPROT, AWVALID, AWREADY;
        input WDATA, WSTRB, WVALID, WREADY;
        input BRESP, BVALID, BREADY;
        input ARADDR, ARPROT, ARVALID, ARREADY;
        input RDATA, RRESP, RVALID, RREADY;
        input ARESETn; // Monitor still *inputs* ARESETn
    endclocking

    // Modports
    modport UVM_MASTER (clocking master_cb, output ARESETn); // Driver *outputs* ARESETn
    modport UVM_MONITOR (clocking monitor_cb); // Monitor *inputs* ARESETn

endinterface : axi_lite_if


// --- 2. The Top-Level Module ---
module top;
    bit ACLK;
    // bit ARESETn; // <<< REMOVED: No longer a top-level wire

    // Clock Generator
    initial ACLK = 0;
    always #5 ACLK = ~ACLK; // 100MHz clock  <<<--- CLK TYPO IS FIXED

    // Instantiate the interface
    axi_lite_if axi_if (.ACLK(ACLK)); // <<< CHANGED: No longer connecting ARESETn here

    // Instantiate the DUT (our AXI Slave)
    aes_axi_slave dut (
        .S_AXI_ACLK(ACLK),
        .S_AXI_ARESETn(axi_if.ARESETn), // <<< CORRECTED: Connect DUT reset to the interface's internal signal
        
        .S_AXI_AWADDR(axi_if.AWADDR),
        .S_AXI_AWPROT(axi_if.AWPROT),
        .S_AXI_AWVALID(axi_if.AWVALID),
        .S_AXI_AWREADY(axi_if.AWREADY),
        
        .S_AXI_WDATA(axi_if.WDATA),
        .S_AXI_WSTRB(axi_if.WSTRB),
        .S_AXI_WVALID(axi_if.WVALID),
        .S_AXI_WREADY(axi_if.WREADY),
        
        .S_AXI_BRESP(axi_if.BRESP),
        .S_AXI_BVALID(axi_if.BVALID),
        .S_AXI_BREADY(axi_if.BREADY),
        
        .S_AXI_ARADDR(axi_if.ARADDR),
        .S_AXI_ARPROT(axi_if.ARPROT),
        .S_AXI_ARVALID(axi_if.ARVALID),
        .S_AXI_ARREADY(axi_if.ARREADY),
        
        .S_AXI_RDATA(axi_if.RDATA),
        .S_AXI_RRESP(axi_if.RRESP),
        .S_AXI_RVALID(axi_if.RVALID),
        .S_AXI_RREADY(axi_if.RREADY)
    );

    // Initial block to start the UVM test
    initial begin
        // Place the interface into the UVM config database
        uvm_config_db#(virtual axi_lite_if)::set(null, "*", "vif", axi_if);
        
        // Reset logic is now correctly in the driver
        
        // Run the UVM test
        run_test("axi_base_test");
    end

endmodule : top