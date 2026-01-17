# x86 Assembly: VGA Graphics & Arithmetic Visualization

This repository contains two low-level projects written in **x86 Assembly**, developed during my Computer Engineering studies at Bar-Ilan University. The projects focus on direct hardware interaction and memory manipulation without relying on high-level libraries.

### Projects Overview

**1. Shape Displays (draw.asm)**
This program demonstrates **Direct Memory Access (DMA)** by writing directly to the VGA text-mode buffer at segment **0xB800**.
* **Functionality**: Displays various geometric shapes like a square, rhombus, and lines by calculating memory offsets and manipulating attribute bytes for colors.
* **Key Concept**: Manual control of the 80x25 text display buffer to create visual patterns.

**![Shape Display Output](draw.png)**

**2. ID Digit Summation (printid.asm)**
A visualization of digit-wise arithmetic using assembly-level logic.
* **Functionality**: Accepts two student ID numbers, performs column-based addition, and displays the result.
* **Carry Logic**: Includes custom logic to handle arithmetic carries when the sum of two digits exceeds 9.
* **Visuals**: Uses a color look-up table to print each result digit in a unique color directly to the screen buffer.

**![ID Summation Output](printid.png)**

---

### Technical Details

* **Language**: x86 Assembly (MASM).
* **Target Environment**: DOSBox / FreeDOS.
* **Memory Segment**: 0xB800 (VGA Text Mode).

### How to Build and Run
To assemble and link the source files in a DOS environment, use the Macro Assembler (ML):

1. **Assemble and Link**:
   Run the command: `ml /Zm draw.asm` or `ml /Zm printid.asm`
2. **Execute**:
   Run the generated file: `draw.exe` or `printid.exe`
