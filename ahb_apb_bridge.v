`timescale 1ns/1ps
// Educational AHB-Lite to APB bridge.
// Supports one outstanding, NONSEQ, single-beat transfer at a time.
module ahb_apb_bridge (
    input  wire        HCLK,
    input  wire        HRESETn,

    input  wire [31:0] HADDR,
    input  wire [1:0]  HTRANS,
    input  wire        HWRITE,
    input  wire [2:0]  HSIZE,
    input  wire [31:0] HWDATA,
    input  wire        HSEL,
    input  wire        HREADY,

    output reg  [31:0] HRDATA,
    output reg         HREADYOUT,
    output reg         HRESP,

    output reg  [31:0] PADDR,
    output reg         PWRITE,
    output reg         PSEL,
    output reg         PENABLE,
    output reg  [31:0] PWDATA,
    input  wire [31:0] PRDATA,
    input  wire        PREADY,
    input  wire        PSLVERR
);

    localparam IDLE   = 2'b00;
    localparam SETUP  = 2'b01;
    localparam ACCESS = 2'b10;

    reg [1:0] state;
    reg [31:0] addr_reg;
    reg [31:0] wdata_reg;
    reg write_reg;

    wire ahb_transfer = HSEL && HREADY && HTRANS[1];

    always @(posedge HCLK or negedge HRESETn) begin
        if (!HRESETn) begin
            state     <= IDLE;
            addr_reg  <= 32'b0;
            wdata_reg <= 32'b0;
            write_reg <= 1'b0;
            PADDR     <= 32'b0;
            PWRITE    <= 1'b0;
            PWDATA    <= 32'b0;
            PSEL      <= 1'b0;
            PENABLE   <= 1'b0;
            HRDATA    <= 32'b0;
            HREADYOUT <= 1'b1;
            HRESP     <= 1'b0;
        end else begin
            HRESP <= 1'b0;
            case (state)
                IDLE: begin
                    PSEL      <= 1'b0;
                    PENABLE   <= 1'b0;
                    HREADYOUT <= 1'b1;
                    if (ahb_transfer) begin
                        addr_reg  <= HADDR;
                        write_reg <= HWRITE;
                        PADDR     <= HADDR;
                        PWRITE    <= HWRITE;
                        state     <= SETUP;
                        HREADYOUT <= 1'b0;
                    end
                end

                SETUP: begin
                    // Capture write data in the setup phase.
                    if (write_reg)
                        wdata_reg <= HWDATA;
                    PWDATA    <= write_reg ? HWDATA : 32'b0;
                    PSEL      <= 1'b1;
                    PENABLE   <= 1'b0;
                    HREADYOUT <= 1'b0;
                    state     <= ACCESS;
                end

                ACCESS: begin
                    PSEL      <= 1'b1;
                    PENABLE   <= 1'b1;
                    HREADYOUT <= 1'b0;
                    if (PREADY) begin
                        if (!write_reg)
                            HRDATA <= PRDATA;
                        HRESP     <= PSLVERR;
                        PSEL      <= 1'b0;
                        PENABLE   <= 1'b0;
                        HREADYOUT <= 1'b1;
                        state     <= IDLE;
                    end
                end

                default: begin
                    state     <= IDLE;
                    PSEL      <= 1'b0;
                    PENABLE   <= 1'b0;
                    HREADYOUT <= 1'b1;
                end
            endcase
        end
    end

endmodule
