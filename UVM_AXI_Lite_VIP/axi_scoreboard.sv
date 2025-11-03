// axi_scoreboard.sv
// This scoreboard verifies the AXI slave logic.
// It tracks the register values and predicts the AES output.

class axi_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(axi_scoreboard)

    // Port to receive transactions from the monitor
    uvm_analysis_imp #(axi_tx, axi_scoreboard) ap;

    // --- Internal Memory Model (Golden Model) ---
    // These registers mirror the DUT's registers
    local bit [31:0] slv_reg_key;
    local bit [31:0] slv_reg_data_in;

    // Register addresses (must match design.sv)
    localparam ADDR_KEY      = 32'h04;
    localparam ADDR_DATA_IN  = 32'h08;
    localparam ADDR_DATA_OUT = 32'h0C;

    function new(string name = "axi_scoreboard", uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    // write function: Called when the monitor sends a transaction
    virtual function void write(axi_tx tx);
        
        `uvm_info(get_full_name(), $sformatf("Scoreboard received %s transaction to %h", tx.op.name(), tx.addr), UVM_HIGH)

        // Based on the transaction type, update our local memory or check the data
        if (tx.op == AXI_WRITE) begin
            // Update our internal golden model
            case (tx.addr)
                ADDR_KEY:     slv_reg_key     = tx.wdata;
                ADDR_DATA_IN: slv_reg_data_in = tx.wdata;
                default:      ; // Write to control or invalid address, we don't care
            endcase
        end
        else if (tx.op == AXI_READ) begin
            // If this was a read from the DATA_OUT register, check it
            if (tx.addr == ADDR_DATA_OUT) begin
                bit [31:0] expected_data;
                
                // 1. Calculate the expected result based on our golden model
                //    (Our stub's logic is just data_in ^ key)
                expected_data = slv_reg_data_in ^ slv_reg_key;
                
                // 2. Compare with the data read back from the DUT
                if (tx.rdata == expected_data) begin
                    `uvm_info(get_full_name(), $sformatf("--- CHECK PASSED! --- READ from %h. Expected: %h, Got: %h",
                                tx.addr, expected_data, tx.rdata), UVM_MEDIUM)
                end else begin
                    `uvm_error(get_full_name(), $sformatf("--- CHECK FAILED! --- READ from %h. Expected: %h, Got: %h",
                                tx.addr, expected_data, tx.rdata))
                end
            end
        end
        
    endfunction : write
    
endclass : axi_scoreboard