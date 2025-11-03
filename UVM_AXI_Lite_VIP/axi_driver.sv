// axi_driver.sv
// This is our AXI4-Lite Master VIP Driver.
// It translates high-level axi_tx commands into
// cycle-accurate AXI bus protocol.

class axi_driver extends uvm_driver #(axi_tx);

    `uvm_component_utils(axi_driver)

    virtual axi_lite_if vif; // Handle to the AXI interface
    
    function new(string name = "axi_driver", uvm_component parent);
        super.new(name, parent);
    endfunction

    // Get the virtual interface from the config_db
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("VIF_ERROR", "Failed to get virtual interface 'vif' from config_db")
        end
    endfunction : build_phase

    // Main task to drive transactions
    virtual task run_phase(uvm_phase phase);
        // Drive reset at the start (Active LOW)
        // This will now correctly drive the interface's internal 'ARESETn' signal
        vif.UVM_MASTER.ARESETn <= 1'b0;
        repeat(5) @(vif.master_cb);
        vif.UVM_MASTER.ARESETn <= 1'b1;
        `uvm_info(get_full_name(), "Reset released.", UVM_MEDIUM)
        @(vif.master_cb);
        
        forever begin
            axi_tx tx;
            
            // Get the next high-level transaction
            seq_item_port.get_next_item(tx);
            
            `uvm_info(get_full_name(), $sformatf("Driving new transaction: %s to %h", tx.op.name(), tx.addr), UVM_MEDIUM)

            if (tx.op == AXI_WRITE) begin
                run_write_tx(tx);
            end
            else if (tx.op == AXI_READ) begin
                run_read_tx(tx);
            end
            
            // Tell the sequencer we are done
            seq_item_port.item_done();
        end
    endtask : run_phase


    // --- AXI Write Transaction ---
    virtual task run_write_tx(axi_tx tx);
        // 1. Write Address Phase
        @(vif.master_cb);
        vif.master_cb.AWVALID <= 1'b1;
        vif.master_cb.AWADDR  <= tx.addr;
        vif.master_cb.AWPROT  <= 3'b000; // Default
        
        // 2. Write Data Phase (can happen in parallel)
        vif.master_cb.WVALID <= 1'b1;
        vif.master_cb.WDATA  <= tx.wdata;
        vif.master_cb.WSTRB  <= 4'b1111; // Write all 4 bytes
        
        // 3. Wait for both AWREADY and WREADY
        wait (vif.master_cb.AWREADY && vif.master_cb.WREADY);
        @(vif.master_cb);
        vif.master_cb.AWVALID <= 1'b0;
        vif.master_cb.WVALID  <= 1'b0;
        
        // 4. Write Response Phase
        vif.master_cb.BREADY <= 1'b1;
        wait (vif.master_cb.BVALID);
        @(vif.master_cb);
        vif.master_cb.BREADY <= 1'b0;
        
        `uvm_info(get_full_name(), $sformatf("Write to %h complete.", tx.addr), UVM_HIGH)
    endtask : run_write_tx
    
    
    // --- AXI Read Transaction ---
    virtual task run_read_tx(axi_tx tx);
        // 1. Read Address Phase
        @(vif.master_cb);
        vif.master_cb.ARVALID <= 1'b1;
        vif.master_cb.ARADDR  <= tx.addr;
        vif.master_cb.ARPROT  <= 3'b000; // Default
        
        wait (vif.master_cb.ARREADY);
        @(vif.master_cb);
        vif.master_cb.ARVALID <= 1'b0;
        
        // 2. Read Data Phase
        vif.master_cb.RREADY <= 1'b1;
        wait (vif.master_cb.RVALID);
        
        // Capture the data
        tx.rdata = vif.master_cb.RDATA;
        
        @(vif.master_cb);
        vif.master_cb.RREADY <= 1'b0;
        
        `uvm_info(get_full_name(), $sformatf("Read from %h complete. Data: %h", tx.addr, tx.rdata), UVM_HIGH)
    endtask : run_read_tx

endclass : axi_driver