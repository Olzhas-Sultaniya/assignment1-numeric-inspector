# Assignment 1: Numeric Data Inspector (`x86-64 NASM`)

## A. Project Overview

This project implements **Assignment 1: Assembly Basics, Data Representation, and NASM Syntax** using **x86-64 NASM (Intel syntax)** in the **SASM IDE**.

The **Numeric Data Inspector** (`src/numeric_inspector.asm`) demonstrates how integers of different bit widths (`byte`, `word`, `doubleword`, `quadword`) and signedness are laid out in memory, transferred between RAM and general-purpose CPU registers, and processed using fundamental x86-64 arithmetic instructions without relying on high-level languages or external I/O libraries.

Implemented functionality:
- Declaration of initialized integers (`db`, `dw`, `dd`, `dq`) in `.data` and a compile-time constant (`MULTIPLIER equ 3`).
- Reservation of uninitialized 64-bit storage slots (`resq`) in `.bss`.
- Register loading with explicit zero-extension (`MOVZX`) for 8-bit and 16-bit values, implicit 32-to-64-bit zero-extension (`mov edx, dword [...]`), and direct 64-bit `MOV` transfers.
- Register-mediated memory-to-memory copying from `.data` variables into separate `.bss` variables.
- Core integer arithmetic (`ADD`, `SUB`, signed `IMUL`, and unsigned `DIV`) on `125` and `8`, plus signed addition (`-37 + 8 = -29`), with all outputs stored in `.bss` and verified inside the SASM/GDB debugger.

---

## B. Environment and Program Structure

### Development Environment
- **IDE:** SASM 3.16.0 (`x64` execution mode)
- **Assembler:** NASM 2.15.05 (`-f win64`, Intel syntax)
- **Linker & Debugger:** MinGW-w64 GCC (`-m64`) and GNU GDB 7.6 integrated in SASM
- **Architecture:** x86-64 (Windows 64-bit ABI, little-endian memory)

### NASM Program Sections
1. **`section .data`** — Holds initialized static variables whose initial values are embedded in the executable binary (`byte_value`, `word_value`, `dword_value`, `qword_value`, `first_number`, `second_number`, `signed_number`).
2. **`section .bss`** — Reserves uninitialized writable memory at program load time (`resq 1` allocates 8 bytes per variable without inflating the compiled object file on disk). Used here for `stored_*` copies and arithmetic results.
3. **`section .text`** — Contains executable machine instructions (`main` routine), marked read-only and executable by the OS loader.

### Program Entry Point
- `default rel` directs NASM to encode memory references using RIP-relative addressing, which is standard for 64-bit Windows (`win64`) executables.
- `global main` exports the `main` symbol so the MinGW C runtime startup code can link to and invoke it.
- `main:` defines the entry label, beginning with `push rbp` and `mov rbp, rsp` to preserve non-volatile `RBP` (Windows x64 ABI) and establish a 16-byte aligned stack frame, and ending with `xor rax, rax`, `pop rbp`, and `ret` to restore `RBP` and return exit status `0`.

### Role of CPU Registers and Memory
- **CPU Registers** (`RAX`, `RCX`, `RDX`, `R8`–`R11`, `RIP`, `RBP`, `RSP`) are ultra-fast 64-bit storage cells inside the processor core. Arithmetic and logic instructions operate directly on registers, and x86-64 cannot copy directly from one memory address to another in a single `MOV` instruction—a register must serve as the intermediate carrier.
- **Memory (RAM)** stores larger datasets (`.data` and `.bss` variables) addressed byte-by-byte. Memory accesses take significantly more cycles than register operations, so values are loaded into registers, computed, and written back to memory.

---

## C. Data Representation

### Declared Variables and Constant

