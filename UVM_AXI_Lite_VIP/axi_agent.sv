// axi_agent.sv
// Builds and connects the Driver, Sequencer, and Monitor.

class axi_agent extends uvm_agent;
    `uvm_component_utils(axi_agent)

    axi_driver    m_driver;
    axi_monitor   m_monitor;
    axi_sequencer m_sequencer;

    function new(string name = "axi_agent", uvm_component parent);
        super.new(name, parent);
    endfunction

    // build_phase: Create the components
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_monitor = axi_monitor::type_id::create("m_monitor", this);
        m_driver = axi_driver::type_id::create("m_driver", this);
        m_sequencer = axi_sequencer::type_id::create("m_sequencer", this);
    endfunction : build_phase

    // connect_phase: Link the driver and sequencer
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
    endfunction : connect_phase

endclass : axi_agent