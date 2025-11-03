// sbox_agent.sv
// Builds and connects the Driver, Sequencer, and Monitor.

class sbox_agent extends uvm_agent;

    `uvm_component_utils(sbox_agent)

    sbox_driver    m_driver;
    sbox_monitor   m_monitor;
    sbox_sequencer m_sequencer;

    function new(string name = "sbox_agent", uvm_component parent);
        super.new(name, parent);
    endfunction

    // build_phase: Create the components
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_monitor = sbox_monitor::type_id::create("m_monitor", this);
        m_driver = sbox_driver::type_id::create("m_driver", this);
        m_sequencer = sbox_sequencer::type_id::create("m_sequencer", this);
    endfunction : build_phase

    // connect_phase: Link the driver and sequencer, and link monitor to environment (later)
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
    endfunction : connect_phase

endclass : sbox_agent