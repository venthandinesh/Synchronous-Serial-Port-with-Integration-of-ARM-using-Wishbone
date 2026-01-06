//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2025 01:47:49 PM
// Design Name: 
// Module Name: cmu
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


module cmu (
	input wire clear_i,
	input wire clk_i,
	input wire [1:0] ssp_intr_i,
	
	output reg phi1,
	output reg phi2,
	output wire clk_o,
	output wire clear_o
);


    assign clk_o = clk_i;
	assign clear_o = clear_i;
	

	reg [1:0] cycle_counter1; 
	reg [1:0] cycle_counter2; 

	always @(posedge clk_i) begin
		if (~clear_i) begin //must be negative edge
			cycle_counter1 <= 2'b00;
			cycle_counter2 <= 2'b10;
			phi1 <= 1'b0;
			phi2 <= 1'b0;
		end
		
		else begin
            cycle_counter1 <= cycle_counter1 + 2'b01;
			cycle_counter2 <= cycle_counter2 + 2'b01;
			phi1 <= 1'b0;
			phi2 <= 1'b0;
			
			if (cycle_counter1 == 2'b00) begin
			     phi1 <= 1'b1;
			end
            if (cycle_counter2 == 2'b00) begin
			     phi2 <= 1'b1;
			end
		
		    if (ssp_intr_i[1] == 1'b1) begin //freeze arm
		      phi1 <= 1'b0;
			  phi2 <= 1'b0;
		    end
    
        end
    end
endmodule
