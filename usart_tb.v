`timescale 1ns / 1ps

module tb_usart;

    reg clk;
    reg rst;
    
    reg tx_start;
    reg [7:0] tx_data;
    
    wire tx_out;
    wire tx_busy;
    
    wire [7:0] rx_data;
    wire rx_ready;

    // Instantiate Top Module
    usart_top #(
        .CLK_FREQ(50000000), // 50 MHz
        .BAUD_RATE(115200)   // 115200 bps
    ) uut (
        .clk(clk),
        .rst(rst),
        .rx(tx_out),         // LOOPBACK: Connect TX output to RX input
        .rx_data(rx_data),
        .rx_ready(rx_ready),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx_out),
        .tx_busy(tx_busy)
    );

    // 50MHz Clock Generation (20ns period)
    always #10 clk = ~clk;

    initial begin
        // Initialize Inputs
        clk = 0;
        rst = 1;
        tx_start = 0;
        tx_data = 0;

        // Reset the system
        #100;
        rst = 0;
        #100;

        // --- TRANSMIT FIRST BYTE ---
        // Transmit character 'A' (Hex: 41)
        tx_data = 8'h41;
        tx_start = 1;
        #20; // Hold start signal for one clock cycle
        tx_start = 0;

        // Wait for receiver to signal it has received the byte
        wait(rx_ready == 1'b1);
        $display("Received Byte 1: %h", rx_data);
        #100;

        // --- TRANSMIT SECOND BYTE ---
        // Transmit character 'B' (Hex: 42)
        tx_data = 8'h42;
        tx_start = 1;
        #20;
        tx_start = 0;

        // Wait for receiver again
        wait(rx_ready == 1'b1);
        $display("Received Byte 2: %h", rx_data);
        #500;

        $display("Simulation Finished Successfully.");
        $stop; // Halts the ISim simulation
    end

endmodule
