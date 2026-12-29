`timescale 1ns / 1ps

module uart_rx_tb();
    // Declaring test bench signals
    reg clk = 1'b0;
    reg reset;
    reg rx_wire;
    wire [7:0] rx_data_byte;
    wire rx_valid;
    wire rx_error;
    
    reg [7:0] expected_data;
    
    integer bytes_sent = 0;
    integer bytes_valid = 0;
    integer bytes_failed = 0;
    
    reg [8:0] max_value = 9'h00;
    
    localparam TEST_DELAY = 20'd1000000;
    
    uart_rx instance1 (.clk(clk), .reset(reset), .rx_wire(rx_wire), .rx_data_byte(rx_data_byte), .rx_valid(rx_valid), .rx_error(rx_error));
   
    always #5 clk = ~clk;
    
    always @(posedge rx_valid)
        begin
            if(rx_data_byte === expected_data)
                begin
                    $display("[PASS] Received Byte: %h | Expected Byte: %h", rx_data_byte, expected_data);
                    bytes_valid = bytes_valid + 1;
                end
            else
                begin
                    $display("[FAILED] Received Byte: %h | Expected Byte: %h", rx_data_byte, expected_data);
                    bytes_failed = bytes_failed + 1;
                end
        end
    
    task send_byte;
        input [7:0] data;
        reg [3:0] counter;
        begin
            bytes_sent = bytes_sent + 1;                    
            expected_data = data;
            rx_wire = 1'b0;
            #104170;
            
            for(counter = 0; counter <= 3'd7; counter = counter+1)
                begin
                    rx_wire = data[counter];
                    #104170;
                end
                
            rx_wire = 1'b1;
            #104170;
            
        end
    endtask
    
    initial 
        begin
            // Test Case #1: Receiving one byte
            rx_wire = 1'b1;
            reset = 1'b1;
            #100;
            reset = 1'b0;
            #100;
            
            send_byte(8'h4D);
            
            reset = 1'b1;
            #100;
            reset = 1'b0;
            #100;
            
            #TEST_DELAY;
            
            // Test Case #2: Receiving multiple bytes back to back 
            
            send_byte(8'h4D); // M
            send_byte(8'h41); // A
            send_byte(8'h43); // C
            send_byte(8'h4B); // K
            send_byte(8'h45); // E
            send_byte(8'h4E); // N
            send_byte(8'h5A); // Z
            send_byte(8'h59); // Y
            
            reset = 1'b1;
            #100;
            reset = 1'b0;
            #100;
            
            #TEST_DELAY;
            
            $display ("======= UART RX TEST SUMMARY =======");
            $display ("Bytes transmitted: %0d", bytes_sent);
            $display ("Correct reception: %0d", bytes_valid);
            $display ("Data mismatches: %0d", bytes_failed);
            $display ("====================================");
            
            if (bytes_sent === bytes_valid && bytes_failed === 0)
                begin
                    $display ("[PASS]");
                end
            else
                begin
                    $display ("[FAILED]");
                end
            
            // Test Case #3: Test Every possible byte
            for (max_value = 9'd0; max_value <= 9'd255; max_value = max_value + 9'd1)
                begin
                    send_byte(max_value[7:0]);
                end
                
            $display ("======= UART RX TEST SUMMARY =======");
            $display ("Bytes transmitted: %0d", bytes_sent);
            $display ("Correct reception: %0d", bytes_valid);
            $display ("Data mismatches: %0d", bytes_failed);
            $display ("====================================");
            
            if (bytes_sent === bytes_valid && bytes_failed === 0)
                begin
                    $display ("[PASS]");
                end
            else
                begin
                    $display ("[FAILED]");
                end

            $finish;
        end
    
endmodule
