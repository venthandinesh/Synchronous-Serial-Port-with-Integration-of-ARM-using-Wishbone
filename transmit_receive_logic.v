`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2025 01:44:33 PM
// Design Name: 
// Module Name: transmit_receive_logic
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


// transmit_receive_logic.v
// Synthesizable Transmit + Receive Logic for SSP
// Assumptions described above are required for correct interfacing.

module transmit_receive_logic (
    input  wire        PCLK,
    input  wire        CLEAR_B,

    // Interface to TxFIFO
    input  wire [7:0]  TxData,    // byte from FIFO
    input  wire        tx_check_empty,   // FIFO not empty
    output reg         txRdEn,    // pulse to pop FIFO
    //input wire         

    // Interface to RxFIFO
    output wire  [7:0]  RxData,
    output reg         rxPush,
    input  wire        rxFull,

    // External serial signals / frame inputs
    input  wire        SSPCLKIN,
    input  wire        SSPFSSIN,
    input  wire        SSPRXD,

    // Outputs for transmission
    output wire         SSPCLKOUT,
    output wire         SSPFSSOUT,
    output wire         SSPOE_B,
    output reg         SSPTXD,
    output wire        transmit_in_progress,
    output wire        recieve_finish,
    input wire rx_full
);

    assign SSPCLKOUT =  SSPCLKIN;

    reg [7:0] tx_shift;
    reg [2:0] bit_cnt;



    reg [1:0] tx_state;
    
    reg [7:0]  tx_internal;  // what needs to be transmitted
    reg rx_ready; //when tx_internal is done uploading


    


    reg [1:0] check_begin_tx;
        
    assign SSPFSSOUT = (bit_cnt == 3'd7);

    reg transmit_in_progress_reg;
    assign transmit_in_progress = transmit_in_progress_reg;

    reg save_bit0;
    
    reg postpone_empty_tx;
    
    always @(posedge SSPCLKIN or negedge CLEAR_B) begin
        if (!CLEAR_B) begin
            tx_state   <= 2'b00;
            bit_cnt    <= 3'd0;
            SSPTXD     <= 1'b0;
            transmit_in_progress_reg <= 1'b0;
            postpone_empty_tx <= 1'b0;
        end else begin
            // default
            
            case (tx_state)
                
                2'b00: begin
                    transmit_in_progress_reg <= 1'b0;
                    SSPTXD    <= 1'b0;
                    postpone_empty_tx <= 1'b0;
                    if ((!tx_check_empty) && (rx_full != 1'b1)) begin
                        bit_cnt   <= 3'd7;  // start from MSB
                        tx_state <= 2'b01;
                        transmit_in_progress_reg <= 1'b1;
                    end
                end

                2'b01: begin
                    
                    SSPTXD    <= TxData[bit_cnt];
                    if (bit_cnt == 3'd7) begin
                        transmit_in_progress_reg <= 1'b1;
                    end
                    
                    if (bit_cnt == 0) begin
                        transmit_in_progress_reg <= 1'b0;
                        bit_cnt   <= 3'd7;
                        /*else*/ if (tx_check_empty || rx_full) begin
                            //postpone_empty_tx <= 1'b1;
                            tx_state <= 2'b00;
                            bit_cnt   <= 3'd0;                        
                        end
                    end else begin
                        bit_cnt <= bit_cnt - 1'b1;
                    end                
                end

            endcase
        end
    end


    reg SSPOE_B_int;
    
    always @(posedge PCLK or negedge CLEAR_B) begin
        if (!CLEAR_B)
            SSPOE_B_int <= 1'b1;
        else if (tx_state == 2'b01)
            SSPOE_B_int <= 1'b0;
        else
            SSPOE_B_int <= 1'b1;
    end
    
    reg sync1, sync2;

    always @(posedge SSPCLKIN or negedge CLEAR_B) begin
        if (!CLEAR_B) begin
            sync1 <= 1'b1;
            sync2 <= 1'b1;
        end else begin
            sync1 <= SSPOE_B_int;
            sync2 <= sync1;
        end
    end
    
    assign SSPOE_B = sync2;
    
/*
    always @(negedge SSPCLKIN or negedge CLEAR_B) begin 
        if (!CLEAR_B)
            SSPOE_B <= 1'b1;  // disabled
        else begin
            if (tx_state == 2'b01)
                SSPOE_B <= 1'b0;   // enable just after negedge BEFORE first bit
            else
                SSPOE_B <= 1'b0;   // disable on negedge AFTER the last bit
        end
    end
*/ 
    reg [7:0]  rx_internal;
    reg [7:0]  prev_rx_internal;
    reg postpone_empty_rx;
    reg [2:0] rx_bit_cnt;
    reg [1:0] rx_state;
    reg recieve_in_progress_reg;
    reg thru_bit0;
    
    assign recieve_finish = (thru_bit0 == 1) ? 1'b1 : 1'b0;
    assign RxData = (rx_full) ? prev_rx_internal : rx_internal;
    always @(posedge SSPCLKIN) begin
        if (!CLEAR_B) begin
            rx_state   <= 2'b00;
            rx_bit_cnt    <= 3'd0;
            recieve_in_progress_reg <= 1'b0;
            thru_bit0 <= 1'b0;
            rx_internal <= 8'b0;
        end else begin
            
            case (rx_state)
                
                2'b00: begin
                    thru_bit0 <= 1'b0;
                    rx_bit_cnt   <= 3'd0;
                    if (SSPFSSIN) begin
                        rx_bit_cnt   <= 3'd7;
                        rx_state <= 2'b01;
                        
                        if (thru_bit0 == 1'b1) begin
                            
                        end
                    end
                end

                2'b01: begin
                        thru_bit0 <= 1'b0;
                        rx_internal[rx_bit_cnt] <= SSPRXD;
                        if (rx_bit_cnt == 0) begin
                                thru_bit0 <= 1'b1;
                                rx_internal[3'd0] <= SSPRXD;
                                prev_rx_internal <= rx_internal;
                                if (SSPFSSIN) begin
                                    rx_bit_cnt <= 3'd7;
                                end else /*if (postpone_empty_rx == 1'b1)*/ begin
                                    rx_state <= 2'b00;
                                end
                        end else begin
                            rx_bit_cnt <= rx_bit_cnt - 1'b1;
                        end
                    
                end

            endcase
        end
    end

endmodule