| Symbol | Directive | Size (Bytes / Bits) | Initial Value (Dec) | Initial Value (Hex) | Section |
| :--- | :---: | :---: | ---: | :--- | :---: |
| `MULTIPLIER` | `equ` | 0 bytes (assembly-time) | `3` | `0x3` | Assembler symbol |
| `byte_value` | `db` | 1 byte / 8 bits | `42` | `0x2A` | `.data` |
| `word_value` | `dw` | 2 bytes / 16 bits | `4660` | `0x1234` | `.data` |
| `dword_value` | `dd` | 4 bytes / 32 bits | `305419896` | `0x12345678` | `.data` |
| `qword_value` | `dq` | 8 bytes / 64 bits | `1234605616436508552` | `0x1122334455667788` | `.data` |
| `first_number` | `dq` | 8 bytes / 64 bits | `125` | `0x000000000000007D` | `.data` |
| `second_number` | `dq` | 8 bytes / 64 bits | `8` | `0x0000000000000008` | `.data` |
| `signed_number` | `dq` | 8 bytes / 64 bits | `-37` | `0xFFFFFFFFFFFFFFDB` | `.data` |

- **Difference between `db`, `dw`, `dd`, and `dq`:** They allocate initialized storage in memory of **1 byte (8 bits)** (`db` — Define Byte), **2 bytes (16 bits)** (`dw` — Define Word), **4 bytes (32 bits)** (`dd` — Define Doubleword), and **8 bytes (64 bits)** (`dq` — Define Quadword), respectively.
- **Variable vs. Constant in NASM:** A variable (e.g., `first_number dq 125`) occupies real bytes in `.data` or `.bss`, has a runtime memory address, and can be read or modified during execution. A constant defined with `equ` (e.g., `MULTIPLIER equ 3`) is a pure assembly-time numeric symbol definition: it occupies **0 bytes** in memory, has no address, and cannot be changed at runtime.

### Binary and Hexadecimal Representations of Selected Values

| Value (Decimal) | Width | Binary Representation | Hexadecimal |
| ---: | :---: | :--- | :--- |
| `42` | 8-bit | `0010 1010` | `0x2A` |
| `125` | 8-bit / 64-bit | `0111 1101` (padded to 64 bits) | `0x7D` |
| `8` | 8-bit / 64-bit | `0000 1000` (padded to 64 bits) | `0x08` |
| `-37` | 64-bit (signed) | `1111...1111 1101 1011` | `0xFFFFFFFFFFFFFFDB` |
| `-29` | 64-bit (signed) | `1111...1111 1110 0011` | `0xFFFFFFFFFFFFFFE3` |
| `4660` | 16-bit | `0001 0010 0011 0100` | `0x1234` |
| `305419896` | 32-bit | `0001 0010 0011 0100 0101 0110 0111 1000` | `0x12345678` |
| `1234605616436508552` | 64-bit | `00010001 00100010 ... 01110111 10001000` | `0x1122334455667788` |

### Signed Integer Representation (Two's Complement)
x86-64 represents negative integers in **two's complement**, where the most significant bit (bit 63 in a quadword) acts as the sign bit (`1` = negative, `0` = non-negative) with weight $-2^{63}$. To encode $-N$ in $w$ bits, invert all bits of $+N$ (one's complement) and add `1`:

- **Encoding `-37` in 64 bits (`signed_number`):**
  1. `+37` = `0x0000000000000025` (`...0010 0101`)
  2. Invert bits: `0xFFFFFFFFFFFFFFDA` (`...1101 1010`)
  3. Add `1`: `0xFFFFFFFFFFFFFFDB` (`...1101 1011`)
- **Adding `+8` (`-37 + 8 = -29`):**
  `0xFFFFFFFFFFFFFFDB + 0x0000000000000008 = 0xFFFFFFFFFFFFFFE3`, which decodes as $-29$ (since `~0xFFFFFFFFFFFFFFE3 + 1 = 0x1C + 1 = 0x1D = 29`).

### Little-Endian Representation of `qword_value`
In x86-64 little-endian byte ordering, the **least significant byte (LSB)** is stored at the **lowest memory address**, and the **most significant byte (MSB)** is stored at the highest address. For `qword_value = 0x1122334455667788` (located at `0x403017` in the SASM build):

