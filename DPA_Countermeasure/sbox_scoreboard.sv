// sbox_scoreboard.sv
// Verifies the functional correctness of the Masked S-Box.

class sbox_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(sbox_scoreboard)

    uvm_analysis_imp #(sbox_tx, sbox_scoreboard) ap; // Port to receive transactions
    
    // String variable to store the path to the DUT (Reference Model)
    string ref_model_path;
    string rom_path; // Full path to the ROM inside the ref_model

    function new(string name = "sbox_scoreboard", uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    // build_phase: Get the path to the reference model
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        // Retrieve the path to the reference model instance from the config DB
        if (!uvm_config_db#(string)::get(this, "", "ref_model_path", ref_model_path)) begin
            `uvm_fatal("REF_ERROR", "Failed to get ref_model_path from config_db")
        end
        
        // Construct the full path to the ROM array
        rom_path = {ref_model_path, ".SBOX_ROM"};
        
    endfunction : build_phase

    // write function: Called when the monitor sends a transaction
    virtual function void write(sbox_tx tx);
        bit [7:0] y_unmasked_dut;
        bit [7:0] x_unmasked_in;
        bit [7:0] y_expected;
        bit [7:0] rom_value; // Variable to hold the read value

        // 1. Unmask the input data using the mask 'm'
        x_unmasked_in = tx.x_m ^ tx.m;
        
        // 2. Unmask the DUT's output (y_m ^ m)
        y_unmasked_dut = tx.y_m ^ tx.m; 

        // 3. Calculate the Golden Model/Expected Output
        // Use uvm_hdl_read to read the value from the ROM
        // This is the correct way to access Verilog from UVM
        if (!uvm_hdl_read($sformatf("%s[%0d]", rom_path, x_unmasked_in), rom_value)) begin
            `uvm_fatal("HDL_READ_FAIL", $sformatf("Failed to read from %s[%0d]", rom_path, x_unmasked_in))
        end
        y_expected = rom_value;
        
        // 4. Perform the check
        if (y_unmasked_dut == y_expected) begin
            `uvm_info(get_full_name(), $sformatf("CHECK PASSED! x=%h, S(x)=%h", x_unmasked_in, y_expected), UVM_HIGH)
        end else begin
            `uvm_error(get_full_name(), $sformatf("CHECK FAILED! x=%h. Expected S(x)=%h, but DUT unmasked to %h", 
                                                    x_unmasked_in, y_expected, y_unmasked_dut))
        end
        
    endfunction : write
    
endclass : sbox_scoreboard