// This is the Reference Model (Golden Model)
// MOVED here to be compiled before the UVM package.
module reference_sbox (
    input  wire [7:0] x_in,
    output reg  [7:0] s_out
);

    // The standard AES S-Box lookup table
    reg [7:0] SBOX_ROM [0:255];

    // Initialize the ROM with the AES S-Box values
    initial begin
        SBOX_ROM[ 0] = 8'h63; SBOX_ROM[ 1] = 8'h7c; SBOX_ROM[ 2] = 8'h77; SBOX_ROM[ 3] = 8'h7b;
        SBOX_ROM[ 4] = 8'hf2; SBOX_ROM[ 5] = 8'h6b; SBOX_ROM[ 6] = 8'h6f; SBOX_ROM[ 7] = 8'hc5;
        SBOX_ROM[ 8] = 8'h30; SBOX_ROM[ 9] = 8'h01; SBOX_ROM[10] = 8'h67; SBOX_ROM[11] = 8'h2b;
        SBOX_ROM[12] = 8'hfe; SBOX_ROM[13] = 8'hd7; SBOX_ROM[14] = 8'hab; SBOX_ROM[15] = 8'h76;
        SBOX_ROM[16] = 8'hca; SBOX_ROM[17] = 8'h82; SBOX_ROM[18] = 8'hc9; SBOX_ROM[19] = 8'h7d;
        SBOX_ROM[20] = 8'hfa; SBOX_ROM[21] = 8'h59; SBOX_ROM[22] = 8'h47; SBOX_ROM[23] = 8'hf0;
        SBOX_ROM[24] = 8'had; SBOX_ROM[25] = 8'hd4; SBOX_ROM[26] = 8'ha2; SBOX_ROM[27] = 8'haf;
        SBOX_ROM[28] = 8'h9c; SBOX_ROM[29] = 8'ha4; SBOX_ROM[30] = 8'h72; SBOX_ROM[31] = 8'hc0;
        SBOX_ROM[32] = 8'hb7; SBOX_ROM[33] = 8'hfd; SBOX_ROM[34] = 8'h93; SBOX_ROM[35] = 8'h26;
        SBOX_ROM[36] = 8'h36; SBOX_ROM[37] = 8'h3f; SBOX_ROM[38] = 8'hf7; SBOX_ROM[39] = 8'hcc;
        SBOX_ROM[40] = 8'h34; SBOX_ROM[41] = 8'ha5; SBOX_ROM[42] = 8'he5; SBOX_ROM[43] = 8'hf1;
        SBOX_ROM[44] = 8'h71; SBOX_ROM[45] = 8'hd8; SBOX_ROM[46] = 8'h31; SBOX_ROM[47] = 8'h15;
        SBOX_ROM[48] = 8'h04; SBOX_ROM[49] = 8'hc7; SBOX_ROM[50] = 8'h23; SBOX_ROM[51] = 8'hc3;
        SBOX_ROM[52] = 8'h18; SBOX_ROM[53] = 8'h96; SBOX_ROM[54] = 8'h05; SBOX_ROM[55] = 8'h9a;
        SBOX_ROM[56] = 8'h07; SBOX_ROM[57] = 8'h12; SBOX_ROM[58] = 8'h80; SBOX_ROM[59] = 8'he2;
        SBOX_ROM[60] = 8'heb; SBOX_ROM[61] = 8'h27; SBOX_ROM[62] = 8'hb2; SBOX_ROM[63] = 8'h75;
        SBOX_ROM[64] = 8'h09; SBOX_ROM[65] = 8'h83; SBOX_ROM[66] = 8'h2c; SBOX_ROM[67] = 8'h1a;
        SBOX_ROM[68] = 8'h1b; SBOX_ROM[69] = 8'h6e; SBOX_ROM[70] = 8'h5a; SBOX_ROM[71] = 8'ha0;
        SBOX_ROM[72] = 8'h52; SBOX_ROM[73] = 8'h3b; SBOX_ROM[74] = 8'hd6; SBOX_ROM[75] = 8'hb3;
        SBOX_ROM[76] = 8'h29; SBOX_ROM[77] = 8'he3; SBOX_ROM[78] = 8'h2f; SBOX_ROM[79] = 8'h84;
        SBOX_ROM[80] = 8'h53; SBOX_ROM[81] = 8'hd1; SBOX_ROM[82] = 8'h00; SBOX_ROM[83] = 8'hed;
        SBOX_ROM[84] = 8'h20; SBOX_ROM[85] = 8'hfc; SBOX_ROM[86] = 8'hb1; SBOX_ROM[87] = 8'h5b;
        SBOX_ROM[88] = 8'h6a; SBOX_ROM[89] = 8'hcb; SBOX_ROM[90] = 8'hbe; SBOX_ROM[91] = 8'h39;
        SBOX_ROM[92] = 8'h4a; SBOX_ROM[93] = 8'h4c; SBOX_ROM[94] = 8'h58; SBOX_ROM[95] = 8'hcf;
        SBOX_ROM[96] = 8'hd0; SBOX_ROM[97] = 8'hef; SBOX_ROM[98] = 8'haa; SBOX_ROM[99] = 8'hfb;
        SBOX_ROM[100] = 8'h43; SBOX_ROM[101] = 8'h4d; SBOX_ROM[102] = 8'h33; SBOX_ROM[103] = 8'h85;
        SBOX_ROM[104] = 8'h45; SBOX_ROM[105] = 8'hf9; SBOX_ROM[106] = 8'h02; SBOX_ROM[107] = 8'h7f;
        SBOX_ROM[108] = 8'h50; SBOX_ROM[109] = 8'h3c; SBOX_ROM[110] = 8'h9f; SBOX_ROM[111] = 8'ha8;
        SBOX_ROM[112] = 8'h51; SBOX_ROM[113] = 8'ha3; SBOX_ROM[114] = 8'h40; SBOX_ROM[115] = 8'h8f;
        SBOX_ROM[116] = 8'h92; SBOX_ROM[117] = 8'h9d; SBOX_ROM[118] = 8'h38; SBOX_ROM[119] = 8'hf5;
        SBOX_ROM[120] = 8'hbc; SBOX_ROM[121] = 8'hb6; SBOX_ROM[122] = 8'hda; SBOX_ROM[123] = 8'h21;
        SBOX_ROM[124] = 8'h10; SBOX_ROM[125] = 8'hff; SBOX_ROM[126] = 8'hf3; SBOX_ROM[127] = 8'hd2;
        SBOX_ROM[128] = 8'hcd; SBOX_ROM[129] = 8'h0c; SBOX_ROM[130] = 8'h13; SBOX_ROM[131] = 8'hec;
        SBOX_ROM[132] = 8'h5f; SBOX_ROM[133] = 8'h97; SBOX_ROM[134] = 8'h44; SBOX_ROM[135] = 8'h17;
        SBOX_ROM[136] = 8'hc4; SBOX_ROM[137] = 8'ha7; SBOX_ROM[138] = 8'h7e; SBOX_ROM[139] = 8'h3d;
        SBOX_ROM[140] = 8'h64; SBOX_ROM[141] = 8'h5d; SBOX_ROM[142] = 8'h19; SBOX_ROM[143] = 8'h73;
        SBOX_ROM[144] = 8'h60; SBOX_ROM[145] = 8'h81; SBOX_ROM[146] = 8'h4f; SBOX_ROM[147] = 8'hdc;
        SBOX_ROM[148] = 8'h22; SBOX_ROM[149] = 8'h2a; SBOX_ROM[150] = 8'h90; SBOX_ROM[151] = 8'h88;
        SBOX_ROM[152] = 8'h46; SBOX_ROM[153] = 8'hee; SBOX_ROM[154] = 8'hb8; SBOX_ROM[155] = 8'h14;
        SBOX_ROM[156] = 8'hde; SBOX_ROM[157] = 8'h5e; SBOX_ROM[158] = 8'h0b; SBOX_ROM[159] = 8'hdb;
        SBOX_ROM[160] = 8'he0; SBOX_ROM[161] = 8'h32; SBOX_ROM[162] = 8'h3a; SBOX_ROM[163] = 8'h0a;
        SBOX_ROM[164] = 8'h49; SBOX_ROM[165] = 8'h06; SBOX_ROM[166] = 8'h24; SBOX_ROM[167] = 8'h5c;
        SBOX_ROM[168] = 8'hc2; SBOX_ROM[169] = 8'hd3; SBOX_ROM[170] = 8'hac; SBOX_ROM[171] = 8'h62;
        SBOX_ROM[172] = 8'h91; SBOX_ROM[173] = 8'h95; SBOX_ROM[174] = 8'he4; SBOX_ROM[175] = 8'h79;
        SBOX_ROM[176] = 8'he7; SBOX_ROM[177] = 8'hc8; SBOX_ROM[178] = 8'h37; SBOX_ROM[179] = 8'h6d;
        SBOX_ROM[180] = 8'h8d; SBOX_ROM[181] = 8'hd5; SBOX_ROM[182] = 8'h4e; SBOX_ROM[183] = 8'ha9;
        SBOX_ROM[184] = 8'h6c; SBOX_ROM[185] = 8'h56; SBOX_ROM[186] = 8'hf4; SBOX_ROM[187] = 8'hea;
        SBOX_ROM[188] = 8'h65; SBOX_ROM[189] = 8'h7a; SBOX_ROM[190] = 8'hae; SBOX_ROM[191] = 8'h08;
        SBOX_ROM[192] = 8'hba; SBOX_ROM[193] = 8'h78; SBOX_ROM[194] = 8'h25; SBOX_ROM[195] = 8'h2e;
        SBOX_ROM[196] = 8'h1c; SBOX_ROM[197] = 8'ha6; SBOX_ROM[198] = 8'hb4; SBOX_ROM[199] = 8'hc6;
        SBOX_ROM[200] = 8'he8; SBOX_ROM[201] = 8'hdd; SBOX_ROM[202] = 8'h74; SBOX_ROM[203] = 8'h1f;
        SBOX_ROM[204] = 8'h4b; SBOX_ROM[205] = 8'hbd; SBOX_ROM[206] = 8'h8b; SBOX_ROM[207] = 8'h8a;
        SBOX_ROM[208] = 8'h70; SBOX_ROM[209] = 8'h3e; SBOX_ROM[210] = 8'hb5; SBOX_ROM[211] = 8'h66;
        SBOX_ROM[212] = 8'h48; SBOX_ROM[213] = 8'h03; SBOX_ROM[214] = 8'hf6; SBOX_ROM[215] = 8'h0e;
        SBOX_ROM[216] = 8'h61; SBOX_ROM[217] = 8'h35; SBOX_ROM[218] = 8'h57; SBOX_ROM[219] = 8'hb9;
        SBOX_ROM[220] = 8'h86; SBOX_ROM[221] = 8'hc1; SBOX_ROM[222] = 8'h1d; SBOX_ROM[223] = 8'h9e;
        SBOX_ROM[224] = 8'he1; SBOX_ROM[225] = 8'hf8; SBOX_ROM[226] = 8'h98; SBOX_ROM[227] = 8'h11;
        SBOX_ROM[228] = 8'h69; SBOX_ROM[229] = 8'hd9; SBOX_ROM[230] = 8'h8e; SBOX_ROM[231] = 8'h94;
        SBOX_ROM[232] = 8'h9b; SBOX_ROM[233] = 8'h1e; SBOX_ROM[234] = 8'h87; SBOX_ROM[235] = 8'he9;
        SBOX_ROM[236] = 8'hce; SBOX_ROM[237] = 8'h55; SBOX_ROM[238] = 8'h28; SBOX_ROM[239] = 8'hdf;
        SBOX_ROM[240] = 8'h8c; SBOX_ROM[241] = 8'ha1; SBOX_ROM[242] = 8'h89; SBOX_ROM[243] = 8'h0d;
        SBOX_ROM[244] = 8'hbf; SBOX_ROM[245] = 8'he6; SBOX_ROM[246] = 8'h42; SBOX_ROM[247] = 8'h68;
        SBOX_ROM[248] = 8'h41; SBOX_ROM[249] = 8'h99; SBOX_ROM[250] = 8'h2d; SBOX_ROM[251] = 8'h0f;
        SBOX_ROM[252] = 8'hb0; SBOX_ROM[253] = 8'h54; SBOX_ROM[254] = 8'hbb; SBOX_ROM[255] = 8'h16;
    end

    // Combinational logic for the lookup
    always @(*) begin
        s_out = SBOX_ROM[x_in];
    end

