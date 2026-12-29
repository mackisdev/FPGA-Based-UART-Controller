`timescale 1ns / 1ps
`default_nettype none


module uart_rx(input wire rx_wire, input wire clk, input wire reset, output reg [7:0] rx_data_byte, output reg rx_valid, output reg rx_error);
// RX STATES
    localparam IDLE = 2'b0;
    localparam START = 2'b01;
    localparam DATA = 2'b10;
    localparam STOP = 2'b11;
    reg [1:0] rx_state = IDLE;
// Creating 8N1 frame
    localparam BAUDRATE = 14'd9600; //9600 Baud Rate
    localparam CLOCK_FREQ = 27'd100_000_000; //100 MHZ
    localparam CYCLEPERBIT = (CLOCK_FREQ + BAUDRATE/2) / BAUDRATE; // 10417 Cycles per bit
// RX logic
    // RX Synchronizer
    reg rx_box1 = 1'b1;
    reg rx_box2 = 1'b1;
    always @(posedge clk)
        begin
          rx_box1 <= rx_wire;
          rx_box2 <= rx_box1;
        end
    reg [13:0] rx_baud_counter = 14'd00;
    reg [2:0] rx_bit_counter = 3'd00;
    always @(posedge clk) begin
        if (reset)
            begin
                rx_state <= IDLE;
                rx_baud_counter <= 14'd0;
                rx_bit_counter <= 3'd0;
                rx_error <= 1'd0;
                rx_valid <= 1'd0;
                rx_data_byte <= 8'd0;
            end
        else begin
        case (rx_state)
            IDLE: 
                begin
                    rx_valid <= 1'd0;
                    rx_error <= 1'd0;
                    rx_baud_counter <= 0;
                    rx_bit_counter <= 0;
                    if (rx_box2 == 1'd0) 
                        begin
                            rx_state <= START;                   
                        end
                end
            START: 
                begin
                    rx_baud_counter <= rx_baud_counter + 1;
                    if (rx_baud_counter == (CYCLEPERBIT /2) - 1 && rx_box2 == 1'd0) 
                        begin
                            rx_state <= DATA;
                            rx_baud_counter <= 14'd0;
                        end
                    else if (rx_baud_counter == (CYCLEPERBIT /2) - 1 && rx_box2 == 1'd1) 
                        begin
                            rx_state <= IDLE;
                        end
                 end 
             DATA:
                begin
                    rx_baud_counter <= rx_baud_counter + 1;
                    if (rx_baud_counter == (CYCLEPERBIT -1))
                        begin
                            rx_data_byte <= {rx_box2, rx_data_byte[7:1]};
                            rx_bit_counter <= rx_bit_counter + 3'b01;
                            rx_baud_counter <= 14'd0;
                            if (rx_bit_counter == 3'b111)
                                begin
                                    rx_state <= STOP;
                                end
                        end
                end
              STOP:
                begin
                    rx_baud_counter <= rx_baud_counter + 1;
                    if (rx_baud_counter == (CYCLEPERBIT - 1))
                        begin
                            if(rx_box2 == 1'd1)
                                begin
                                    rx_valid <= 1'd1;
                                    rx_state <= IDLE;
                                end
                            else    
                                begin
                                    rx_error <= 1'd1;
                                    rx_state <= IDLE;
                                end
                        end
                end
               
          endcase 
        end 
      end
endmodule
