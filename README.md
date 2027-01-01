# FPGA-Based UART Controller

I built a UART controller in Verilog for serial communication between my Digilent Basys 3 FPGA and my computer at 9,600 baud.

## Current progress

I've implemented the [receiver](UART_FPGA.srcs/sources_1/new/uart_rx.v) and [transmitter](UART_FPGA.srcs/sources_1/new/uart_tx.v). Both passed all 256 possible byte values in Vivado XSim. The [echo controller](UART_FPGA.srcs/sources_1/new/uart_top.v) connects them using a one-byte pending buffer. If another byte arrives while the buffer is full and TX cannot accept it, the newer byte replaces the waiting byte.

## Simulation results

| Module | Test | Result |
| --- | --- | --- |
| [RX testbench](UART_FPGA.srcs/sim_1/new/uart_rx_tb.v) | One byte, an eight-byte burst, and a sweep from `0x00` through `0xFF` | 265 frames, 0 data mismatches |
| [TX testbench](UART_FPGA.srcs/sim_1/new/uart_tx_tb.v) | Consecutive transmissions from `0x00` through `0xFF` | 256 frames, 0 failures |

The RX testbench drives the serial input and compares each received byte with the expected value. I also tested false starts, framing errors, mid-frame reset, and the 10 ns `rx_valid` pulse.

The TX testbench checks reset and transmission startup. It then samples `tx_wire` near the middle of each bit, reconstructs the byte least significant bit first, and checks the data and stop bit.

I also tested a mid-frame TX reset and verified that `tx_done` stayed high for one 10 ns clock cycle. A separate integration simulation echoed all 256 byte values in order with zero mismatches. The repository includes the two module testbenches.

## Hardware test

I programmed the Basys 3 and saw the serial monitor return `mack`, `m` and `u`.

1. Open `UART_FPGA.xpr` in Vivado and select `uart_top` as the design top.
2. Generate the bitstream and program the board through Hardware Manager.
3. Open the USB serial port at 9,600 baud, 8N1, with flow control and local echo disabled.
4. Send a short message and compare the returned bytes with the original. The controller echoes line endings only when you send them.

The [Basys 3 constraints](UART_FPGA.srcs/constrs_1/new/constraints_1.xdc) map reset to the right button (T17), the clock to W5, RX to B18 and TX to A18.

## Specifications

| Setting | Value |
| --- | --- |
| FPGA board | Digilent Basys 3 (Artix-7) |
| System clock | 100 MHz |
| Baud rate | 9,600 |
| Clock cycles per bit | 10,417 |
| Frame format | 8N1 (8 data bits, no parity, 1 stop bit) |
| Bit order | Least significant bit first |
| Idle level | High |
