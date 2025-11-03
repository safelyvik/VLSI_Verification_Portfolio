// sbox_env.sv
// Builds and connects the Agent and the Scoreboard.

class sbox_env extends uvm_env;

    `uvm_component_utils(sbox_env)

    sbox_agent      m_agent;
    sbox_scoreboard m_scoreboard;

    function new(string name = "sbox_env", uvm_component parent);
        super.new(name, parent);
    endfunction

    // build_phase: Create the agent and scoreboard
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_agent      = sbox_agent::type_id::create("m_agent", this);
        m_scoreboard = sbox_scoreboard::type_id::create("m_scoreboard", this);
    endfunction : build_phase

    // connect_phase: Connect the Monitor's output to the Scoreboard's input
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // Connect the monitor's analysis port to the scoreboard's analysis port
        m_agent.m_monitor.ap.connect(m_scoreboard.ap);
    endfunction : connect_phase

endclass : sbox_env