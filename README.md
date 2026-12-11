# Assignment 1: Assembly Basics, Data Representation, and NASM Syntax

## A. Project Overview
This repository contains my solution for Assignment 1, where I built a small x86-64 assembly program called **Numeric Data Inspector** (`numeric_inspector.asm`). The main goal of this task is to understand how different integer sizes are stored in memory, how values move between RAM and CPU registers, and how basic math operations work at a low level without high-level abstractions.

In this program, I declared variables of 1, 2, 4, and 8 bytes, loaded them into 64-bit registers using `MOV` and `MOVZX`, saved copies into `.bss` memory, and performed addition, subtraction, multiplication, unsigned division, and signed addition.

---

## B. Environment and Program Structure
* **IDE:** SASM (SimpleASM)
* **Assembler:** NASM (Netwide Assembler)
* **Architecture & Syntax:** x86-64, Intel syntax
* **Editor & Git:** VS Code, Git, GitHub

### Main NASM Sections
* `section .data`: Used for variables that already have initial values before the program runs, as well as compile-time constants.
* `section .bss`: Used to reserve empty memory space for results computed while the program is running. It helps keep the compiled file small because uninitialized data is not stored directly inside the executable.
* `section .text`: Holds the actual assembly instructions that the CPU executes.

### Program Entry Point and Registers vs. Memory
* **Entry Point (`global main` and `main:`):** `global main` makes the `main` label visible to the linker so it knows where the program starts, and `main:` marks the first instruction to run.
* **Registers vs. Memory:** CPU registers (`RAX`, `RBX`, `RDX`, `RDI`, `RSI`, `R8`, `R9`) are tiny, super-fast storage spots inside the processor itself. RAM (`.data` and `.bss`) holds much more data at memory addresses, so we first have to load values from memory into registers before doing any arithmetic.

---

## C. Data Representation

### Declared Variables and Constant
| Name | Directive | Size in Bytes | Initial Value | Notes |
| :--- | :---: | :---: | :---: | :--- |
| `byte_value` | `db` | 1 byte | `0x2A` (42) | 8-bit integer |
| `word_value` | `dw` | 2 bytes | `0x1234` (4660) | 16-bit integer |
| `dword_value` | `dd` | 4 bytes | `0x12345678` | 32-bit integer |
| `qword_value` | `dq` | 8 bytes | `0x1122334455667788` | 64-bit integer |
| `first_number` | `dq` | 8 bytes | `125` | First operand |
| `second_number` | `dq` | 8 bytes | `8` | Second operand |
| `signed_number` | `dq` | 8 bytes | `-37` | Negative 64-bit integer |
| `MULTIPLIER` | `equ` | 0 bytes | `3` | Constant (replaced at assembly time) |

* **Difference between `db`, `dw`, `dd`, and `dq`:** Each directive reserves a different amount of memory: `db` (Define Byte) = 1 byte (8 bits), `dw` (Define Word) = 2 bytes (16 bits), `dd` (Define Doubleword) = 4 bytes (32 bits), and `dq` (Define Quadword) = 8 bytes (64 bits).
* **Difference between a variable and a constant:** A variable (`.data` or `.bss`) gets an actual address in RAM and its value can change during execution. A constant created with `equ` takes no memory at all—NASM simply replaces the name `MULTIPLIER` with `3` when assembling the code.

### Binary and Hexadecimal Values
* `42` (decimal) = `00101010` (binary) = `0x2A` (hex)
* `125` (decimal) = `01111101` (binary) = `0x7D` (hex)
* `8` (decimal) = `00001000` (binary) = `0x08` (hex)

### Signed Integer Representation (Two's Complement)
Computers store negative integers using **two's complement**, where the leftmost bit indicates the sign (`1` means negative). To get `-37` in 64 bits:
1. Write `+37` in 64-bit binary: `00000000 ... 00100101` (`0x0000000000000025`)
2. Flip every bit (`0` to `1`, `1` to `0`): `11111111 ... 11011010` (`0xFFFFFFFFFFFFFFDA`)
3. Add `1`: `0xFFFFFFFFFFFFFFDB` (`-37` in decimal)

### Little-Endian Representation of `qword_value`
x86-64 processors use **little-endian** order, which means the least significant byte (the rightmost byte) is stored at the lowest memory address first. For `qword_value = 0x1122334455667788`, the 8 bytes sit in memory in reverse byte order:

| Offset | `+0` | `+1` | `+2` | `+3` | `+4` | `+5` | `+6` | `+7` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Byte in Memory** | `88` | `77` | `66` | `55` | `44` | `33` | `22` | `11` |

---

## D. Implementation and Results

### Data Transfer & Arithmetic Instructions
* **`MOV` and `MOVZX`:** `MOV` copies data when both operands are the same size (for example, moving an 8-byte `qword` into `RSI`). When loading `byte_value` (1 byte) or `word_value` (2 bytes) into a 64-bit register, I used `MOVZX` (Move with Zero-Extend) so that the remaining upper bits of the 64-bit register are cleared to `0` instead of keeping old garbage data.
* **`ADD`, `SUB`, `IMUL`, `DIV`:**
  * `ADD` and `SUB` add and subtract values in 64-bit registers (`125 + 8 = 133`, `125 - 8 = 117`).
  * `IMUL` multiplies `125` by `8` to get `1000`.
  * `DIV` divides the 128-bit pair `RDX:RAX` by `R9` (`8`). Before dividing, I cleared `RDX` with `xor rdx, rdx` so there wouldn't be leftover bits causing a wrong result or overflow. After `DIV`, `RAX` holds the quotient (`15`) and `RDX` holds the remainder (`5`).
  * For the signed calculation, I loaded `-37` into `RAX` and added `8`, giving `-29` (`0xFFFFFFFFFFFFFFE3` in hex).

