// axi_sequencer.sv
// Standard sequencer for axi_tx transactions.

class axi_sequencer extends uvm_sequencer #(axi_tx);

    `uvm_component_utils(axi_sequencer)

    function new(string name = "axi_sequencer", uvm_component parent);
        super.new(name, parent);
    endfunction

endclass : axi_sequencer