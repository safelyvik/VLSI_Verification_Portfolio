// sbox_driver.sv
// Drives the DUT inputs based on transactions from the sequencer.

class sbox_driver extends uvm_driver #(sbox_tx);

    `uvm_component_utils(sbox_driver)

    virtual sbox_if vif; // Handle to the virtual interface

    function new(string name = "sbox_driver", uvm_component parent);
        super.new(name, parent);
    endfunction

    // Get the virtual interface from the config_db
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual sbox_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("VIF_ERROR", "Failed to get virtual interface 'vif' from config_db")
        end
    endfunction : build_phase

    // Main task to drive the transaction
    virtual task run_phase(uvm_phase phase);
        
        // --- ADDED RESET LOGIC HERE ---
        `uvm_info(get_full_name(), "Applying reset...", UVM_MEDIUM)
        vif.DRIVER.rst <= 1'b1;
        repeat(5) @(vif.driver_cb);
        vif.DRIVER.rst <= 1'b0;
        `uvm_info(get_full_name(), "Reset released.", UVM_MEDIUM)
        @(vif.driver_cb);
        // --- END OF RESET LOGIC ---
        
        forever begin
            sbox_tx tx;
            
            // Get the next transaction from the sequencer
            seq_item_port.get_next_item(tx);
            
            `uvm_info(get_full_name(), $sformatf("Driving new transaction (x=%h, m=%h)", tx.x, tx.m), UVM_MEDIUM)
            
            // Wait for DUT to be ready
            @(vif.driver_cb);
            wait (vif.driver_cb.busy == 1'b0);

            // Drive the DUT inputs
            vif.driver_cb.start   <= 1'b1;
            vif.driver_cb.x_m_in  <= tx.x_m; // Use the pre-calculated masked input
            vif.driver_cb.m_in    <= tx.m;
            
            @(vif.driver_cb); // Wait one cycle
            
            // De-assert start (it's a one-cycle pulse)
            vif.driver_cb.start <= 1'b0;
            
            // Wait for the DUT to finish its pipeline
            wait (vif.driver_cb.busy == 1'b0); // <<< CHANGED to wait for !busy
            
            `uvm_info(get_full_name(), "Transaction finished.", UVM_MEDIUM)

            // Tell the sequencer we are done
            seq_item_port.item_done();
        end
    endtask : run_phase

endclass : sbox_driver