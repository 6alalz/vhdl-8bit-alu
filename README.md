# 8-bit ALU in VHDL

An 8-bit Arithmetic Logic Unit (ALU) written in VHDL in two styles — **behavioral** and **structural** — together with a self-checking testbench that verifies both designs against an independent reference model over 4,608 test vectors. Built as a Digital System Design course study case (CCCN413).

## Features

- 16 operations: 8 arithmetic and 8 logic, selected by a 4-bit opcode
- Two independent implementations with identical ports:
  - **Behavioral:** a single process with a `case` statement
  - **Structural:** logic unit + arithmetic unit + 2-to-1 mux, connected with `port map`
- Self-checking testbench:
  - **Part 1:** directed test (`a = 5A`, `b = 0F`, `cin = 1`) over all opcodes, printed to the log
  - **Part 2:** 16 opcodes × 12 values of `a` × 12 values of `b` × 2 values of `cin` = **4,608 cases**, including edge values (`00`, `01`, `7F`, `80`, `FE`, `FF`) for overflow and underflow
- 8-bit wrap-around arithmetic (no carry out): `FF + 1 = 00`, `00 - 1 = FF`

## Architecture

```
              +------------+
  A(7:0) ---->|            |  x_logic
  B(7:0) ---->| Logic Unit |----------+
       +----->|            |          |     +-----+
       |      +------------+          +---->| i1  |
       |                                    | MUX |----> Y(7:0)
       |      +------------+          +---->| i0  |
       +----->|            |  x_arith |     +--+--+
  cin ------->| Arithmetic |----------+        |
       +----->|    Unit    |                   |
       |      +------------+                   |
 Opcode(2:0)                             Opcode(3)
```

`Opcode(3)` selects the unit (`0` = arithmetic, `1` = logic); `Opcode(2:0)` selects the operation within that unit.

### Ports

| Port | Direction | Width | Description |
|---|---|---|---|
| `a` | in | 8 | Operand A |
| `b` | in | 8 | Operand B |
| `cin` | in | 1 | Carry input (used only by opcode `0111`) |
| `opcode` | in | 4 | Operation select |
| `y` | out | 8 | Result |

### Operations

| Opcode | Operation | Function | Unit |
|---|---|---|---|
| `0000` | `y <= a` | Transfer a | Arithmetic |
| `0001` | `y <= a + 1` | Increment a | Arithmetic |
| `0010` | `y <= a - 1` | Decrement a | Arithmetic |
| `0011` | `y <= b` | Transfer b | Arithmetic |
| `0100` | `y <= b + 1` | Increment b | Arithmetic |
| `0101` | `y <= b - 1` | Decrement b | Arithmetic |
| `0110` | `y <= a + b` | Add | Arithmetic |
| `0111` | `y <= a + b + cin` | Add with carry | Arithmetic |
| `1000` | `y <= not a` | Complement a | Logic |
| `1001` | `y <= not b` | Complement b | Logic |
| `1010` | `y <= a and b` | AND | Logic |
| `1011` | `y <= a or b` | OR | Logic |
| `1100` | `y <= a nand b` | NAND | Logic |
| `1101` | `y <= a nor b` | NOR | Logic |
| `1110` | `y <= a xor b` | XOR | Logic |
| `1111` | `y <= a xnor b` | XNOR | Logic |

## Tech Stack

- VHDL (IEEE `std_logic_1164`, `numeric_std`)
- [GHDL](https://github.com/ghdl/ghdl) for simulation (tested with GHDL 5.1.1)
- GTKWave or EPWave for viewing waveforms (optional)

## Getting Started

### Option 1: GHDL (local)

Install GHDL, then from the project root:

```bash
make            # analyze, elaborate and run the testbench
make wave       # also dump alu.vcd for GTKWave
make clean
```

Or without `make`:

```bash
ghdl -a --std=08 src/alu_behavioral.vhd src/alu_structural.vhd tb/tb_alu.vhd
ghdl -e --std=08 tb_alu
ghdl -r --std=08 tb_alu
```

### Option 2: EDA Playground (online, no install)

1. Paste `tb/tb_alu.vhd` into **testbench.vhd**
2. Paste `src/alu_behavioral.vhd` followed by `src/alu_structural.vhd` into **design.vhd**
3. Set **Testbench + Design** to `VHDL`, **Tools & Simulators** to `GHDL`, and **Top entity** to `tb_alu`
4. Optionally tick **Open EPWave after run** (leave *Run Options* empty — the VCD option is added automatically)
5. Click **Run**

### Expected output

Directed test (`a = 5A`, `b = 0F`, `cin = 1`):

| Opcode | Op | Result |
|---|---|---|
| `0000` | a | `5A` |
| `0001` | a+1 | `5B` |
| `0010` | a-1 | `59` |
| `0011` | b | `0F` |
| `0100` | b+1 | `10` |
| `0101` | b-1 | `0E` |
| `0110` | a+b | `69` |
| `0111` | a+b+cin | `6A` |
| `1000` | NOT a | `A5` |
| `1001` | NOT b | `F0` |
| `1010` | AND | `0A` |
| `1011` | OR | `5F` |
| `1100` | NAND | `F5` |
| `1101` | NOR | `A0` |
| `1110` | XOR | `55` |
| `1111` | XNOR | `AA` |

The log should end with:

```
===== Full check finished : 4608 test vectors, 0 errors =====
ALL TESTS PASSED - behavioral and structural ALU are correct
```

## Environment Variables

None. This is a pure HDL project with no configuration, credentials, or external services.

## Project Structure

```
vhdl-8bit-alu/
├── src/
│   ├── alu_behavioral.vhd   # Behavioral ALU (single process + case)
│   └── alu_structural.vhd   # logic_unit, arith_unit, mux2to1 and structural top level
├── tb/
│   └── tb_alu.vhd           # Self-checking testbench for both designs
├── Makefile                 # GHDL build / run targets
├── .gitignore
├── LICENSE
└── README.md
```

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.
