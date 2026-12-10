`timescale 1ns/1ps
module tb_ahb_apb_bridge;
    reg HCLK = 0;
    always #5 HCLK = ~HCLK;

    reg HRESETn = 0;
    reg [31:0] HADDR = 0;
    reg [1:0] HTRANS = 0;
    reg HWRITE = 0;
    reg [2:0] HSIZE = 3'b010;
    reg [31:0] HWDATA = 0;
    reg HSEL = 0;
    reg HREADY = 1;

    wire [31:0] HRDATA;
    wire HREADYOUT, HRESP;
    wire [31:0] PADDR, PWDATA;
    wire PWRITE, PSEL, PENABLE;
    reg [31:0] PRDATA = 32'hA5A5_1234;
    reg PREADY = 0;
    reg PSLVERR = 0;

    ahb_apb_bridge dut (
        .HCLK(HCLK), .HRESETn(HRESETn),
        .HADDR(HADDR), .HTRANS(HTRANS), .HWRITE(HWRITE),
        .HSIZE(HSIZE), .HWDATA(HWDATA), .HSEL(HSEL), .HREADY(HREADY),
        .HRDATA(HRDATA), .HREADYOUT(HREADYOUT), .HRESP(HRESP),
        .PADDR(PADDR), .PWRITE(PWRITE), .PSEL(PSEL),
        .PENABLE(PENABLE), .PWDATA(PWDATA),
        .PRDATA(PRDATA), .PREADY(PREADY), .PSLVERR(PSLVERR)
    );

    task start_transfer(input bit is_write, input [31:0] address, input [31:0] data);
        begin
            @(negedge HCLK);
            HSEL = 1; HTRANS = 2'b10; HWRITE = is_write;
            HADDR = address; HWDATA = data; HREADY = 1;
            @(negedge HCLK);
            HSEL = 0; HTRANS = 2'b00;
        end
    endtask

    initial begin
        $dumpfile("ahb_apb_bridge.vcd");
        $dumpvars(0, tb_ahb_apb_bridge);

        repeat (2) @(negedge HCLK);
        HRESETn = 1;

        // Write transfer with one APB wait cycle.
        start_transfer(1'b1, 32'h0000_0100, 32'hDEAD_BEEF);
        wait (PSEL && !PENABLE);
        @(negedge HCLK);
        if (PADDR !== 32'h0000_0100 || !PWRITE)
            $fatal(1, "Write setup address/control mismatch");
        if (PWDATA !== 32'hDEAD_BEEF)
            $fatal(1, "Write data mismatch");
        wait (PSEL && PENABLE);
        repeat (2) @(negedge HCLK);
        PREADY = 1;
        @(negedge HCLK);
        PREADY = 0;
        wait (HREADYOUT);

        // Read transfer.
        start_transfer(1'b0, 32'h0000_0200, 32'b0);
        wait (PSEL && PENABLE);
        PREADY = 1;
        @(negedge HCLK);
        PREADY = 0;
        wait (HREADYOUT);
        if (HRDATA !== 32'hA5A5_1234)
            $fatal(1, "Read data mismatch: %h", HRDATA);

        $display("PASS: basic AHB-to-APB write and read checks completed.");
        #20 $finish;
    end
endmodule
