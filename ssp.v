`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2025 10:14:24 PM
// Design Name: 
// Module Name: ssp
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


module ssp (
    input  wire        PCLK,
    input  wire        CLEAR_B,
    input  wire        PSEL,
    input  wire        PWRITE,
    input  wire [7:0]  PWDATA,

    input  wire        SSPCLKIN,
    input  wire        SSPFSSIN,    // external frame start
    input  wire        SSPRXD,      // external data input

    output wire [7:0]  PRDATA,
    output wire        SSPOE_B,
    output wire        SSPTXD,
    output wire        SSPCLKOUT,
    output wire        SSPFSSOUT,
    output wire        SSPTXINTR,
    output wire        SSPRXINTR
);

    // -----------------------------------------
    // Clock Divider for SSPCLKIN generation
    // -----------------------------------------
    wire slow_sspclk;

    clk_divider #(
        .factor(1)  // divide PCLK by 2
    ) clk_div_inst (
        .fast_clk (PCLK),
        .slow_clk (slow_sspclk)
    );

/*    reg out_skewed = 0;
    always @(posedge PCLK) begin
        out_skewed <= slow_sspclk;
    end
*/
    // Use divided clock as SSPCLKIN
    wire SSPCLKIN1 = slow_sspclk;

    // -----------------------------------------
    // Internal Signals
    // -----------------------------------------
    wire [7:0] TxData;
    wire       txValid;
    wire       txRdEn;

    wire [7:0] rxData;
    wire       rxPush;
    wire       rxFull;
    wire       RxWrEn;
    
    wire tx_check_empty;

    assign rxFull = SSPRXINTR;


    wire transmit_in_progress;

    wire serial_data = SSPRXD;
    
    wire begun_receive;
    assign SSPFSSOUT = begun_receive;
    wire rx_full;

    // -----------------------------------------
    // Instantiate TxFIFO
    // -----------------------------------------
    TxFIFO txfifo (
        .PCLK       (PCLK),
        .CLEAR_B    (CLEAR_B),
        .PSEL       (PSEL),
        .PWRITE     (PWRITE),
        .PWDATA     (PWDATA),
        .transmit_in_progress  (transmit_in_progress),
        .SSPTXINTR  (SSPTXINTR),
        .TxData     (TxData),
        .tx_check_empty (tx_check_empty),
        .rx_full (rx_full)


    );

    //assign txValid = hasData_top; // valid when FIFO is not empty
    wire rxData_top;
    
    
    wire recieve_finish;
    //assign rxData = rxData_top;
    wire SSPFSSIN_top;
    
    // -----------------------------------------
    // Instantiate RxFIFO
    // -----------------------------------------
    RxFIFO rxfifo (
        .PCLK       (PCLK),
        .CLEAR_B    (CLEAR_B),
        .PSEL       (PSEL),
        .PWRITE     (PWRITE),
        .RxData     (rxData),
        .RxWrEn     (SSPFSSIN_top),
        .PRDATA     (PRDATA),
        .SSPRXINTR  (SSPRXINTR),
        .hasData    (hasData),
        .recieve_finish (recieve_finish),
        .rx_full (rx_full)
    );


     
    // -----------------------------------------
    // Instantiate transmit_receive_logic
    // -----------------------------------------
    
    
    transmit_receive_logic tr_logic (
        .PCLK        (PCLK),
        .CLEAR_B     (CLEAR_B),
        .TxData      (TxData),
        .tx_check_empty     (tx_check_empty),
        .txRdEn      (txRdEn),
        .RxData      (rxData),
        .rxPush      (rxPush),
        .rxFull      (rxFull),
        .SSPCLKIN    (SSPCLKIN1),
        .SSPFSSIN    (SSPFSSIN),
        .SSPRXD      (serial_data),
        .SSPCLKOUT   (SSPCLKOUT),
        .SSPFSSOUT   (begun_receive),
        .SSPOE_B     (SSPOE_B),
        .SSPTXD      (SSPTXD),
        .transmit_in_progress (transmit_in_progress),
        .recieve_finish (recieve_finish),
        .rx_full (rx_full)
    );

endmodule
