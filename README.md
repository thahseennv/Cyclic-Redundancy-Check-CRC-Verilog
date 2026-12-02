# Cyclic-Redundancy-Check-CRC-

# CRC-8 Serial Generator and Checker (Verilog)

A bit-serial **CRC-8** generator and checker written in Verilog HDL and verified with a self-checking testbench in Icarus Verilog and GTKWave.

Group project for **ECE419 – Digital VLSI Design** (CA2), Lovely Professional University.

## What is CRC?

A Cyclic Redundancy Check is an error-detection technique used in UART/Modbus links, Ethernet, USB, SMBus/I²C and storage systems.

- The **sender** divides the message by a fixed generator polynomial using XOR (modulo-2) division. The remainder is the CRC, and it is sent after the message.
- The **receiver** divides message + CRC by the same polynomial. A remainder of `00` means no error was detected. Any other value means the data was corrupted.

## Configuration

| Parameter | Value |
|---|---|
| Polynomial | x⁸ + x² + x + 1 |
| Generator (full / short form) | `100000111` / `0x07` |
| CRC width | 8 bits |
| Initial value | `0x00` |
| Bit order | MSB first |
| Input / output reflection | None |
| Final XOR | None |
| Reset | Active-high, asynchronous |

## How it works

The design is an 8-bit **Linear Feedback Shift Register (LFSR)**: 8 flip-flops with XOR taps at bit positions 0, 1 and 2. One message bit enters per clock.

On every clock:

1. `fb = data_in ^ crc_out[7]`
2. Shift `crc_out` left by one.
3. If `fb = 1`, XOR the register with `0x07`.

```verilog
crc_out <= {crc_out[6:0], 1'b0} ^ (fb ? 8'h07 : 8'h00);
```

After the last message bit, `crc_out` holds the CRC. The same hardware acts as the checker: feeding message + CRC leaves `00` for good data.

### Block diagram

```mermaid
flowchart LR
    subgraph TB["Testbench (sender and receiver)"]
        direction TB
        MSG["Message bytes<br/>(MSB first)"]
        CLKGEN["Clock generator"]
        CTRL["reset / enable control"]
        CHK["Result checker<br/>(PASS / FAIL)"]
    end

    subgraph DUT["crc8 module (CRC-8, poly 0x07)"]
        direction TB
        FB["Feedback XOR<br/>fb = data_in ^ crc_out[7]"]
        REG["8-bit shift register<br/>with XOR taps"]
        FB --> REG
        REG -->|"crc_out[7]"| FB
    end

    MSG -->|"data_in (1 bit per clock)"| FB
    CLKGEN -->|clk| REG
    CTRL -->|"reset, enable"| REG
    REG -->|"crc_out[7:0]"| CHK
    CHK --> OUT["Console log + GTKWave waveform"]
```

### Inside the register

```mermaid
flowchart LR
    DIN["data_in"] --> FBX(("XOR<br/>fb"))
    B7["bit 7"] -->|"crc_out[7]"| FBX
    FBX -->|fb| B0["bit 0"]
    FBX -->|fb| X1(("XOR"))
    FBX -->|fb| X2(("XOR"))
    B0 --> X1 --> B1["bit 1"]
    B1 --> X2 --> B2["bit 2"]
    B2 --> B3["bit 3"] --> B4["bit 4"] --> B5["bit 5"] --> B6["bit 6"] --> B7
```

## Module interface

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | Clock, data is captured on the rising edge |
| `reset` | input | 1 | Asynchronous reset, clears `crc_out` to `00` |
| `enable` | input | 1 | Register updates only when high |
| `data_in` | input | 1 | Serial message bit, MSB first |
| `crc_out` | output | 8 | Running remainder, equal to the CRC after the last bit |

## Verification

The testbench (`tb/crc8_tb.v`) feeds bytes one bit per clock using a `send_byte` task and prints PASS or FAIL with a `check` task.

| Test | Input | Expected `crc_out` | Meaning |
|---|---|---|---|
| 1 | `01` | `07` | CRC generation |
| 2 | `01`, then `07` (no reset) | `00` | Receiver check passes |
| 3 | ASCII "123456789" | `F4` | Standard CRC-8 check value |
| 4 | `01`, then wrong CRC `06` | non-zero | Error is detected |

Expected values come from hand calculation and the published CRC-8 check value, not from the design's own output.

### Example output

```
PASS: crc_out = 07
PASS: crc_out = 00
PASS: crc_out = f4
PASS: error detected, crc_out = 07
```

![Waveform](docs/waveform.png)

## Running it

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and [GTKWave](https://gtkwave.sourceforge.net/).

```bash
iverilog -o sim src/crc8.v tb/crc8_tb.v
vvp sim
gtkwave wave.vcd
```

## Repository structure

```
.
├── src/crc8.v        CRC-8 generator / checker
├── tb/crc8_tb.v      Self-checking testbench
├── docs/waveform.png GTKWave screenshot
└── README.md
```

## Limitations and possible extensions

- CRC detects errors but cannot correct them or say which bit is wrong.
- CRC-8 detects all single-bit errors and all burst errors up to 8 bits. A rare error pattern that divides evenly by the polynomial can go undetected.
- Possible extensions: a parallel version (8 bits per clock), CRC-16 / CRC-32, and a transmitter block that appends the CRC to the message automatically.

## Team

Group project by:

- Thahseen NV
- Pushpender Singh
- Rachabathuni Hema Venkata Naga Sai Ganesh
- Siraparapu Sai Durga Avinash