| Memory Offset | Address (Observed in GDB) | Stored Byte | Significance |
| :---: | :---: | :---: | :--- |
| `+0` | `0x403017` | `0x88` | Least Significant Byte (LSB) |
| `+1` | `0x403018` | `0x77` | Byte 1 |
| `+2` | `0x403019` | `0x66` | Byte 2 |
| `+3` | `0x40301A` | `0x55` | Byte 3 |
| `+4` | `0x40301B` | `0x44` | Byte 4 |
| `+5` | `0x40301C` | `0x33` | Byte 5 |
| `+6` | `0x40301D` | `0x22` | Byte 6 |
| `+7` | `0x40301E` | `0x11` | Most Significant Byte (MSB) |

### Data Representation Analysis (Questions 1–10)

1. **Difference between binary, decimal, and hexadecimal number systems:**
   - **Decimal (base 10)** uses digits `0–9` with positional weights $10^k$; it is the standard human system.
   - **Binary (base 2)** uses digits `0–1` with weights $2^k$; it directly models the two voltage states (`off`/`on`) of digital hardware.
   - **Hexadecimal (base 16)** uses digits `0–9` and `A–F` with weights $16^k$; because $16 = 2^4$, each hex digit maps cleanly to exactly 4 bits (a nibble), providing a compact, human-readable shorthand for binary bytes and 64-bit addresses.

2. **Convert `42` from decimal to binary and hexadecimal:**
   - **Binary:** $42 = 32 + 8 + 2 = 2^5 + 2^3 + 2^1 \Rightarrow$ **`0b00101010`** (`101010` in 6 bits, `00101010` as an 8-bit byte).
   - **Hexadecimal:** Splitting `0010 1010` into two 4-bit nibbles gives `0010` (`2`) and `1010` (`A`) $\Rightarrow$ **`0x2A`**.

3. **Bits in a byte, word, doubleword, and quadword:**
   - **Byte:** 8 bits (1 byte)
   - **Word:** 16 bits (2 bytes)
   - **Doubleword (dword):** 32 bits (4 bytes)
   - **Quadword (qword):** 64 bits (8 bytes)

4. **Difference between signed and unsigned integers:**
   - **Unsigned integers** use all $n$ bits for magnitude, representing $[0, 2^n - 1]$ (e.g., `0` to `255` in 8 bits).
   - **Signed integers** reserve the most significant bit as the sign indicator in two's complement, representing $[-2^{n-1}, 2^{n-1} - 1]$ (e.g., `-128` to `+127` in 8 bits). The same bit pattern (such as `0xFFFFFFFFFFFFFFE3`) means `-29` when interpreted as signed or `18446744073709551587` when interpreted as unsigned.

5. **How a negative integer is represented using two's complement:**
   To represent $-x$ in $n$ bits, take the $n$-bit binary representation of $+x$, flip every bit (`0` $\leftrightarrow$ `1`), and add `1` (discarding any carry beyond bit $n-1$). Equivalently, $-x \equiv 2^n - x \pmod{2^n}$. This allows the CPU's binary adder to perform signed and unsigned addition/subtraction with the exact same hardware circuitry.

6. **Why x86-64 uses little-endian byte ordering (with `qword_value` demonstration):**
   x86-64 inherited little-endian ordering from the Intel 8086 family for backward compatibility and hardware convenience: reading a smaller width (byte, word, dword) from the base address of a multi-byte integer accesses the same starting address without offsetting the pointer, and multi-precision arithmetic starts directly at the lowest address (LSB first). For `qword_value = 0x1122334455667788`, GDB inspection at `0x403017` confirms the bytes in ascending address order are:
   `0x88, 0x77, 0x66, 0x55, 0x44, 0x33, 0x22, 0x11`.

7. **Difference between a CPU register and a memory location:**
   A **CPU register** is a small, fixed-name storage unit inside the processor core (64 bits wide, accessed in ~1 cycle, no memory address). A **memory location** resides in RAM, has a numeric virtual address, stores large programs and data structures, and requires bus/cache transactions with higher latency.

8. **What happens when a value is loaded into a 64-bit register using `MOVZX`:**
   `MOVZX` (Move with Zero-Extension) copies a smaller source operand (8-bit or 16-bit) into the lowest bits of a wider destination register and sets all remaining upper bits of the destination to `0`. For example, `movzx rax, byte [byte_value]` places `0x2A` into `AL` and clears bits `8..63` of `RAX`, producing `0x000000000000002A` regardless of any previous garbage in `RAX`.

