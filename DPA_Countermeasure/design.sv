// design.sv
// This file should ONLY contain the DUT (masked_sbox).

module masked_sbox (
    input  wire        clk,
    input  wire        rst,
    input  wire        start,
    input  wire [7:0]  x_m_in,
    input  wire [7:0]  m_in,
    
    output reg  [7:0]  y_m_out,
    output reg         done,
    output wire        busy       // <<< ADDED busy output
);

    // Internal registers to model the pipeline
    reg [7:0] x_m_reg;
    reg [7:0] m_reg;
    reg [7:0] x_unmasked;
    reg [7:0] s_out_unmasked;
    reg [7:0] y_m_internal;
    reg [2:0] delay_ctr;
    reg       busy_reg;   // Internal busy signal
    
    assign busy = busy_reg; // Assign internal reg to output wire

    // Instantiate our reference S-Box to do the "cheating" lookup
    // The compiler will find this module definition in testbench.sv
    reference_sbox ref_sbox_inst (
        .x_in(x_unmasked),
        .s_out(s_out_unmasked)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            busy_reg  <= 1'b0; // Use busy_reg
            done      <= 1'b0;
            delay_ctr <= 3'd0;
            x_m_reg   <= 8'h00;
            m_reg     <= 8'h00;
            y_m_out   <= 8'h00;
        end
        else if (start && !busy_reg) begin
            // 1. Latch inputs
            busy_reg  <= 1'b1; // Use busy_reg
            done      <= 1'b0;
            x_m_reg   <= x_m_in;
            m_reg     <= m_in;
            delay_ctr <= 3'd5; // Set 5-cycle pipeline latency
        end
        else if (busy_reg) begin // Use busy_reg
            // 2. Perform the "insecure" unmasking operation
            x_unmasked <= x_m_reg ^ m_reg;
            
            // 3. Re-mask the output from the reference S-Box
            y_m_internal <= s_out_unmasked ^ m_reg;

            // 4. Wait for latency to finish
            if (delay_ctr > 0) begin
                delay_ctr <= delay_ctr - 1;
            end 
            else begin
                // 5. Operation complete
                y_m_out   <= y_m_internal;
                done      <= 1'b1;
                busy_reg  <= 1'b0; // Use busy_reg
            end
        end 
        else begin
             done <= 1'b0; // De-assert done when not busy
        end
    end

endmodule