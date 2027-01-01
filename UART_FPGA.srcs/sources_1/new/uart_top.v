`timescale 1ns / 1ps

module uart_top(input wire clk, input wire reset, input wire rx_wire, output wire tx_wire);

// RX
wire [7:0] rx_data_byte;
wire rx_valid;
wire rx_error;

uart_rx rx_instance(.clk(clk), .reset(reset), .rx_wire(rx_wire), .rx_data_byte(rx_data_byte), .rx_valid(rx_valid), . rx_error(rx_error));

// TX
wire tx_busy;
wire tx_done;
reg [7:0] tx_data_byte;
reg tx_start;

uart_tx tx_instance(.clk(clk), .reset(reset), .tx_wire(tx_wire), .tx_busy(tx_busy), .tx_done(tx_done), .tx_data_byte(tx_data_byte), .tx_start(tx_start));

reg [7:0] pending_byte = 8'h00;
reg pending;

always @(posedge clk)
    begin
        if (reset)
            begin
                tx_start <= 1'b0;
                tx_data_byte <= 8'h00;
                pending_byte <= 8'h00;
                pending <= 1'b0;
            end
        else
            begin
                tx_start <= 1'b0;
                if (rx_valid)
                    begin
                        pending_byte <= rx_data_byte;
                        pending <= 1'b1;
                    end
                if (pending && !tx_busy && !tx_start)
                    begin
                        tx_data_byte <= pending_byte;
                        pending <= rx_valid;
                        tx_start <= 1'b1;
                    end
            end
      end
endmodule
