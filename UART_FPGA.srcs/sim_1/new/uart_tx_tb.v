`timescale 1ns / 1ps

module uart_tx_tb();
    reg clk = 1'b0;
    reg reset;
    reg [7:0] tx_data_byte;
    reg tx_start = 1'b0;
    wire tx_busy;
    wire tx_done;
    wire tx_wire;
    
    integer test_number = 1;
    reg [8:0] byte_counter = 9'h00;
    reg [7:0] expected_byte;
    reg[7:0] received_byte;
    
    localparam TEST_DELAY = 1_000_000;
    uart_tx instance1 (.clk(clk), .reset(reset), .tx_wire(tx_wire), .tx_busy(tx_busy), .tx_done(tx_done), .tx_data_byte(tx_data_byte), .tx_start(tx_start));
    
    always #5 clk = ~clk;
    
    integer bytes_transmitted = 0;
    integer successful_transmission = 0;
    integer faulty_transmission = 0;
    
    time tx_done_start_time;
    time tx_done_end_time;
    time tx_done_time_duration;

    task transmit_byte;
    input [7:0] data;
    begin
        wait (tx_busy == 1'b0);
        bytes_transmitted = bytes_transmitted + 1;
        expected_byte = data;
        @(negedge clk);
        tx_start = 1;
        tx_data_byte = data;
        @(negedge clk);
        tx_start = 0;
    end
    endtask  
    
    task monitor_byte;
    reg [4:0] counter;
    begin
        wait (tx_wire == 1'b0);
        #52085;
        if (tx_wire == 1'b0)
            begin
                #104170; 
                for (counter = 0; counter <= 7; counter = counter + 1)
                begin
                    received_byte[counter] = tx_wire;
                    #104170; 
                end
                if (received_byte === expected_byte && tx_wire)
                    begin
                        $display ("[PASS]");
                        successful_transmission = successful_transmission + 1;
                    end
                else
                    begin
                        $display ("[FAIL]");
                        faulty_transmission = faulty_transmission + 1;
                    end
            end
    end
    endtask 
    
    always @(posedge tx_done)
        begin
            tx_done_start_time = $time;
        end
    always @(negedge tx_done)
        begin
            tx_done_end_time = $time;
            tx_done_time_duration = tx_done_end_time - tx_done_start_time;
        end

    initial
    begin
        // Test Case #1: Checking reset works
        test_number = 1;
         
        #100;
        reset = 1'b1;
        #200;
        
        $display ("Baud Counter = %d, Bit Counter = %d", instance1.tx_bit_counter, instance1.tx_baud_counter);
        if (instance1.tx_bit_counter === 0 && instance1.tx_baud_counter === 0)
            begin
                $display ("[PASS] The counters have been reset");
            end
        else
            begin
                $display("[FAIL] The counters have not been reset");
            end
        $display ("TX Done Flag = %d, TX Busy Flag = %d", tx_done, tx_busy);
        if (!tx_done && !tx_busy)
            begin
                $display ("[PASS] The flags have been reset");
            end
        else
            begin
                $display ("[FAIL] The flags have not been reset");
            end
        if (instance1.tx_state == instance1.IDLE)
            begin
                $display("[PASS] TX STATE has been reset to IDLE");
            end
        else
            begin
                $display("[FAIL] TX STATE has failed to reset to IDLE");
            end
        if (instance1.tx_buffer == 8'd0)
            begin
                $display("[PASS] TX Buffer has been cleared");
            end
        else
            begin
                $display("[FAIL] TX Buffer has NOT been cleared");
            end
      #200;
      reset = 1'b0;
      
      #TEST_DELAY; 
      
      // Test Case #2: Check what happens when tx_start == 1
      
      reset = 1'b1;
      #200;
      reset = 1'b0;
      #200;
      
      @(negedge clk);
      tx_start = 1'b1;
      tx_data_byte = 8'hA8;
      
      @(negedge clk);
      tx_start = 1'b0;
      
      if (instance1.tx_state == instance1.START)
        begin
            $display("[PASS] TX State is START");
        end
      else
        begin
            $display("[FAIL] TX State is NOT START");
        end
      
      if (instance1.tx_buffer === tx_data_byte)
        begin
            $display("[PASS] TX's data byte has successfully copied to it's buffer");
        end
      else
        begin
            $display("[FAIL] TX's data byte has NOT copied to the buffer");
        end
      
      if (tx_busy)
        begin
            $display("[PASS] TX's Busy Flag has raised");
        end
      else
        begin
            $display("[FAIL] TX's Busy Flag has not raised");
        end
      
      if (!tx_wire)
        begin
            $display("[PASS] TX start bit asserted");
        end
      else
        begin
            $display("[FAIL] TX start bit hasn't asserted");
        end
        
     // Test Case #3: Try to send every possible byte
     
     reset = 1'b1;
     #200;
     reset = 1'b0;
     #200;
     
     for(byte_counter = 9'h00; byte_counter <= 255; byte_counter = byte_counter + 1)
        begin
            fork
                transmit_byte(byte_counter[7:0]);
                monitor_byte();
            join
            $display ("EXPECTED BYTE: %h | RECEIVED BYTE %h", expected_byte, received_byte);
        end
      $display ("SUCCESSFUL TRANSMISSIONS: %d | FAULTY TRANSMISSIONS: %d", successful_transmission, faulty_transmission);
    wait(tx_busy == 1'b0);
    
    // Test Case #4: Mid-Frame Reset
    
    reset = 1'b1;
    #200;
    reset = 1'b0;
    #200;
    transmit_byte(8'h00);
        
    #500_000;
    
    if (tx_busy)
        begin
            $display("[PASS] TX is busy");
        end
    else
        begin
            $display("[FAIL] TX isn't busy");
        end        
        
    reset = 1'b1;
    #200;
    reset = 1'b0;
    #200;
           
    if(instance1.tx_state == instance1.IDLE)
        begin
            $display("[PASS] TX STATE is IDLE");
        end
    else
        begin
            $display("[FAIL] TX STATE is not IDLE");
        end
    
    if (!tx_busy)
        begin
            $display("[PASS] TX is NOT busy");
        end
    else
        begin
            $display("[FAIL] TX is busy");
        end 
        
    if (tx_wire)
        begin
            $display("[PASS] TX is initialized to HIGH");
        end
    else
        begin
            $display("[FAIL] TX is NOT HIGH");
        end     
            
    // Test Case #5: Check that tx_done only asserts for one clock cycle
    transmit_byte(8'hA5);

    @(posedge tx_done);
    @(negedge tx_done);
    #1;

    if (tx_done_time_duration == 10)
        begin
            $display("[PASS] TX DONE flag runs for 10ns");
        end
    else if (tx_done_time_duration > 10)
        begin
            $display("[FAIL] TX DONE flag runs for longer than 10ns");
        end
    else if (tx_done_time_duration < 10)
        begin
            $display("[FAIL] TX DONE flag runs for a shorter time than 10ns");
        end

    $finish;
    end 
    

endmodule
