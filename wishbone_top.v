//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2025 08:23:18 PM
// Design Name: 
// Module Name: wishbone_top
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



module wishbone_top(

    // -----------------------------
    // ARM INTERFACE (to master)
    // -----------------------------
    input  wire        clk_i,
    input  wire        rst_i,
    input  wire        mem_req,
    input  wire        mwr_arm,
    input  wire        memoryRead,
    input  wire        memoryWrite,
    input  wire [25:0] addressBus,
    inout  wire [31:0] arm_dataBus,   // ARM external data bus

    // -----------------------------
    // MEMORY INTERFACE (from slave)
    // -----------------------------
    output wire [25:0] mem_adr_o,
    output wire        mem_r_o,
    output wire        mem_w_o,
    input  wire [31:0] mem_data_i,    // Data returned FROM memory
    inout  wire [31:0] mem_dataBus,

    // -----------------------------
    // SSP INTERFACE (from slave)
    // -----------------------------
    output wire        ssp_sel_o,
    output wire        ssp_w_o,
    input  wire [7:0]  ssp_rdata,     // Data read from SSP RX FIFO
    output wire [7:0]  ssp_wdata      // Data to write to SSP TX FIFO
);

    // -----------------------------------------------
    // SHARED WISHBONE INTERNAL SIGNALS
    // -----------------------------------------------
    wire [25:0] wb_adr_o;
    wire [31:0] wb_dat_o;
    wire [31:0] wb_dat_i;
    wire        wb_we_o;
    wire        wb_stb_o;
    wire        wb_cyc_o;
    wire        wb_ack_i;
    wire        wb_tagn_i;
    wire        wb_tagn_o;

    // Shared tri-state bus (master, slave, memory, ARM)
    wire [31:0] dataBus;

    assign arm_dataBus = dataBus;       // ARM sees the shared bus
    assign mem_dataBus = dataBus;       // Memory sees the same bus

    // --------------------------------------------------------
    // CONNECT MEMORY INTO THE TRISTATE BUS (READ-ONLY ROM)
    // --------------------------------------------------------
    assign wb_dat_i = mem_data_i;   // Memory feeds into slave for reads
    wire [31:0] datBus_from_slave;
    // --------------------------------------------------------
    // SSP DATA HANDLING
    // Slave outputs 32-bit padded RX data; SSP outputs only 8 bits
    // --------------------------------------------------------
    // The slave will zero-extend ssp_rdata internally
    // For TX writes:
    assign ssp_wdata = dataBus[7:0];

    // -------------------------------------------------------------
    // Instantiate Wishbone Master
    // -------------------------------------------------------------
    wishbone_master WB_MASTER (
        .rst_i       (rst_i),
        .clk_i       (clk_i),
        .mem_req     (mem_req),
        .mwr_arm     (mwr_arm),
        .memoryRead  (memoryRead),
        .memoryWrite (memoryWrite),
        .addressBus  (addressBus),

        .dat_i       (datBus_from_slave),    // Slave → Master
        .ack_i       (wb_ack_i),
        .tagn_i      (wb_tagn_i),

        .adr_o       (wb_adr_o),
        .dat_o       (wb_dat_o),
        .we_o        (wb_we_o),
        .stb_o       (wb_stb_o),
        .cyc_o       (wb_cyc_o),
        .tagn_o      (wb_tagn_o),

        .dataBus     (dataBus)
    );

    // -------------------------------------------------------------
    // Instantiate Wishbone Slave
    // -------------------------------------------------------------
    wishbone_slave WB_SLAVE (
        .rst_i      (rst_i),
        .clk_i      (clk_i),
        .dat_i      (wb_dat_o),      // Master → Slave
        .adr_i      (wb_adr_o),
        .tagn_i     (wb_tagn_o),
        .we_i       (wb_we_o),
        .stb_i      (wb_stb_o),
        .cyc_i      (wb_cyc_o),

        .mem_adr_o  (mem_adr_o),
        .mem_r_o    (mem_r_o),
        .mem_w_o    (mem_w_o),

        .ssp_sel_o  (ssp_sel_o),
        .ssp_w_o    (ssp_w_o),

        .dat_o      (datBus_from_slave),  // Slave → Master
        .tagn_o     (wb_tagn_i),
        .ack_o      (wb_ack_i),

        .dataBus    (dataBus)
    );

endmodule
