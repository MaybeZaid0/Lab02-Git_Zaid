`timescale 1ns / 1ps

module clock_divider #(
    parameter MAX_COUNT = 50 - 1
)(
    input  wire clk_in,
    input  wire rst,     
    output reg  clk_out = 1'b0
);

    reg [25:0] count = 26'd0;
    always @(posedge clk_in) begin
        if (count == MAX_COUNT) begin
            count   <= 26'd0;
            clk_out <= ~clk_out;
        end else begin
            count   <= count + 1'b1;
        end
    end

endmodule