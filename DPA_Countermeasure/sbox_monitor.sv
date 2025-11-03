// sbox_monitor.sv
// Captures the DUT's masked output (y_m) when processing is complete.

class sbox_monitor extends uvm_monitor;

    `uvm_component_utils(sbox_monitor)

    virtual sbox_if vif; // Handle to the virtual interface
    uvm_analysis_port #(sbox_tx) ap; // Port to send captured data to scoreboard

    function new(string name = "sbox_monitor", uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    // Get the virtual interface from the config_db
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual sbox_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("VIF_ERROR", "Failed to get virtual interface 'vif' from config_db")
        end
    endfunction : build_phase

    // Main task to capture the transaction
    virtual task run_phase(uvm_phase phase);
        forever begin
            sbox_tx tx;
            
            // Wait for the DUT to finish an operation
            @(vif.monitor_cb);
            wait (vif.monitor_cb.done == 1'b1);
            
            // Capture the output pins (y_m_out)
            tx = sbox_tx::type_id::create("tx");
            tx.y_m = vif.monitor_cb.y_m_out;
            
            // Also capture the input values (x_m and m) from the interface
            // This is crucial for the scoreboard check!
            tx.x_m = vif.monitor_cb.x_m_in;
            tx.m   = vif.monitor_cb.m_in; 

            `uvm_info(get_full_name(), $sformatf("Captured result y_m=%h for x_m=%h, m=%h", tx.y_m, tx.x_m, tx.m), UVM_MEDIUM)

            // Broadcast the captured transaction to the scoreboard
            ap.write(tx);
        end
    endtask : run_phase

endclass : sbox_monitor