// axi_monitor.sv
// This is the AXI4-Lite Monitor.
// It snoops the bus and reconstructs transactions.

class axi_monitor extends uvm_monitor;
    `uvm_component_utils(axi_monitor)

    virtual axi_lite_if vif; // Handle to the AXI interface
    uvm_analysis_port #(axi_tx) ap; // Port to send captured data to scoreboard

    function new(string name = "axi_monitor", uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    // Get the virtual interface from the config_db
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("VIF_ERROR", "Failed to get virtual interface 'vif' from config_db")
        end
    endfunction : build_phase

    // Main task to monitor the bus
    virtual task run_phase(uvm_phase phase);
        // We'll run two separate processes in parallel:
        // one for monitoring writes, one for monitoring reads.
        fork
            monitor_write_tx();
            monitor_read_tx();
        join
    endtask : run_phase
    
    
    // --- Monitor Write Transactions ---
    virtual task monitor_write_tx();
        axi_tx tx;
        
        forever begin
            // 1. Wait for a valid write address
            @(vif.monitor_cb);
            wait (vif.monitor_cb.AWVALID && vif.monitor_cb.AWREADY);
            
            tx = axi_tx::type_id::create("tx_write");
            tx.op = AXI_WRITE;
            tx.addr = vif.monitor_cb.AWADDR;
            
            // 2. Wait for the corresponding valid write data
            // (In AXI-Lite, AWREADY and WREADY often go high together)
            wait (vif.monitor_cb.WVALID && vif.monitor_cb.WREADY);
            tx.wdata = vif.monitor_cb.WDATA;
            
            // 3. Wait for the write response
            wait (vif.monitor_cb.BVALID && vif.monitor_cb.BREADY);
            
            `uvm_info(get_full_name(), $sformatf("MONITOR: Captured WRITE to %h, data %h", tx.addr, tx.wdata), UVM_HIGH)
            
            // 4. Send to scoreboard
            ap.write(tx);
        end
    endtask : monitor_write_tx

    
    // --- Monitor Read Transactions ---
    virtual task monitor_read_tx();
        axi_tx tx;
        
        forever begin
            // 1. Wait for a valid read address
            @(vif.monitor_cb);
            wait (vif.monitor_cb.ARVALID && vif.monitor_cb.ARREADY);
            
            tx = axi_tx::type_id::create("tx_read");
            tx.op = AXI_READ;
            tx.addr = vif.monitor_cb.ARADDR;
            
            // 2. Wait for the valid read data
            wait (vif.monitor_cb.RVALID && vif.monitor_cb.RREADY);
            tx.rdata = vif.monitor_cb.RDATA;
            
            `uvm_info(get_full_name(), $sformatf("MONITOR: Captured READ from %h, data %h", tx.addr, tx.rdata), UVM_HIGH)

            // 3. Send to scoreboard
            ap.write(tx);
        end
    endtask : monitor_read_tx

endclass : axi_monitor