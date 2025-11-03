// axi_tx.sv
// Defines the high-level AXI transaction

typedef enum { AXI_WRITE, AXI_READ } axi_op_e;

class axi_tx extends uvm_sequence_item;

    // --- Inputs ---
    rand axi_op_e  op;     // Read or Write
    rand bit [31:0] addr;   // 32-bit Address
    rand bit [31:0] wdata;  // 32-bit Write Data
    
    // --- Output (for Scoreboard) ---
    bit [31:0] rdata;  // 32-bit Read Data

    // UVM Factory Registration
    `uvm_object_utils_begin(axi_tx)
        `uvm_field_enum(axi_op_e, op, UVM_ALL_ON)
        `uvm_field_int(addr, UVM_ALL_ON)
        `uvm_field_int(wdata, UVM_ALL_ON)
        `uvm_field_int(rdata, UVM_ALL_ON)
    `uvm_object_utils_end

    // Constructor
    function new(string name = "axi_tx");
        super.new(name);
    endfunction

endclass : axi_tx