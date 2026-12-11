# Side-Channel-Aware-Masked-AES-256-Cryptographic-Datapath

## Overview

A hardware implementation of the AES-256 encryption algorithm using Verilog HDL, with UART communication support and an ASIC implementation flow targeting the SKY130 PDK.

## Features

- AES-256 encryption.
- 128-bit plaintext input.
- 256-bit encryption key.
- 128-bit ciphertext output.
- 14 encryption rounds.
- AES key expansion.
- UART-based input/output interface.
- Modular RTL architecture.

## Architecture

The design contains:

- AES Controller
- AES S-Box
- SubBytes
- ShiftRows
- MixColumns
- AddRoundKey
- Key Expansion
- UART Transmitter
- UART Receiver

## Verification

Individual RTL modules and the integrated AES-256 design have been tested using Verilog testbenches.

UART-based AES encryption has also been simulated.

## ASIC Implementation

- Flow: OpenLane 2
- PDK: SKY130A
- Standard Cell Library: sky130_fd_sc_hd
- Clock Period: 20 ns
- Core Utilization: 30%

## Repository Structure

```text
AES-256-Hardware-Accelerator/
├── rtl/
├── tb/
├── asic/
│   └── aes256_core/
│       ├── src/
│       └── config.json
├── reports/
│   ├── synthesis/
│   ├── timing/
│   └── physical_design/
└── README.md
```

## Tools

- Verilog HDL
- Icarus Verilog
- GTKWave
- Yosys
- OpenROAD
- OpenLane 2
- SKY130 PDK

## Author

Kavisudhan

