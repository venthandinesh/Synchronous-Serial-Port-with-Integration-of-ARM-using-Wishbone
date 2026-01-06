`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2025 11:56:20 AM
// Design Name: 
// Module Name: TxFIFO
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


module TxFIFO(
    input  wire        PCLK,
    input  wire        CLEAR_B,
    input  wire        PSEL,
    input  wire        PWRITE,
    input  wire [7:0]  PWDATA,
    input wire          transmit_in_progress,      
    output wire         SSPTXINTR,    // FIFO full interrupt
    output reg [7:0]   TxData,        // bottom entry (TX0)
    output wire        tx_check_empty,
    input wire rx_full
);

    reg [7:0] TX0, TX1, TX2, TX3;    // TX3 = newest, TX0 = oldest
    reg [2:0] fill_count;

    wire full  = (fill_count == 4);
    wire empty = (fill_count == 0);


    reg [1:0] reg_tx_check_empty;
    //assign tx_check_empty = (empty) ? 1'b1 : 1'b0;
    assign tx_check_empty = (reg_tx_check_empty[0] == 1'b1) && (reg_tx_check_empty[1] == 1'b1);
    
    
    
    assign SSPTXINTR = (CLEAR_B) ? (full) : 1'b0;
    reg [1:0] TxRdEn_val;


    wire slow_sspclk;

    clk_divider #(
        .factor(1)  // divide PCLK by 2
    ) clk_div_inst (
        .fast_clk (PCLK),
        .slow_clk (slow_sspclk)
    );

    reg [1:0] posedge_slow_sspclk;
   
    reg tx_to_transmit;

/*      
    always @(posedge slow_sspclk) begin
        if (empty) begin
            reg_tx_check_empty <= 1'b1;
        end else begin
            reg_tx_check_empty <= 1'b0;
        end
    end
*/    
    reg rx_full2;
    reg just_popped;
    wire push;
    wire pop;
    assign push = PSEL && PWRITE && (!full);
    assign pop = (!transmit_in_progress) && (just_popped == 1'b0) && (fill_count != 1'b0) && (!rx_full2);
    
    always @(posedge PCLK or negedge CLEAR_B) begin
        if (!CLEAR_B) begin
            TX0 <= 0; TX1 <= 0; TX2 <= 0; TX3 <= 0;
            fill_count <= 0;
            posedge_slow_sspclk <= 1'b0;
            just_popped <= 1'b0;
        end
        else begin
            
           rx_full2 <= rx_full;
           just_popped <= 1'b0;
           reg_tx_check_empty[0] <= (empty);
           reg_tx_check_empty[1] <= reg_tx_check_empty[0];
           if (push && !pop) begin
                just_popped <= 1'b0;
                if (!full) begin
                    if (fill_count == 0)       TX3 <= PWDATA;
                    else if (fill_count == 1)  TX2 <= PWDATA;
                    else if (fill_count == 2)  TX1 <= PWDATA;
                    else if (fill_count == 3)  TX0 <= PWDATA;
                    fill_count <= fill_count + 1;
                end
            end

            if (pop && !push) begin
                    TxData <= TX3;
                    just_popped <= 1'b1;
                    fill_count <= fill_count - 1;                    
                    
                    if (fill_count == 2) begin
                        TX3 <= TX2;
                    end
                    
                    if (fill_count == 3) begin
                        TX3 <= TX2;
                        TX2 <= TX1;
                    end
                    
                    if (fill_count == 4) begin
                        TX3 <= TX2;
                        TX2 <= TX1;
                        TX1 <= TX0;
                    end
            end
            
            if (pop && push) begin
                just_popped <= 1'b1;
                TxData <= TX3;
                if (fill_count == 1) begin
                    TX3 <= PWDATA;
                end
                
                if (fill_count == 2) begin
                    TX3 <= TX2;
                    TX2 <= PWDATA;
                end
                
                if (fill_count == 3) begin
                    TX3 <= TX2;
                    TX2 <= TX1;
                    TX1 <= PWDATA;
                end                 
            end

        end
    end
      
endmodule
