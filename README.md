# AXI4-Lite to SPI Master Controller (`AXI_SPI`) — Verilog RTL

![Language](https://img.shields.io/badge/HDL-Verilog--2005-blue)
![Protocol](https://img.shields.io/badge/Bus-AXI4--Lite%20%E2%86%94%20SPI-informational)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A **32-bit AXI4-Lite to SPI Master Controller (`axi4_lite_top`)** integrating an AXI4-Lite bus master/slave interface (`AXI_PC/`) with a configurable SPI Master (`SPI_PC/`, `SYS_CLK_FRQ = 100 MHz`).

---

## Architecture & Register Map

```mermaid
flowchart LR
    USR["User Interface
start / write / addr / wr_data"] --> AXIM["axi4_lite_master"]
    AXIM <-->|"32-bit AXI4-Lite"| AXIS["axi4_lite_slave
Register Bank"]
    AXIS <-->|"tx_data / frq_sel / start"| SPI["spi_master
control_unit + sclk_gen + shift_reg + bit_counter"]
    SPI --> IO["sclk / cs_n / mosi"]
```

| Register | Offset | Purpose |
|---|---|---|
| `CONTROL` | `0x00` | Start SPI transfer control |
| `STATUS` | `0x04` | `transfer_done` status |
| `TXDATA` | `0x08` | 8-bit SPI transmit payload |
| `RXDATA` | `0x0C` | 8-bit SPI receive register |
| `CLOCK` | `0x10` | `frq_sel` SCLK divider selection |

## Modules
- `AXI_PC/design/`: [`axi4_lite_top.v`](AXI_PC/design/axi4_lite_top.v), [`axi4_lite_master.v`](AXI_PC/design/axi4_lite_master.v), [`axi4_lite_slave.v`](AXI_PC/design/axi4_lite_slave.v)
- `SPI_PC/design/`: [`top.v`](SPI_PC/design/top.v), [`control_unit.v`](SPI_PC/design/control_unit.v), [`sclk_int.v`](SPI_PC/design/sclk_int.v), [`shift_reg.v`](SPI_PC/design/shift_reg.v), [`bit_cnt.v`](SPI_PC/design/bit_cnt.v)
- `AXI_PC/tb/`: [`tb_axi4_lite_top.v`](AXI_PC/tb/tb_axi4_lite_top.v) *(compiles cleanly; randomized testbench timeout under debug)*

## Compile Command
```bash
iverilog -g2005 -o sim.vvp SPI_PC/design/bit_cnt.v SPI_PC/design/control_unit.v SPI_PC/design/sclk_int.v SPI_PC/design/shift_reg.v SPI_PC/design/top.v AXI_PC/design/axi4_lite_master.v AXI_PC/design/axi4_lite_slave.v AXI_PC/design/axi4_lite_top.v AXI_PC/tb/tb_axi4_lite_top.v
```
