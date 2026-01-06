module wishbone_slave (
	input wire clk_i,
	input wire rst_i,
	
	// Inputs from master
	input wire [31:0] dat_i,
	input wire [25:0] adr_i,
	input wire tagn_i,
	input wire we_i,
	input wire stb_i,
	input wire cyc_i,
	
	// Outputs to master
	output wire [31:0] dat_o,
	output reg tagn_o,
	output wire ack_o,

	// Peripheral side interface
	output wire [25:0] mem_adr_o,
	output wire mem_r_o,
	output wire mem_w_o,
	output wire ssp_sel_o,
	output wire ssp_w_o,
	
	// ARM side interface
	inout wire [31:0] dataBus
);

	reg ready;

	assign mem_r_o = (~we_i) & (~adr_i[16]);
	assign mem_w_o = we_i;

	assign ssp_sel_o = stb_i & cyc_i & adr_i[16] & ~ready;
	assign ssp_w_o = we_i;

	assign dataBus = (we_i & stb_i & cyc_i) ? dat_i : 32'bz;
	assign dataBus[31:8] = (~we_i & adr_i[16] & stb_i & cyc_i) ? 24'd0 : 24'bz;

	assign ack_o = (ready & stb_i & cyc_i);
	assign dat_o = dataBus;

	assign mem_adr_o = adr_i;

	always @(posedge clk_i) begin
		if (~rst_i) begin
			ready <= 1'b0;
		end
		else begin
			if (~ready & cyc_i & stb_i)
				ready <= 1'b1;
			else if (ready)
				ready <= 1'b0;
		end
	end
endmodule
