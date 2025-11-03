// sbox_sequencer.sv
// Standard sequencer for sbox_tx transactions.

class sbox_sequencer extends uvm_sequencer #(sbox_tx);

    `uvm_component_utils(sbox_sequencer)

    function new(string name = "sbox_sequencer", uvm_component parent);
        super.new(name, parent);
    endfunction

endclass : sbox_sequencer