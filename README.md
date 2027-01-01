# FPGA-Based UART Controller

I'm building a UART controller in Verilog for serial communication between my Digilent Basys 3 FPGA and my computer at 9,600 baud.

## Current progress

I've implemented the [receiver](UART_FPGA.srcs/sources_1/new/uart_rx.v) and [transmitter](UART_FPGA.srcs/sources_1/new/uart_tx.v). Both passed all 256 possible byte values in Vivado XSim. I've completed my planned receiver tests and am finishing the transmitter tests.

## Simulation results

| Module | Test | Result |
| --- | --- | --- |
| [RX testbench](UART_FPGA.srcs/sim_1/new/uart_rx_tb.v) | One byte, an eight-byte burst, and a sweep from `0x00` through `0xFF` | 265 frames, 0 data mismatches |
| [TX testbench](UART_FPGA.srcs/sim_1/new/uart_tx_tb.v) | Consecutive transmissions from `0x00` through `0xFF` | 256 frames, 0 failures |

The RX testbench drives the serial input and compares each received byte with the expected value. I also tested false starts, framing errors, mid-frame reset, and the 10 ns `rx_valid` pulse.

The TX testbench checks reset and transmission startup. It then samples `tx_wire` near the middle of each bit, reconstructs the byte least significant bit first, and checks the data and stop bit.

## Next steps

- Verify that a new request and changes to the input data leave an active transmission uninterrupted.
- Test a mid-frame TX reset and check that `tx_done` lasts one clock cycle.
- Integrate both modules in [uart_top.v](UART_FPGA.srcs/sources_1/new/uart_top.v) and test serial communication with a PC on the Basys 3.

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
