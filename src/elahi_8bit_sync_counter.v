// Project: elahi_8bit_sync_counter
// PDK    : IHP SG13G2 (130 nm Open Foundry CMOS)
`ifdef __ICARUS__
`timescale 1ns/1ps
`endif
module elahi_8bit_sync_counter (
    input  wire       clk,
    input  wire       rst,
    output reg  [7:0] count
);
    always @(posedge clk) begin
        if (rst) count <= 8'd0;
        else     count <= count + 8'd1;
    end
endmodule
