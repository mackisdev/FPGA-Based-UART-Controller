# FPGA UART Echo Controller

At the start of break, I was still figuring out what an XOR gate did. By the end, I could type `mack` into a serial terminal and get it back from a UART controller I wrote in Verilog.

This was my first FPGA project. I used a Digilent Basys 3, Vivado and the serial monitor in VS Code.

## Seeing it work on the board

[![Typing mack and seeing it echoed in VS Code](media/uart-echo.gif)](media/uart-echo.mp4)

[Watch the full video (9 seconds)](media/uart-echo.mp4)

If you're wondering why the first line says `mackmackmack`, I had line endings turned off. The FPGA sends back exactly what I give it, so I had to send a newline too.

<img src="media/basys-3.webp" alt="My Basys 3 connected to my PC over USB with the power and DONE LEDs lit" width="640">

## How I built it

I started with the [receiver](UART_FPGA.srcs/sources_1/new/uart_rx.v). The part that took me a while to understand was the timing. I knew I wanted to check the start bit halfway through, so at first I made the start bit half as long in my testbench. The bit actually lasts the full 104.17 microseconds. It's the receiver that waits half that time to check it.

Once I had RX working, I built the [transmitter](UART_FPGA.srcs/sources_1/new/uart_tx.v). It takes a byte, saves a copy and sends it out one bit at a time, starting with the least significant bit.

I connected the two in [uart_top.v](UART_FPGA.srcs/sources_1/new/uart_top.v). The tricky part was that `rx_valid` only stays high for one clock cycle. If TX is busy, that signal can disappear before TX is ready. I added a one-byte buffer and a flag to remember there's a byte waiting.

That buffer has a limit. If a second byte arrives while the first is still waiting and TX can't take it yet, the new byte overwrites the old one.

## How I tested it

I started by looking at waveforms in Vivado. Once I wanted to check every possible byte, it was a lot easier to have the testbenches compare what I sent with what came out.

| XSim test | What I sent | What came back |
| --- | --- | --- |
| [RX](UART_FPGA.srcs/sim_1/new/uart_rx_tb.v) | One byte, then `MACKENZY` back to back, then all 256 byte values | 265 matches |
| [TX](UART_FPGA.srcs/sim_1/new/uart_tx_tb.v) | Every byte from `0x00` to `0xFF` | 256 matches |
| RX and TX together | All 256 byte values through the echo controller | 256 matches in order |

I also tried sending a false start, holding the stop bit low and resetting the controller halfway through a frame. I checked that `rx_valid` and `tx_done` each lasted one clock cycle (10 ns).

Both module testbenches are linked above. I ran the echo test separately with a temporary testbench.

## Try it yourself

1. Open [UART_FPGA.xpr](UART_FPGA.xpr) in Vivado and set `uart_top` as the design top.
2. Generate the bitstream and program the Basys 3 through Hardware Manager.
3. Open the board's USB serial port at **9,600 baud, 8 data bits, no parity and 1 stop bit**. Turn off flow control and local echo so the terminal only shows what comes back from the board.
4. Send a short message. Choose CRLF if you want each reply on its own line.

I used the board's 100 MHz clock (W5), which works out to 10,417 clock cycles per bit. The right button (T17) resets the controller. RX is on B18 and TX is on A18. You can find all four pins in the [constraints file](UART_FPGA.srcs/constrs_1/new/constraints_1.xdc).
