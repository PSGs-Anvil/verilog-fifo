# 8 x 8 FIFOs in Verilog

Both designs store eight 8-bit words. Writes are accepted when `wr_en && !full`, reads when `rd_en && !empty`. The registered output holds its last value between reads. Reset discards all queued words.

| RTL | Testbench | Clocking |
| --- | --- | --- |
| [fifo_8x8](fifo_8x8.v) | [fifo_8x8_tb](fifo_8x8_tb.v) | One 10 ns clock |
| [async_fifo_8x8](async_fifo_8x8.v) | [async_fifo_8x8_tb](async_fifo_8x8_tb.v) | 10 ns write and 14 ns read clocks |

The synchronous FIFO uses an extra wrap bit. Simultaneous requests at full accept only the read, and at empty accept only the write.

The asynchronous FIFO uses binary memory addresses and registered Gray pointers. Each pointer crosses through two destination registers. Remote progress takes time to reach the local flag, so full or empty may stay high for extra cycles. Assert the shared active-high reset with both clocks running and keep requests low through two rising edges of each clock after release.

## Run the tests

In Vivado, add the RTL as design sources and the testbenches as simulation sources. Select each testbench in turn as simulation top and run behavioral simulation to completion.

With Icarus Verilog, run from the repository root. Define DUMP to generate VCD waveforms.

```sh
iverilog -g2005 -DDUMP -o sync.vvp fifo_8x8.v fifo_8x8_tb.v
vvp sync.vvp
iverilog -g2005 -DDUMP -o async.vvp async_fifo_8x8.v async_fifo_8x8_tb.v
vvp async.vvp
```

Each bench prints PASS or FAIL. It checks reset, eight writes, a rejected ninth write, ordered reads, underflow, wraparound and overlapping transfers. Expected reads are 5 through 40 and 50 through 85 in steps of five.

## Hardware scope

These are educational RTL examples. Before FPGA use, check dual-clock memory inference, constrain both clocks and Gray bus delays or skew, and review CDC and timing reports. RTL simulation cannot verify metastability behavior.
