//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2025 04:15:55 PM
// Design Name: 
// Module Name: wishbone_slave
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


module wishbone_slave(
        // -------------------------------------------------
    // Inputs FROM Wishbone Master
    // -------------------------------------------------
    input  wire        rst_i,        // reset
    input  wire        clk_i,        // system clock
    input  wire [31:0] dat_i,        // data from master (write operations)
    input  wire [25:0] adr_i,        // address from master
    input  wire        tagn_i,       // tag from master (unused)
    input  wire        we_i,         // write enable (1=write, 0=read)
    input  wire        stb_i,        // strobe: valid request
    input  wire        cyc_i,        // cycle: bus transaction active

    // -------------------------------------------------
    // Outputs TO MEMORY
    // -------------------------------------------------
    output wire  [25:0] mem_adr_o,    // address to instruction memory
    output wire         mem_r_o,      // memory read enable
    output wire         mem_w_o,      // memory write enable (always 0, ROM)

    // -------------------------------------------------
    // Outputs TO SSP Peripheral
    // -------------------------------------------------
    output wire         ssp_sel_o,    // select SSP
    output wire         ssp_w_o,      // SSP write enable

    // -------------------------------------------------
    // Outputs TO Wishbone Master
    // -------------------------------------------------
    output wire  [31:0] dat_o,        // data back to master (read operations)
    output reg         tagn_o,       // tag back to master (unused)
    output wire         ack_o,        // acknowledge to master

    // -------------------------------------------------
    // Bidirectional Shared Data Bus
    // -------------------------------------------------
    inout  wire [31:0] dataBus       // tri-state system-wide bus
    );
    
    
    reg slave_state;

	assign mem_r_o = ~we_i & ~adr_i[16];
	assign mem_w_o = we_i;

	assign ssp_sel_o = stb_i & cyc_i & adr_i[16] & (slave_state == 1'b0);
	assign ssp_w_o = we_i;

    //assign dataBus = (we_i & stb_i & cyc_i) ? adr_i[16] ? (dat_i : 32'bz;
	assign dataBus = (we_i & stb_i & cyc_i) ? dat_i : 32'bz;
	assign dataBus[31:8] = (~we_i & stb_i & cyc_i & adr_i[16]) ? 24'd0 : 24'bz;

	assign ack_o = stb_i & cyc_i & (slave_state == 1'b1);
	assign dat_o = dataBus;

	assign mem_adr_o = adr_i;

	always @(posedge clk_i) begin
		if (~rst_i) begin
			slave_state <= 1'b0;
		end
		else begin
            case (slave_state)
            
                2'b0: begin
                    if ((cyc_i == 1'b1) && (stb_i == 1'b1)) begin
                        slave_state <= 1'b1;
                    end
               end
               
               2'b1: begin  
                    slave_state <= 1'b0;
               end
		  
		  endcase
		
		end
	end
endmodule
