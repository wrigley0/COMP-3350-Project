# COMP 3550 Group Project: Whack-A-Mole Game (MIPS Assembly)

## Project Overview

This project is a Whack-A-Mole game developed in MIPS Assembly using the MARS 4.5 simulator. The game features a graphical 3×3 playing board where a mole randomly appears in one of nine holes. The player’s objective is to hit as many moles as possible before time runs out.

The game uses MARS system calls for timing and random number generation, memory-mapped I/O for keyboard input, and the Bitmap Display tool to render the game board and graphics.

## Features

**Random Mole Placement:** A mole randomly appears in one of nine positions on the 3×3 board.
**30-Second Timer:** Players have 30 seconds to achieve the highest score possible.
**Keyboard Controls:** Use the number keys 1–9 to select a hole.
**Input Time Limit:** Players have 1.5, 2.5, or 3.5 seconds to respond to each mole.
**Scoring System:** Earn one point for every successful hit.
**Graphical Display:** Uses MARS Bitmap Display to render the board, mole, hammer, and game-over screen.
**Game-Over Screen:** Displays the final score when the game ends.
**Game Difficulty Levels:** Easy, medium, and hard that changes the delay of mole disappearance

## Requirements
**MARS 4.5 MIPS Simulator**
**Java Runtime Environment**
**MARS Bitmap Display tool**
**MARS Keyboard and Display MMIO Simulator**

## Setup Instructions

1. Download and Open MARS
    * Download MARS 4.5.
    * Open the MARS simulator.
2. Open the Project
    * Open the WhackAMole.asm source file in MARS.
    * Alternatively, open the project file and paste the assembly code into a new MARS editor window.
3. Configure the Bitmap Display
    * Open Tools → Bitmap Display.
    * Configure the display using these settings:
        * Unit Width: 8
        * Unit Height: 8
        * Display Width: 512
        * Display Height: 512
        * Base Address: 0x10010000 (Static Data)
    * Connect the Bitmap Display to MARS.
4. Configure Keyboard Input
    * Open Tools → Keyboard and Display MMIO Simulator.
    * Connect the simulator to MARS so the game can receive keyboard input.
5. Assemble and Run
    * Click Assemble to compile the MIPS assembly program.
    * Click Run to start the game.
    * Make sure both display tools are connected before playing.

## How to Play

1. Select the difficulty level by following the instruction on the console and typing one of the numbers on to the console.
2. The game begins with a 30-second countdown.
3. A mole randomly appears in one of the nine holes.
4. Press the corresponding number key (1–9) to hit the mole.
5. Each successful hit increases your score by one point. Unsuccessful hit decreases your score by one point.
6. You have 1.5, 2.5, or 3.5 seconds to respond before the opportunity to hit the mole expires.
7. Continue hitting moles until the 30-second timer expires.
8. The game displays the Game Over screen and your final score.

## Technologies Used

* MIPS Assembly Language
* MARS 4.5 Simulator
* Bitmap Display
* Memory-Mapped Keyboard I/O
* MARS System Calls