9. **Difference between `MOV` and `MOVZX`:**
   - `MOV` requires the source and destination to have the **same operand size** (`8->8`, `16->16`, `32->32`, `64->64`). Writing to an 8-bit (`AL`) or 16-bit (`AX`) sub-register leaves the upper bits of `RAX` untouched, while writing to a 32-bit register (`EDX`) implicitly zeroes bits `32..63` of the 64-bit register (`RDX`).
   - `MOVZX` explicitly bridges **different operand sizes** (`r/m8` or `r/m16` into `r16`/`r32`/`r64`) and zeroes all upper bits of the destination. (Note: x86-64 has no `movzx r64, dword [mem]` instruction because `mov r32, dword [mem]` already zero-extends to 64 bits.)

10. **Role of the instruction pointer and general-purpose registers in program execution:**
    - **Instruction Pointer (`RIP`):** Holds the memory address of the next instruction to fetch and execute. During each fetch-decode-execute cycle, the CPU reads the instruction at `RIP`, advances `RIP` past it, and updates `RIP` on jumps/calls/returns.
    - **General-Purpose Registers (`RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI`, `RBP`, `RSP`, `R8`–`R15`):** Hold operands, intermediate arithmetic results, memory pointers, and ABI return/stack state (`RAX` for return values and `DIV` dividend/quotient; `RDX` for `DIV` upper dividend/remainder; `RBP`/`RSP` for stack management).

---

## D. Implementation and Results

### Data Transfer Instructions
- **`movzx rax, byte [byte_value]`** and **`movzx rcx, word [word_value]`** load 8-bit and 16-bit `.data` values into 64-bit registers while clearing upper bits to avoid stale data.
- **`mov edx, dword [dword_value]`** loads the 32-bit value `0x12345678` into `EDX`, which in x86-64 automatically zero-extends bits `32–63` of `RDX`.
- **`mov r8, qword [qword_value]`**, **`mov r9, qword [first_number]`**, and **`mov r10, qword [second_number]`** load full 64-bit values using memory operands (`[label]`) into register operands.
- **`mov qword [stored_*], reg`** stores each loaded register value into its dedicated 64-bit `.bss` variable, demonstrating that registers act as the bridge between separate memory locations.

### Arithmetic Instructions
- **`ADD` (`add rax, r10`)**: Computes `125 + 8 = 133` (`0x85`) and stores the result in `sum_result`.
- **`SUB` (`sub rax, r10`)**: Computes `125 - 8 = 117` (`0x75`) and stores the result in `diff_result`.
- **`IMUL` (`imul rax, r10`)**: Computes `125 * 8 = 1000` (`0x3E8`) using two-operand `IMUL` and stores it in `prod_result`.
- **`DIV` (`xor rdx, rdx` + `div r10`)**: Prepares the 128-bit unsigned dividend `RDX:RAX` (`RDX = 0`, `RAX = 125`), divides by `R10 = 8`, and stores quotient `RAX = 15` in `quot_result` and remainder `RDX = 5` in `rem_result`.
- **Signed `ADD` (`mov r11, qword [signed_number]` + `add r11, r10`)**: Adds `8` to `-37` (`0xFFFFFFFFFFFFFFDB`), producing `-29` (`0xFFFFFFFFFFFFFFE3`) in `R11` and storing it in `signed_result`.

### Expected vs. Actual Results