### Expected vs. Actual Results
| Operation | Calculation | Expected | Actual (SASM) | `.bss` Variable |
| :--- | :--- | :---: | :---: | :--- |
| Zero-extend byte | `byte_value` | `0x2A` (42) | `0x2A` (42) | `saved_byte` |
| Zero-extend word | `word_value` | `0x1234` (4660) | `0x1234` (4660) | `saved_word` |
| Load doubleword | `dword_value` | `0x12345678` | `0x12345678` | `saved_dword` |
| Load quadword | `qword_value` | `0x1122334455667788` | `0x1122334455667788` | `saved_qword` |
| Addition | `125 + 8` | `133` | `133` | `sum_result` |
| Subtraction | `125 - 8` | `117` | `117` | `sub_result` |
| Multiplication | `125 * 8` | `1000` | `1000` | `mul_result` |
| Unsigned Division (Quotient) | `125 / 8` | `15` | `15` | `div_quotient` |
| Unsigned Division (Remainder) | `125 % 8` | `5` | `5` | `div_remainder` |
| Signed Addition | `-37 + 8` | `-29` | `-29` | `signed_result` |

### SASM Verification Screenshots
*(Replace these links with your actual screenshot filenames inside `docs/screenshots/`)*
* ![SASM Registers](docs/screenshots/registers.jpeg)
* ![SASM Memory Watch](docs/screenshots/memory.jpeg)

---

## E. Instructions to Assemble and Run
1. Open **SASM IDE**.
2. Go to **Settings -> Build** and set:
   * **Assembler:** `NASM`
   * **Mode:** `x86-64`
3. Open `src/numeric_inspector.asm`.
4. Click **Build and Run** (`F9`) to check that there are no assembly errors.
5. Click **Debug** (`F5`), step through the code with `F10`, and open the **Registers** and **Memory** windows in SASM to verify all values.

---

## F. Reflection
Since this is my first time writing x86-64 assembly from scratch, working on this assignment helped me see what actually happens inside the processor when a program runs. I learned how instructions move bytes between RAM and registers, why operand sizes must match, and how negative numbers look in hexadecimal using two's complement.

The trickiest part for me at first was understanding how `DIV` uses both `RDX` and `RAX` together, and remembering to zero out `RDX` before dividing, as well as checking byte order in memory because of little-endian storage. Compared to Python or C++, where variables and math take one line of code, assembly requires you to manage every register and memory location manually, which takes more effort but makes everything transparent.

---

## G. Data Representation Analysis Questions

1. **Difference between binary, decimal, and hexadecimal number systems:**
   * **Decimal (base-10)** uses digits `0–9` and is what people use in everyday life.
   * **Binary (base-2)** uses only `0` and `1`, representing the off/on electrical states inside computer hardware.
   * **Hexadecimal (base-16)** uses `0–9` and `A–F`. Since one hex digit equals 4 binary bits, it makes long binary numbers and memory addresses much shorter and easier to read.

2. **Convert `42` from decimal to binary and hexadecimal:**
   * **Binary:** `42 = 32 + 8 + 2 = 00101010₂`
   * **Hexadecimal:** `0010` is `2` and `1010` is `A`, so `42₁₀ = 0x2A`

3. **Number of bits in a byte, word, doubleword, and quadword:**
   * **Byte:** 8 bits
   * **Word:** 16 bits
   * **Doubleword (dword):** 32 bits
   * **Quadword (qword):** 64 bits

4. **Difference between signed and unsigned integers:**
   * **Unsigned integers** can only be zero or positive (`0` to $2^n - 1$), because all bits represent the magnitude of the number.
   * **Signed integers** can be negative, zero, or positive ($-2^{n-1}$ to $2^{n-1} - 1$), using the most significant bit to represent the sign.

5. **How a negative integer is represented using two's complement:**
   * You take the binary form of the positive number, invert every bit (`0` becomes `1` and `1` becomes `0`), and then add `1` to the result. This lets the CPU add positive and negative numbers using the same hardware logic.

6. **Why x86-64 uses little-endian byte ordering (with `qword_value`):**
   * Little-endian puts the least significant byte at the lowest memory address. This is useful because the CPU can read the same variable as an 8-bit, 16-bit, 32-bit, or 64-bit number starting from the exact same memory address without shifting pointers, and it makes multi-byte addition simpler.
   * For `qword_value = 0x1122334455667788`, the bytes in memory from lowest address to highest address are: `88 77 66 55 44 33 22 11`.

7. **Difference between a CPU register and a memory location:**
   * A **CPU register** is built directly inside the processor chip, has a fixed name like `RAX`, and is accessed almost instantaneously. A **memory location** is in RAM outside the CPU core, is accessed using a numeric address, holds much more data, and is slower to read/write than a register.

8. **What happens when a value is loaded into a 64-bit register using `MOVZX`:**
   * `MOVZX` copies the smaller 8-bit or 16-bit value into the lower bits of the 64-bit register and fills all remaining upper bits with `0`s.

9. **Difference between `MOV` and `MOVZX`:**
   * `MOV` copies data between operands of the same size and does not clear the upper bits if you only write to a smaller part of a register (like `AL` or `AX`). `MOVZX` specifically copies a smaller source into a larger destination register and pads the upper bits with zeros.

10. **Role of the instruction pointer and general-purpose registers in program execution:**
    * The **Instruction Pointer (`RIP`)** keeps track of the memory address of the next instruction the CPU is going to execute.
    * **General-Purpose Registers (`RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI`, `R8–R15`)** hold temporary data, memory addresses, counters, and intermediate math results while instructions run.