# FPGA-Based UART Controller

I'm building a UART controller in Verilog to enable serial
communication between my Basys 3 FPGA and my computer
at 9,600 baud.

## Current Progress

I've written the [transmitter](rtl/uart_tx.v) and
[receiver](rtl/uart_rx.v) modules. Both are awaiting
functional verification.

My next step is to write individual testbenches before
integrating both modules into [uart_top.v](rtl/uart_top.v).

## Specifications

- FPGA: Digilent Basys 3 (Artix-7)
- System Clock: 100 MHz
- Baud Rate: 9,600
- Data Bits: 8
- Stop Bits: 1
- Parity: None
