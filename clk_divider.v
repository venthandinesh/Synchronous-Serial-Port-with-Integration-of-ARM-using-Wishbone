`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2025 10:04:40 PM
// Design Name: 
// Module Name: clk_divider
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////




module clk_divider #(
    parameter factor = 10
)(
    input fast_clk,
    output slow_clk
);
    
    reg [26:0] counter = 0;
    reg out = 0;
    
    always @ (posedge fast_clk) begin
        if (counter >= {1'b0, factor[26:1]}) begin
            counter <= 0;
            out <= ~out;
        end else begin
            counter <= counter + 1;
        end
    end
    
    assign slow_clk = out;
    
endmodule
