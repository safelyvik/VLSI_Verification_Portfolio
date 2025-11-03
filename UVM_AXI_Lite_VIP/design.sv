// design.sv
// Contains the DUT: an AXI4-Lite slave wrapper around an AES core.

// --- 1. The "Custom IP" (Our AES Core Stub) ---
module aes_stub (
    input wire        clk,
    input wire        rst,
    input wire        start,      // Start signal from AXI register
    output reg        done,       // Done signal to AXI register
    input wire [31:0] key_in,
    input wire [31:0] data_in,
    output reg [31:0] data_out
);
    reg busy;
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            busy     <= 1'b0;
            done     <= 1'b0; // Cleared only on reset
            data_out <= 32'b0;
        end
        else if (start && !busy) begin
            busy     <= 1'b1;
            done     <= 1'b0; // Clear done when starting
            data_out <= data_in ^ key_in; // The "encryption"
        end
        else if (busy) begin
            // Simple 1-cycle latency
            busy <= 1'b0;
            done <= 1'b1; // Set done and it will STAY high
        end
        // --- BUG FIX ---
        // The final 'else { done <= 1'b0; }' block is REMOVED.
        // This latches the 'done' signal high until the next start/reset.
        // --- END BUG FIX ---
    end
endmodule


// --- 2. The AXI4-Lite Slave (The DUT) ---
module aes_axi_slave (
    // Global Signals
    input  wire        S_AXI_ACLK,
    input  wire        S_AXI_ARESETn,

    // Write Address Channel
    input  wire [31:0] S_AXI_AWADDR,
    input  wire [2:0]  S_AXI_AWPROT,
    input  wire        S_AXI_AWVALID,
    output reg         S_AXI_AWREADY,

    // Write Data Channel
    input  wire [31:0] S_AXI_WDATA,
    input  wire [3:0]  S_AXI_WSTRB,
    input  wire        S_AXI_WVALID,
    output reg         S_AXI_WREADY,

    // Write Response Channel
    output reg  [1:0]  S_AXI_BRESP,
    output reg         S_AXI_BVALID,
    input  wire        S_AXI_BREADY,

    // Read Address Channel
    input  wire [31:0] S_AXI_ARADDR,
    input  wire [2:0]  S_AXI_ARPROT,
    input  wire        S_AXI_ARVALID,
    output reg         S_AXI_ARREADY,

    // Read Data Channel
    output reg  [31:0] S_AXI_RDATA,
    output reg  [1:0]  S_AXI_RRESP,
    output reg         S_AXI_RVALID,
    input  wire        S_AXI_RREADY
);

    // --- Register Map Definition ---
    localparam ADDR_CONTROL   = 32'h00; // 0x00: [0] = start (W), [1] = done (R)
    localparam ADDR_KEY       = 32'h04; // 0x04: Key Register (R/W)
    localparam ADDR_DATA_IN   = 32'h08; // 0x08: Data In Register (R/W)
    localparam ADDR_DATA_OUT  = 32'h0C; // 0x0C: Data Out Register (R)

    // --- Internal Registers ---
    reg [31:0] slv_reg_control;
    reg [31:0] slv_reg_key;
    reg [31:0] slv_reg_data_in;
    reg [31:0] slv_reg_data_out;

    // Internal signals for AXI logic
    reg [31:0] aw_addr_reg;
    reg [31:0] ar_addr_reg;
    
    // --- Instantiate the "IP Core" (AES Stub) ---
    wire        core_start = slv_reg_control[0]; // Start bit
    wire        core_done;
    
    aes_stub core_inst (
        .clk(S_AXI_ACLK),
        .rst(~S_AXI_ARESETn), // Core uses active-high reset
        .start(core_start),
        .done(core_done),
        .key_in(slv_reg_key),
        .data_in(slv_reg_data_in),
        .data_out(slv_reg_data_out)
    );

    // --- AXI Write Logic ---
    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETn == 1'b0) begin
            S_AXI_AWREADY <= 1'b0;
            aw_addr_reg   <= 32'b0;
        end
        else begin
            if (!S_AXI_AWREADY && S_AXI_AWVALID && S_AXI_WVALID) begin
                S_AXI_AWREADY <= 1'b1;
                aw_addr_reg   <= S_AXI_AWADDR;
            end
            else begin
                S_AXI_AWREADY <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETn == 1'b0) begin
            S_AXI_WREADY <= 1'b0;
        end
        else begin
            if (!S_AXI_WREADY && S_AXI_WVALID && S_AXI_AWVALID) begin
                S_AXI_WREADY <= 1'b1;
            end
            else begin
                S_AXI_WREADY <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETn == 1'b0) begin
            slv_reg_control <= 32'b0;
            slv_reg_key     <= 32'b0;
            slv_reg_data_in <= 32'b0;
        end
        else begin
            if (S_AXI_AWREADY && S_AXI_WREADY) begin
                case (aw_addr_reg)
                    ADDR_CONTROL:  slv_reg_control <= S_AXI_WDATA;
                    ADDR_KEY:      slv_reg_key     <= S_AXI_WDATA;
                    ADDR_DATA_IN:  slv_reg_data_in <= S_AXI_WDATA;
                    default:       ;
                endcase
            end
            // Clear start bit after one cycle (Write-1-to-Clear)
            if (slv_reg_control[0]) begin
                slv_reg_control[0] <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETn == 1'b0) begin
            S_AXI_BVALID <= 1'b0;
            S_AXI_BRESP  <= 2'b0;
        end
        else begin
            if (S_AXI_AWREADY && S_AXI_WREADY && !S_AXI_BVALID) begin
                S_AXI_BVALID <= 1'b1;
                S_AXI_BRESP  <= 2'b0;
            end
            else if (S_AXI_BREADY && S_AXI_BVALID) begin
                S_AXI_BVALID <= 1'b0;
            end
        end
    end

    // --- AXI Read Logic ---
    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETn == 1'b0) begin
            S_AXI_ARREADY <= 1'b0;
            ar_addr_reg   <= 32'b0;
        end
        else begin
            if (!S_AXI_ARREADY && S_AXI_ARVALID) begin
                S_AXI_ARREADY <= 1'b1;
                ar_addr_reg   <= S_AXI_ARADDR;
            end
            else begin
                S_AXI_ARREADY <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (S_AXI_ARESETn == 1'b0) begin
            S_AXI_RVALID <= 1'b0;
            S_AXI_RRESP  <= 2'b0;
        end
        else begin
            if (S_AXI_ARREADY && !S_AXI_RVALID) begin
                S_AXI_RVALID <= 1'b1;
                S_AXI_RRESP  <= 2'b0;
                case (ar_addr_reg)
                    ADDR_CONTROL:  S_AXI_RDATA <= {30'b0, core_done, 1'b0}; // Connect core_done to bit 1
                    ADDR_KEY:      S_AXI_RDATA <= slv_reg_key;
                    ADDR_DATA_IN:  S_AXI_RDATA <= slv_reg_data_in;
                    ADDR_DATA_OUT: S_AXI_RDATA <= slv_reg_data_out;
                    default:       S_AXI_RDATA <= 32'b0;
                endcase
            end
            else if (S_AXI_RVALID && S_AXI_RREADY) begin
                S_AXI_RVALID <= 1'b0;
            end
        end
    end

endmodule