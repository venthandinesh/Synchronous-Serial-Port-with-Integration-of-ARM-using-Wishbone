`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2025 12:38:35 PM
// Design Name: 
// Module Name: RxFIFO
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


module RxFIFO(
    input  wire        PCLK,
    input  wire        CLEAR_B,
    input  wire        PSEL,
    input  wire        PWRITE,       // 0 = read from SSP into PRDATA
    input  wire [7:0]  RxData,       // incoming received byte (from serial receiver)
    input  wire        RxWrEn,       // push signal from serial receiver
    output wire  [7:0]  PRDATA,       // oldest entry
    output reg         SSPRXINTR,    // FIFO full interrupt
    output reg         hasData,       // indicates FIFO non-empty
    input wire recieve_finish,
    output wire rx_full
);

    reg [7:0] RX0, RX1, RX2, RX3;     // RX3 = newest, RX0 = oldest
    reg [2:0] fill_count;
    
    
    wire full  = (fill_count == 4);
    wire empty = (fill_count == 0);

    // Full interrupt logic
    always @(posedge PCLK or negedge CLEAR_B) begin
        if (!CLEAR_B)
            SSPRXINTR <= 1'b0;
        else
            SSPRXINTR <= full;
    end
    
    
    reg recieved_while_full;

    //remove to get back all but last 2 registers
    wire full_when_recieving;
    
    // Edge detection for RxWrEn
    reg [1:0] RxWrEn_val;
    reg just_pushed;
    reg just_popped;
    // FIFO logic
    wire push;
    wire pop;
    assign push = ( (recieve_finish == 1'b1) || (recieved_while_full && (!full)) ) && (just_pushed == 1'b0);
    assign pop = (PSEL == 1'b1) && (PWRITE == 1'b0) && (!empty);
    
    
    
    wire slow_sspclk;
    
    
    clk_divider #(
        .factor(1)  // divide PCLK by 2
    ) clk_div_inst (
        .fast_clk (PCLK),
        .slow_clk (slow_sspclk)
    );
       
    assign rx_full = full;

    reg [7:0] fake_RX3;
    reg [7:0] fake2_RX3;
    
    reg PSEL_2;
    always @(posedge slow_sspclk) begin
        fake_RX3 <= RX3;
        fake2_RX3 <= RX3;
    end
    
    
    reg rx3_d1;

    wire [7:0] quick_RX3;
    
    reg empty2;
    //assign quick_RX3 = ((PSEL == 1'b1) && (PWRITE == 1'b0)) ? ((empty) ? 8'bz : RX3) : 8'bz;
    // edit out PSEL_2 for it to work for part A
    assign quick_RX3 = ((PSEL == 1'b1 || PSEL_2 == 1'b1) && (PWRITE == 1'b0)) ? ((empty2) ? 8'bz : fake_RX3) : 8'bz;
    
    reg next_quick_RX3;
    
    reg [7:0] one_cycle_RX3;
    reg [1:0] PRDATA_cycle;
    
    wire rx3_2cycle = one_cycle_RX3 | rx3_d1;

    //assign PRDATA = ((PSEL == 1'b1) && (PWRITE == 1'b0)) ? one_cycle_RX3 : 8'bz;
    
    reg pulse_d1;
    wire pulse_in = (PSEL && !PWRITE && !empty);

    assign PRDATA = quick_RX3;
    wire pulse_2cycle = pulse_in | pulse_d1;
    //assign PRDATA = pulse_2cycle ? (quick_RX3 | next_quick_RX3) : 8'bz;
   
    assign full_when_recieving = recieve_finish && full;
    reg [1:0] long_enough_prdata;
    //assign PRDATA = pulse_2cycle ? (long_enough_prdata[0] | long_enough_prdata[1]) : 8'bz;
    always @(posedge PCLK or negedge CLEAR_B) begin
        if (!CLEAR_B) begin
            RX0 <= 0; RX1 <= 0; RX2 <= 0; RX3 <= 0;
            fill_count <= 0;
            hasData <= 0;
            RxWrEn_val <= 0;
            just_pushed <= 0;
            recieved_while_full <= 1'b0;
            long_enough_prdata[1:0] <= 2'b00;
        end
        else begin
            PSEL_2 <= PSEL;
            empty2 <= empty;
            if (quick_RX3) begin
                long_enough_prdata[0] <= 1'b1;
            end
            if (long_enough_prdata[0] == 1'b1) begin
                long_enough_prdata[1] <= 1'b1;
            end
            if (long_enough_prdata[1] == 1'b1) begin
                long_enough_prdata[1:0] <= 2'b00;
            end
            if (recieve_finish && full) begin
                recieved_while_full <= 1'b1;
            end
            
            one_cycle_RX3 <= RX3;
            rx3_d1 <= one_cycle_RX3;
            next_quick_RX3 <= quick_RX3;
            pulse_d1 <= pulse_in;
            just_pushed <= 1'b0;
            just_popped <= 1'b0;
            
            if (push && !pop && !full) begin
                just_pushed <= 1'b1;
                just_popped <= 1'b0;
                if (fill_count == 0)       RX3 <= RxData;
                else if (fill_count == 1)  RX2 <= RxData;
                else if (fill_count == 2)  RX1 <= RxData;
                else if (fill_count == 3)  RX0 <= RxData;

                fill_count <= fill_count + 1;
                
                if (recieved_while_full == 1'b1) begin
                    recieved_while_full <= 1'b0;
                end
            end
            
            if (!push && pop) begin
                just_popped <= 1'b1;
                just_pushed <= 1'b0;
                fill_count <= fill_count - 1;
                if (fill_count == 2) begin
                    RX3 <= RX2;
                end
                if (fill_count == 3) begin
                    RX3 <= RX2;
                    RX2 <= RX1;
                end
                if (fill_count == 4) begin
                    RX3 <= RX2;
                    RX2 <= RX1;
                    RX1 <= RX0;
                end
            end
        
            if (push && pop) begin
                just_pushed <= 1'b1;
                just_popped <= 1'b1;
                if (fill_count == 1) begin
                    RX3 <= RxData;
                end
                if (fill_count == 2) begin
                    RX3 <= RX2;
                    RX2 <= RxData;
                end
                if (fill_count == 3) begin
                    RX3 <= RX2;
                    RX2 <= RX1;
                    RX1 <= RxData;
                end
                if (fill_count == 4) begin
                    RX3 <= RX2;
                    RX2 <= RX1;
                    RX1 <= RX0;
                    RX0 <= RxData;                    
                end
                if (recieved_while_full == 1'b1) begin
                    recieved_while_full <= 1'b0;
                end
                
            end    
        end
    end
endmodule
