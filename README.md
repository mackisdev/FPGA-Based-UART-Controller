# FPGA-Based-UART-Controller

UART on the Basys 3
I’m building a UART controller in Verilog so my Basys 3 FPGA can exchange data with my computer at 9,600 baud.

I’ve written the [transmitter](rtl/uart_tx.v) and [receiver](rtl/uart_rx.v), but I haven’t tested them yet. My next step is to write a testbench for each one.

[uart_top.v](rtl/uart_top.v) is empty for now. That’s where I’ll connect the two modules and decide what the board does with the data it receives.
