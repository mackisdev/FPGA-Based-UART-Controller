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
    
    integer receptions_before;
    integer framing_errors = 0;
    integer errors_before;
    
    time valid_start_time;
    time valid_end_time;
    time valid_duration; 
    
    reg [8:0] max_value = 9'h00;
    reg pulse_active = 1'b0;
    
    localparam TEST_DELAY = 20'd1000000;
    
    uart_rx instance1 (.clk(clk), .reset(reset), .rx_wire(rx_wire), .rx_data_byte(rx_data_byte), .rx_valid(rx_valid), .rx_error(rx_error));
   
    always #5 clk = ~clk;
    
    always @(posedge rx_valid)
        begin
            pulse_active = 1'b1;
            valid_start_time = $time;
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
    
    always @(negedge rx_valid)
        begin
         if (pulse_active == 1'b1)
            begin
            valid_end_time = $time;
            valid_duration = valid_end_time - valid_start_time;
            if (valid_duration == 10)
                begin
                    $display ("[PASS] Valid duration is one clock cycle");
                end
            else if (valid_duration > 10)
                begin
                    $display ("[FAIL] Valid duration is greater than one clock cycle");
                end
            else
                begin
                    $display ("[FAIL] Valid duration is less than one clock cycle");
                end
            pulse_active = 1'b0;
            end
            end
    always @(posedge rx_error)
        begin
            framing_errors = framing_errors + 1;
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
                    $display ("[PASS] There were 0 data mismatches");
                end
            else
                begin
                    $display ("[FAILED] There were %d data mismatches", bytes_failed);
                end
            #TEST_DELAY;
            
            // Test Case #4: Catch a false start bit
            reset = 1'b1;
            #100;
            reset = 1'b0;
            #100;
            
            receptions_before = bytes_valid + bytes_failed;

            rx_wire = 1'b0;
            #20_000;
            rx_wire = 1'b1;
            #35_000;
            
            if (instance1.rx_state === instance1.IDLE)
                begin
                    $display ("[PASS] Receiver returned to IDLE");
                end
           else
                begin
                    $display ("[FAIL] Receiver didn't return to IDLE");
                end
            
            #1_000_000;
                        
            if (receptions_before != bytes_valid + bytes_failed)
                begin
                    $display ("[FAIL] Valid is asserted");
                end
            else
                begin
                    $display ("[PASS] Valid isn't asserted");
                end 
                          
          send_byte(8'hA5);
          
          $display ("======= UART RX TEST SUMMARY =======");
          $display ("Bytes transmitted: %0d", bytes_sent);
          $display ("Correct reception: %0d", bytes_valid);
          $display ("Data mismatches: %0d", bytes_failed);
          $display ("====================================");
          
          #TEST_DELAY;
          
          // Test Case #5: Check to see if error asserts in the case that the transmitter asserts a low stop bit
          
          reset = 1'b1;
          #100;
          reset = 1'b0;
          #100;
          
          errors_before = framing_errors;
          receptions_before = bytes_valid + bytes_failed;
          
          rx_wire = 1'b0; // Start bit
          #104170;
          rx_wire = 1'b1; // D0
          #104170;
          rx_wire = 1'b0;
          #104170;
          rx_wire = 1'b0;
          #104170;
          rx_wire = 1'b1;
          #104170;
          rx_wire = 1'b0;
          #104170;
          rx_wire = 1'b1;
          #104170;
          rx_wire = 1'b0;
          #104170;
          rx_wire = 1'b0; //D7
          #104170;
          rx_wire = 1'b0; // Stop Bit
          #104170;
          
          if (framing_errors == errors_before + 1)
            begin
                $display("[PASS] Error Flag is functioning");
            end
          else
            begin
                $display("[FAIL] Error flag didn't assert");
            end
          
          rx_wire = 1'b1;
          
          #1_000_000;

          if(instance1.rx_state == instance1.IDLE)
            begin
                $display ("[PASS] Receiver has returned to IDLE");
            end
          else
             begin
                $display ("[FAIL] Receiver hasn't returned to IDLE");
             end
          
          if (receptions_before == bytes_valid + bytes_failed)
            begin
                $display ("[PASS] Valid wasn't asserted");
            end
          else
            begin
                $display ("[FAIL] Valid was asserted");
            end
          
          $display ("======= UART RX TEST SUMMARY =======");
          $display ("Bytes transmitted: %0d", bytes_sent);
          $display ("Correct reception: %0d", bytes_valid);
          $display ("Data mismatches: %0d", bytes_failed);
          $display ("Framing errors: %d", framing_errors);
          $display ("====================================");
            
          send_byte(8'hFF);
          
          // Test Case #6: Mid-Frame Reset
          reset = 1'b1;
          #100;
          reset = 1'b0;
          #100;
          
          receptions_before = bytes_valid + bytes_failed;
          
          rx_wire = 1'b0; // Start bit
          #104170;
          rx_wire = 1'b1; // D0
          #104170;
          rx_wire = 1'b1;
          #104170;
          rx_wire = 1'b0;
          #104170;
          reset = 1'b1;
          rx_wire = 1'b1;
          #200;
          
          if (instance1.rx_state == instance1.IDLE)
            begin
                $display("[PASS] Receiver has returned to IDLE");
            end
          else
            begin
                $display("[FAIL] Receiver has failed to return to IDLE");
            end
            
          if (instance1.rx_bit_counter == 0)
            begin
                $display("[PASS] Bit Counter has reset");
            end
          else 
            begin
                $display("[FAIL] Bit Counter hasn't reset");
            end
          
          if (instance1.rx_baud_counter == 0)
            begin
                $display("[PASS] Baud Counter has reset");
            end
          else
            begin
                $display("[FAIL] Baud Counter hasn't reset");
            end
          
          reset = 1'b0;
          #1_000_000;
 
          if(receptions_before == bytes_valid + bytes_failed)
            begin
                $display("[PASS] Valid wasn't asserted");
            end
          else
            begin
                $display("[FAIL] Valid was asserted");
            end
         
         send_byte(8'hFF);
         
         #TEST_DELAY;
         
          $finish;
        end
    
endmodule
