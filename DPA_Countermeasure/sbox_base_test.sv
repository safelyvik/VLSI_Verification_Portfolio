// sbox_base_test.sv
// Defines the stimulus sequence and the top-level test case.

// --- 1. The Stimulus Sequence ---
class sbox_test_seq extends uvm_sequence #(sbox_tx);

    `uvm_object_utils(sbox_test_seq)

    function new(string name = "sbox_test_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Run 256 tests to cover every possible input to the S-Box
        for (int i = 0; i < 256; i++) begin
            sbox_tx tx;
            
            // 1. Create and randomize the transaction
            tx = sbox_tx::type_id::create("tx");
            start_item(tx);

            // Force input 'x' (the real data) to iterate 0 to 255
            // This ensures 100% functional coverage of the S-Box inputs
            if (!tx.randomize() with { 
                tx.x == i; 
            }) begin
                `uvm_fatal(get_full_name(), "Randomization failed!")
            end
            
            // 2. The pre_do function runs here, calculating x_m = x ^ m
            
            // 3. Send and wait for the driver to finish
            finish_item(tx);
        end
        
    endtask : body
    
endclass : sbox_test_seq


// --- 2. The Base Test ---
class sbox_base_test extends uvm_test;

    `uvm_component_utils(sbox_base_test)

    sbox_env m_env;

    function new(string name = "sbox_base_test", uvm_component parent);
        super.new(name, parent);
    endfunction

    // build_phase: Create the environment
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_env = sbox_env::type_id::create("m_env", this);
    endfunction : build_phase

    // run_phase: Start the stimulus
    virtual task run_phase(uvm_phase phase);
        sbox_test_seq seq;
        
        // 1. Raise objection
        phase.raise_objection(this);
        
        `uvm_info(get_full_name(), "Starting 256-point functional test on Masked S-Box...", UVM_MEDIUM)
        
        // 2. Create and start the sequence
        seq = sbox_test_seq::type_id::create("seq");
        seq.start(m_env.m_agent.m_sequencer);
        
        // 3. Wait for the test to complete
        // Since each S-Box takes ~5 cycles, 256 tests should finish relatively quickly.
        #2000ns; 

        // 4. Drop objection
        phase.drop_objection(this);
        
    endtask : run_phase

endclass : sbox_base_test