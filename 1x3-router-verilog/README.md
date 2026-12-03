# 1×3 Router using Verilog HDL

A small FSM-controlled 1×3 packet router reference implementation in Verilog. One input stream is directed to one of three output ports based on the destination field in the packet.

## Project overview

- One 8-bit input packet interface.
- Three 8-bit output interfaces.
- A two-bit destination field, `in_data[7:6]`, selects the output.
- Destination `00` routes to output 0, `01` to output 1, and `10` to output 2.
- Destination `11` is treated as an invalid destination and raises `error_pulse` for one clock cycle.
- A ready/valid handshake keeps each output packet stable until the selected receiver asserts its `outX_ready` signal.
- The FSM accepts one packet at a time; it returns to IDLE after the selected output accepts the packet.

**Important:** The supplied project summary did not specify the original router's packet format, data width, buffering, or handshake protocol. This repository therefore documents a clear reference interface. Modify the design to match your original RTL before describing these interface details as your own implementation.

## Repository structure

```text
1x3-router-verilog/
├── rtl/
│   └── router_1x3.v
├── sim/
│   └── tb_router_1x3.v
├── docs/
│   └── protocol-and-fsm.md
├── .gitignore
├── LICENSE
└── README.md
```

## FSM states

| State | Function |
|---|---|
| `IDLE` | Wait for a valid input packet and decode its destination |
| `SEND_0` | Hold output 0 valid until output 0 is ready |
| `SEND_1` | Hold output 1 valid until output 1 is ready |
| `SEND_2` | Hold output 2 valid until output 2 is ready |

## Tools

- Verilog HDL (Verilog-2001 compatible RTL)
- Xilinx ISE for behavioral simulation, as used in the project
- Optional: Icarus Verilog for command-line simulation

## Run in Xilinx ISE

1. Create a new ISE project.
2. Add `rtl/router_1x3.v` as a Verilog Design Source.
3. Add `sim/tb_router_1x3.v` as a Simulation Source.
4. Set `tb_router_1x3` as the simulation top module.
5. Run **Simulate Behavioral Model**.
6. Confirm the testbench reports `ROUTER TESTS PASSED`.

## Optional command-line simulation

```bash
iverilog -g2012 -o router_sim rtl/router_1x3.v sim/tb_router_1x3.v
vvp router_sim
```

## Verification included

The testbench checks routing to all three output ports, output data integrity, valid/ready behavior, and invalid-destination handling. It also checks that a selected output remains valid while the receiver is not ready.

## Limitations

This reference design has one-packet-at-a-time operation and no input FIFO, output FIFO, packet-length tracking, parity/CRC, or simultaneous multi-packet arbitration. Do not claim these features unless they exist in your original project.
