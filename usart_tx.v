`timescale 1ns / 1ps

module usart_tx #(
    parameter CLK_FREQ = 50000000,  // Default: 50 MHz
    parameter BAUD_RATE = 115200    // Default: 115200 bps
)(
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,
    output reg tx,
    output reg tx_busy
);

    localparam BIT_TICK = CLK_FREQ / BAUD_RATE;
    
    reg [15:0] tick_counter;
    reg [2:0] bit_index;
    reg [1:0] state;

    localparam IDLE  = 2'b00, 
               START = 2'b01, 
               DATA  = 2'b10, 
               STOP  = 2'b11;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            tx <= 1'b1;
            tx_busy <= 1'b0;
            tick_counter <= 0;
            bit_index <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                    if (tx_start) begin
                        state <= START;
                        tx <= 1'b0; // Drive line low for Start bit
                        tx_busy <= 1'b1;
                        tick_counter <= 0;
                    end
                end
                
                START: begin
                    if (tick_counter == BIT_TICK - 1) begin
                        state <= DATA;
                        tick_counter <= 0;
                        bit_index <= 0;
                    end else begin
                        tick_counter <= tick_counter + 1;
                    end
                end
                
                DATA: begin
                    tx <= tx_data[bit_index]; // Send LSB first
                    if (tick_counter == BIT_TICK - 1) begin
                        tick_counter <= 0;
                        if (bit_index == 7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1;
                    end else begin
                        tick_counter <= tick_counter + 1;
                    end
                end
                
                STOP: begin
                    tx <= 1'b1; // Drive line high for Stop bit
                    if (tick_counter == BIT_TICK - 1) begin
                        state <= IDLE;
                    end else begin
                        tick_counter <= tick_counter + 1;
                    end
                end
            endcase
        end
    end
endmodule
