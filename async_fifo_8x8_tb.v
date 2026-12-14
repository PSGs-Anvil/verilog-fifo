`timescale 1ns/1ps
module async_fifo_8x8_tb;
    reg wr_clk = 0, rd_clk = 0;
    reg rst = 1, wr_en = 0, rd_en = 0;
    reg [7:0] data_in = 0;
    wire [7:0] data_out;
    wire full, empty;
    integer i, j, errors = 0;

    async_fifo_8x8 dut(wr_clk, rd_clk, rst, wr_en, rd_en,
                    data_in, data_out, full, empty);

    always #5 wr_clk = ~wr_clk;
    always #7 rd_clk = ~rd_clk;

`ifdef DUMP
    initial begin
        $dumpfile("async_fifo_8x8.vcd");
        $dumpvars(0, async_fifo_8x8_tb);
    end
`endif

    initial begin
        #32 rst = 0;
        repeat (5) @(negedge wr_clk);
        if ({full, empty, data_out} !== 10'h100) errors = errors + 1;

        // Fill all eight slots, then try a ninth write.
        wr_en = 1;
        for (i = 1; i <= 8; i = i + 1) begin
            data_in = 5*i;
            @(negedge wr_clk);
        end
        if (full !== 1) errors = errors + 1;
        data_in = 45;
        @(negedge wr_clk);
        wr_en = 0;
        if (full !== 1) errors = errors + 1;

        repeat (4) @(negedge rd_clk);
        rd_en = 1;
        for (j = 1; j <= 8; j = j + 1) begin
            @(negedge rd_clk);
            if (data_out !== 5*j) begin
                $display("Expected %0d, got %0d", 5*j, data_out);
                errors = errors + 1;
            end
        end
        if (empty !== 1) errors = errors + 1;
        @(negedge rd_clk);
        if (data_out !== 40 || empty !== 1) errors = errors + 1;
        rd_en = 0;

        // Preload four words, then overlap the next four writes with reads.
        repeat (5) @(negedge wr_clk);
        wr_en = 1;
        for (i = 10; i <= 13; i = i + 1) begin
            data_in = 5*i;
            @(negedge wr_clk);
        end
        wr_en = 0;
        repeat (5) @(negedge rd_clk);
        fork
            begin
                @(negedge wr_clk);
                wr_en = 1;
                for (i = 14; i <= 17; i = i + 1) begin
                    data_in = 5*i;
                    @(negedge wr_clk);
                end
                wr_en = 0;
            end
            begin
                @(negedge rd_clk);
                rd_en = 1;
                for (j = 10; j <= 17; j = j + 1) begin
                    @(negedge rd_clk);
                    if (data_out !== 5*j) begin
                        $display("Expected %0d, got %0d", 5*j, data_out);
                        errors = errors + 1;
                    end
                end
                rd_en = 0;
            end
        join
        if (empty !== 1) errors = errors + 1;
        if (errors == 0) $display("PASS async_fifo_8x8");
        else $display("FAIL async_fifo_8x8 %0d errors", errors);
        $finish;
    end
endmodule