| Category | Variable / Symbol | Operation | Expected Result | Actual Result (SASM / GDB) | Hex Representation | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| Data Copy | `stored_byte` | `MOVZX` + `MOV` | `42` | `42` | `0x000000000000002a` | Pass |
| Data Copy | `stored_word` | `MOVZX` + `MOV` | `4660` | `4660` | `0x0000000000001234` | Pass |
| Data Copy | `stored_dword` | `MOV` (32-bit zero-ext) | `305419896` | `305419896` | `0x0000000012345678` | Pass |
| Data Copy | `stored_qword` | `MOV` (64-bit) | `1234605616436508552` | `1234605616436508552` | `0x1122334455667788` | Pass |
| Data Copy | `stored_first` | `MOV` (64-bit) | `125` | `125` | `0x000000000000007d` | Pass |
| Data Copy | `stored_second` | `MOV` (64-bit) | `8` | `8` | `0x0000000000000008` | Pass |
| Addition | `sum_result` | `125 + 8` (`ADD`) | `133` | `133` | `0x0000000000000085` | Pass |
| Subtraction | `diff_result` | `125 - 8` (`SUB`) | `117` | `117` | `0x0000000000000075` | Pass |
| Multiplication | `prod_result` | `125 * 8` (`IMUL`) | `1000` | `1000` | `0x00000000000003e8` | Pass |
| Unsigned Div | `quot_result` | `125 / 8` (`DIV` quotient) | `15` | `15` | `0x000000000000000f` | Pass |
| Unsigned Div | `rem_result` | `125 % 8` (`DIV` remainder) | `5` | `5` | `0x0000000000000005` | Pass |
| Signed Add | `signed_result` | `-37 + 8` (`ADD`) | `-29` | `-29` | `0xffffffffffffffe3` | Pass |

### SASM Verification Screenshots

1. **Build and Successful Execution in SASM (`F9`)**
   ![SASM Build and Run](docs/screenshots/01_sasm_build_run.png)

2. **Registers After Part B Task 1 (Data Loads into `RAX`, `RCX`, `RDX`, `R8`, `R9`, `R10`)**
   ![SASM Registers After Data Loads](docs/screenshots/02_sasm_registers_transfer.png)

3. **Registers After Part C Arithmetic Operations (`RAX = 15`, `RDX = 5`, `R11 = -29 / 0xffffffffffffffe3`)**
   ![SASM Registers After Arithmetic](docs/screenshots/03_sasm_registers_arithmetic.png)

4. **Memory Watch Table and GDB Byte/Quadword Inspection (`.bss` Results & Little-Endian `qword_value`)**
   ![SASM Memory and Little-Endian Inspection](docs/screenshots/04_sasm_memory_inspection.png)

---

## E. Instructions to Assemble and Run

1. Open **SASM IDE**.
2. Go to **Settings -> Build** (`Настройки -> Построение`) and verify:
   - **Mode:** `x64`
   - **Assembler:** `NASM`
3. Open `src/numeric_inspector.asm` (**File -> Open**).
4. Press **`Ctrl+F9`** to build, or **`F9`** to build and execute (`Программа построена успешно`, `Программа выполнена успешно`).
5. To inspect registers and memory:
   - Start the debugger with **`F5`** (`Отладка`).
   - Enable **Show Registers** (**`Ctrl+R`**) and **Show Memory** (**`Ctrl+M`**) from the **Debug** menu.
   - Step through instructions with **`F10`** (`Шаг без захода`) to watch register values update before and after each arithmetic instruction.
   - Use the **GDB Command** input bar at the bottom (with **Print**/`Вывести` unchecked for raw `x` commands) to inspect memory bytes directly, e.g. `x/8xb &qword_value` and `x/6gd &sum_result`.

---

## F. Reflection

Implementing the Numeric Data Inspector in x86-64 NASM made the boundary between CPU registers, memory sections, and machine instructions concrete rather than abstract. Every operation had to explicitly specify data widths and move operands through registers, because x86-64 does not allow direct memory-to-memory transfers and treats memory purely as raw bytes unless an instruction imposes signed or unsigned semantics. Stepping through `numeric_inspector.asm` in SASM's debugger also showed directly how little-endian storage works in RAM and how a single 64-bit pattern like `0xFFFFFFFFFFFFFFE3` represents `-29` in two's complement.

Two practical challenges stood out during implementation and debugging. First, x86-64 has no `MOVZX` form from a 32-bit memory operand to a 64-bit register, because writing to a 32-bit register like `EDX` automatically zero-extends the upper 32 bits of `RDX`; second, forgetting to zero `RDX` (`xor rdx, rdx`) before unsigned `DIV` would corrupt the 128-bit `RDX:RAX` dividend with stale bits from earlier operations. Unlike high-level languages where types, temporary storage, and multi-step expressions are managed automatically by a compiler, assembly programming requires deliberate register allocation, manual width control, and careful verification of processor state at each instruction.
