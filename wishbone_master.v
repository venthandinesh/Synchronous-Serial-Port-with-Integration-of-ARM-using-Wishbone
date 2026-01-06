//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2025 03:13:40 PM
// Design Name: 
// Module Name: wishbone_master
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


module wishbone_master (
    // -------------------------------------------------
    // Inputs from ARM (except clk and clear)
    // -------------------------------------------------
    input  wire        rst_i,          // reset
    input  wire        clk_i,          // system clock
    input  wire        mem_req,        // ARM memory request
    input  wire        mwr_arm,        // ARM read/write signal (from nRW)
    input  wire        memoryRead,     // ARM read
    input  wire        memoryWrite,    // ARM write
    input  wire [25:0] addressBus,     // ARM address bus

    // -------------------------------------------------
    // Inputs from WISHBONE slave
    // -------------------------------------------------
    input  wire [31:0] dat_i,          // data returned from slave
    input  wire        ack_i,          // acknowledge from slave
    input  wire        tagn_i,         // tag from slave

    // -------------------------------------------------
    // Outputs TO WISHBONE slave
    // -------------------------------------------------
    output reg  [25:0] adr_o,          // address to slave
    output reg  [31:0] dat_o,          // data to slave (write cycles)
    output reg         we_o,           // write enable (1=write,0=read)
    output reg         stb_o,          // strobe (valid request)
    output reg         cyc_o,          // cycle (bus cycle active)
    output reg         tagn_o,         // tag to slave

    // -------------------------------------------------
    // Bidirectional bus shared with ARM/slave/memory
    // -------------------------------------------------
    inout  wire [31:0] dataBus         // tri-state data bus
);

	reg [1:0] counter;
	reg [31:0] save_data;


    assign dataBus = (memoryRead) ? save_data : 32'dz;
    
	always @(posedge clk_i) begin
		if (~rst_i) begin
			counter <= 2'd3;
			adr_o <= 26'd0;
			dat_o <= 32'd0;
			we_o <= 1'b0;
			
			cyc_o <= 1'b0;
			stb_o <= 1'b0;
		end
		
		else begin
			counter <= counter + 2'd1;
			
			if (counter == 2'd0) begin
				cyc_o <= 1'b1;
				stb_o <= 1'b1;
				adr_o <= addressBus;
				dat_o <= dataBus;
				we_o <= memoryWrite;
			end
			
			if (ack_i) begin
			    save_data <= dat_i;
				cyc_o <= 1'b0;
				stb_o <= 1'b0;
			end	
		end
	end

	

endmodule
