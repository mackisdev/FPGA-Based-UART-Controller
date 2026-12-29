`timescale 1ns / 1ps

module uart_tx(input wire clk, input wire reset, output reg tx_wire, output reg tx_busy, output reg tx_done, input wire [7:0] tx_data_byte, input wire tx_start);

// TX States
    localparam IDLE = 2'b00;
    localparam START = 2'b01;
    localparam TRANSMIT = 2'b10;
    localparam STOP = 2'b11;
    reg [1:0]tx_state = IDLE;

// TX Logic
    localparam BAUDRATE = 14'd9600; //9600 Baud Rate
    localparam CLOCK_FREQ = 27'd100_000_000; //100 MHZ
    localparam CYCLEPERBIT = (CLOCK_FREQ + BAUDRATE/2) / BAUDRATE; // 10417 Cycles per bit
    reg [13:0] tx_baud_counter = 14'b0;
    reg [2:0] tx_bit_counter = 3'b000;
    reg [7:0] tx_buffer;
    
    always @(posedge clk)
        begin
            if(tx_state == IDLE && tx_start)
                begin
                     tx_buffer <= tx_data_byte;
                end
        end
    
    always @(posedge clk)
        begin
            if (reset)
                begin
                    tx_baud_counter <= 14'b0;
                    tx_bit_counter <= 3'b000;
                    tx_state <= IDLE;
                    tx_busy <= 1'b0;
                    tx_done <= 1'b0;    
                    tx_wire <= 1'b1;
                end
            else 
                begin
                    case(tx_state)
                        IDLE: begin
                                tx_baud_counter <= 14'b0;
                                tx_bit_counter <= 3'b0;
                                tx_done <= 1'b0;
                                tx_wire <= 1'b1;
                                if (tx_start == 1)
                                    begin
                                        tx_busy <= 1;
                                        tx_wire <= 0; // Start bit
                                        tx_state <= START;
                                    end
                              end
                         START: begin
                                tx_baud_counter <= tx_baud_counter + 1;
                                if (tx_baud_counter == CYCLEPERBIT - 1)
                                    begin
                                        tx_baud_counter <= 14'b0;
                                        tx_wire <= tx_buffer[tx_bit_counter];
                                        tx_state <= TRANSMIT;
                                    end
                                end
                         TRANSMIT: begin
                                tx_baud_counter <= tx_baud_counter + 1;
                                if (tx_baud_counter == CYCLEPERBIT - 1)
                                    begin
                                        if (tx_bit_counter < 7)
                                            begin
                                                tx_bit_counter <= tx_bit_counter + 1;
                                                tx_wire <= tx_buffer[tx_bit_counter + 1];
                                                tx_baud_counter <= 14'b0;
                                            end
                                        else if (tx_bit_counter == 7)
                                            begin
                                               tx_baud_counter <= 14'b0;
                                               tx_wire <= 1'b1;
                                               tx_state <= STOP;
                                            end
                                    end
                                end
                         STOP: begin
                               tx_baud_counter <= tx_baud_counter + 1;
                               if (tx_baud_counter == CYCLEPERBIT - 1)
                                  begin
                                        tx_busy <= 1'b0;
                                        tx_done <= 1'b1;
                                        tx_state <= IDLE;
                                  end
                               
                               end
                        endcase
                end
        end
endmodule
