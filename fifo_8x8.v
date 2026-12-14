`timescale 1ns/1ps
module fifo_8x8(
    input clk, rst, wr_en, rd_en,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output full, empty
);
    reg [7:0] mem [0:7];
    reg [3:0] wr_ptr, rd_ptr;

    // Bit 3 tracks wraparound. Only bits 2:0 address memory.
    assign full = (wr_ptr == {~rd_ptr[3], rd_ptr[2:0]});
    assign empty = (wr_ptr == rd_ptr);

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            data_out <= 0;
        end else begin
            if (wr_en && !full) begin
                mem[wr_ptr[2:0]] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;
            end
            if (rd_en && !empty) begin
                data_out <= mem[rd_ptr[2:0]];
                rd_ptr <= rd_ptr + 1'b1;
            end
        end
    end
endmodule
