// axi_base_test.sv
// Defines the actual test sequence and the base test case.

// --- 1. The AXI Test Sequence ---
// This sequence mimics the C-driver, telling the AXI Master VIP
// what to write and read.

class axi_test_seq extends uvm_sequence #(axi_tx);

    `uvm_object_utils(axi_test_seq)

    // Register addresses (must match design.sv)
    localparam ADDR_CONTROL   = 32'h00; // [0]=start, [1]=done
    localparam ADDR_KEY       = 32'h04;
    localparam ADDR_DATA_IN   = 32'h08;
    localparam ADDR_DATA_OUT  = 32'h0C;

    function new(string name = "axi_test_seq");
        super.new(name);
    endfunction

    virtual task body();
        axi_tx tx; // Our transaction object
        bit [31:0] read_status;

        `uvm_info(get_full_name(), "--- Starting AXI Crypto Core Test Sequence ---", UVM_MEDIUM)

        // 1. Create a new transaction object
        tx = axi_tx::type_id::create("tx");

        // 2. Write the Key
        start_item(tx);
        tx.op   = AXI_WRITE;
        tx.addr = ADDR_KEY;
        tx.wdata = 32'hDEADBEEF; // Test Key
        finish_item(tx);
        `uvm_info(get_full_name(), "Key written.", UVM_MEDIUM)

        // 3. Write the Data to encrypt
        start_item(tx);
        tx.op   = AXI_WRITE;
        tx.addr = ADDR_DATA_IN;
        tx.wdata = 32'h12345678; // Test Data
        finish_item(tx);
        `uvm_info(get_full_name(), "Data written.", UVM_MEDIUM)

        // 4. Start the AES Core
        start_item(tx);
        tx.op   = AXI_WRITE;
        tx.addr = ADDR_CONTROL;
        tx.wdata = 32'h00000001; // Write '1' to the 'start' bit (bit 0)
        finish_item(tx);
        `uvm_info(get_full_name(), "AES core started.", UVM_MEDIUM)
        
        // 5. Poll for completion (the "C-code" way)
        // We will read the control register until the 'done' bit (bit 1) is high.
        read_status = 0;
        `uvm_info(get_full_name(), "Polling for 'done' bit...", UVM_MEDIUM)
        while (read_status[1] == 0) begin
            #50ns; // <<<--- BUG FIX: Changed from #10ns to #50ns
            start_item(tx);
            tx.op   = AXI_READ;
            tx.addr = ADDR_CONTROL;
            finish_item(tx);
            read_status = tx.rdata; // Get the read data back
        end
        `uvm_info(get_full_name(), "'Done' bit detected!", UVM_MEDIUM)

        // 6. Read the final encrypted data from the output register
        start_item(tx);
        tx.op   = AXI_READ;
        tx.addr = ADDR_DATA_OUT;
        finish_item(tx);
        `uvm_info(get_full_name(), $sformatf("Result read from DUT: %h", tx.rdata), UVM_MEDIUM)
        
        `uvm_info(get_full_name(), "--- AXI Crypto Core Test Sequence Finished ---", UVM_MEDIUM)

    endtask : body
    
endclass : axi_test_seq


// --- 2. The Base Test ---
// This test builds the environment and starts the sequence.

class axi_base_test extends uvm_test;

    `uvm_component_utils(axi_base_test)

    axi_env m_env; // Handle to the environment

    function new(string name = "axi_base_test", uvm_component parent);
        super.new(name, parent);
    endfunction

    // build_phase: Create the environment
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_env = axi_env::type_id::create("m_env", this);
    endfunction : build_phase

    // run_phase: Raise/drop objection and start the sequence
    virtual task run_phase(uvm_phase phase);
        axi_test_seq seq;
        
        // 1. Raise objection (prevents test from ending prematurely)
        phase.raise_objection(this);
        
        `uvm_info(get_full_name(), "--- axi_base_test run_phase starting ---", UVM_LOW)
        
        // 2. Create the sequence
        seq = axi_test_seq::type_id::create("seq");
        
        // 3. Start the sequence on the agent's sequencer
        seq.start(m_env.m_agent.m_sequencer);
        
        // 4. Give it a little time for the scoreboard to finish checking
        #100ns; 
        
        // 5. Drop objection (allows test to end)
        phase.drop_objection(this);
        
        `uvm_info(get_full_name(), "--- axi_base_test run_phase finished ---", UVM_LOW)

    endtask : run_phase

endclass : axi_base_test