endmodule
// --- End of Reference Model ---


`include "uvm_macros.svh"
`include "sbox_pkg.sv" // This file includes all UVM classes

import uvm_pkg::*;
import sbox_pkg::*;

// --- 1. The Interface ---
interface sbox_if (input bit clk);
    logic        rst;
    logic        start;
    logic [7:0]  x_m_in;
    logic [7:0]  m_in;
    logic [7:0]  y_m_out;
    logic        done;
    logic        busy; // <<< ADDED 'busy' signal from DUT

    // Clocking block for the Driver
    clocking driver_cb @(posedge clk);
        default input #1 output #1;
        output start, x_m_in, m_in;
        input  done, busy; // <<< ADDED 'busy' HERE
    endclocking
    
    // Clocking block for the Monitor
    clocking monitor_cb @(posedge clk);
        default input #1 output #1;
        input start, x_m_in, m_in;
        input y_m_out, done, busy; // <<< ADDED 'busy' HERE
    endclocking

    // Modports for clean connections
    modport DRIVER (clocking driver_cb, output rst);
    modport MONITOR (clocking monitor_cb, input rst);
endinterface : sbox_if


// --- 2. The Top-Level Module ---
module top;
    bit clk;
    // bit rst; // <<< REMOVED local wire

    initial clk = 0;
    always #5 clk = ~clk;

    // Instantiate the interface
    sbox_if sbox_if_inst (.clk(clk)); // <<< rst connection REMOVED

    // Instantiate the DUT (Masked S-Box)
    // Definition is in design.sv
    masked_sbox dut (
        .clk(clk), .rst(sbox_if_inst.rst), // <<< CORRECTED: Connect DUT rst directly to interface rst
        .start(sbox_if_inst.start),
        .x_m_in(sbox_if_inst.x_m_in),
        .m_in(sbox_if_inst.m_in),
        .y_m_out(sbox_if_inst.y_m_out),
        .done(sbox_if_inst.done),
        .busy(sbox_if_inst.busy)
    );
    
    // Instantiate the Reference Model (Unmasked S-Box)
    // Definition is in sbox_pkg.sv
    reference_sbox ref_model (
        .x_in(1'b0), 
        .s_out()     
    );

    initial begin
        uvm_config_db#(virtual sbox_if)::set(null, "*", "vif", sbox_if_inst);
        uvm_config_db#(string)::set(null, "*", "ref_model_path", "top.ref_model");

        // Run the UVM test at time 0
        run_test("sbox_base_test");
    end

endmodule : top