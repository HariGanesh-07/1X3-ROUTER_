# Packet protocol and FSM notes

## Reference packet format

```text
  bit 7   bit 6   bits 5:0
+-------+-------+----------+
| destination | payload   |
+---------------+----------+
```

The two most significant bits select one of three outputs. The reference implementation forwards the complete 8-bit packet unchanged to the selected output.

| `in_data[7:6]` | Destination | Result |
|---|---|---|
| `00` | Output 0 | `out0_valid` is asserted and `out0_data` holds the packet |
| `01` | Output 1 | `out1_valid` is asserted and `out1_data` holds the packet |
| `10` | Output 2 | `out2_valid` is asserted and `out2_data` holds the packet |
| `11` | Invalid | One-cycle `error_pulse` |

## Handshake

The input is accepted when `in_valid` is high while `in_ready` is high. An output transfer completes when its `outX_valid` and `outX_ready` are both high at a rising clock edge. Until that transfer completes, the selected output valid signal and data remain asserted/stable.

## FSM behavior

The state machine has four states: IDLE and one waiting state per output. Only one packet is outstanding at a time. This simple architecture is useful for demonstrating destination decoding, FSM control, and back-pressure handling. It is not a replacement for a buffered multi-channel router architecture.
