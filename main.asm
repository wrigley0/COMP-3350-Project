.data
bitmap: .space 16384

black: .word 0x00000000
hole:  .word 0x00D3D3D3     # Grey
mole:  .word 0x00FF0000     # Red
hammer: .word 0x000080FF    # Blue
score: .word 0

# Game Over Colors
red:    .word 0x00FF0000     # Red lettering (GAME)

white:  .word 0x00FFFFFF     # White lettering (OVER)

yellow: .word 0x00FFFF00     # Yellow lettering (SCORE)

blue:   .word 0x000000FF     # Blue lettering (additional text)

score_label: .asciiz "Current score: "
score_nextline: .asciiz "\n"

game_over_label: .asciiz "GAME OVER\n"
game_over_score: .asciiz "Final Score: "
game_replay_label: .asciiz "\nPress R to play again or Q to quit.\n"

select_difficulty_label: .asciiz "Select difficulty:\n- Easy = Enter E\n- Medium = Enter M\n- Hard = Enter H\n"

signal_label: .asciiz "\nPress s to start\n"

#===============================================
# Don't change these registers
#===============================================
# $s1 = starting time
# $s4 = mole position (1-9)
# $s5 = converted user input
# $s6 = time limit
#===============================================

# LETTERS FOR GAMEOVER
# Letter G
letter_G:
    .word 30, 16, 16, 23, 17, 17, 30

# Letter A
letter_A:
    .word 14, 17, 17, 31, 17, 17, 17

# Letter M
letter_M:
    .word 17, 27, 21, 21, 17, 17, 17

# Letter E
letter_E:
    .word 31, 16, 16, 30, 16, 16, 31

# Letter O
letter_O:
    .word 14, 17, 17, 17, 17, 17, 14

# Letter V
letter_V:
    .word 17, 17, 17, 17, 17, 10, 4

# Letter R
letter_R:
    .word 30, 17, 17, 30, 20, 18, 17
    
.text
.globl main

main:
   # Select difficulty
   jal select_difficulty
   
   # Wait for the signal
   la $a0, signal_label
   li $a1, 83
   li $a2, 115
   jal display_and_keyboard

game_start:
    # Get game start time
    li $v0, 30
    syscall
    move $s1, $a0         # Save starting time

game_loop:
    # Check if 30 seconds have passed
    jal total_time
    beq $v0, 1, game_over

    # Generate random mole position (1-9)
    li $v0, 42
    li $a0, 0
    li $a1, 9
    syscall
    addi $s4, $a0, 1

    # Draw board
    jal draw_board

    # Draw mole
    jal draw_mole
    
    # Get the user input
    jal get_input
    
    # Convert the user input
    move $a0, $v0 # $a0 = the user input
    jal convert_input
    
    # Draw a hammer
    move $a0, $v0 # $a0 = the converted user input
    move $s5, $v0 # $s5 = the converted user input
    lw $a1, hammer # $a1 = hammer color
    jal draw_hammer
    
    # Check the user input
    move $a0, $s5 # $a0 = the converted user input
    jal check_input
    
    # Add point
    move $a0, $v0 # $a0 = (0 == not correct) or (1 == correct)
    jal point_add
    
    # Print the current point
    jal print_current_score
    
    # Delay
    jal delay
    
    # Erase the hammer
    move $a0, $s5 # $a0 = the converted user input
    lw $a1, black # $a1 = black color
    jal draw_hammer

    j game_loop


game_over:

    # Draw the game-over screen
    jal draw_game_over

    # Print GAME OVER
    li $v0, 4
    la $a0, game_over_label
    syscall

    # Print Final Score label
    li $v0, 4
    la $a0, game_over_score
    syscall

    # Print final score
    li $v0, 1
    lw $a0, score
    syscall

    # Print the game replay options
    li $v0, 4
    la $a0, game_replay_label
    syscall

    # Wait for the user to play again or quit
    j game_replay

#===================================================================================================
# select_difficulty procedure starts
#===================================================================================================
# No inputs
# No return values
#======================================

select_difficulty:
   
select_difficulty_check_display:

   # Check the display control register
   li $t0, 1 # Load 1 to $t0
   sw $t0, 0xFFFF0008($zero) # Store 1 to the display control register
   lw $t0, 0xFFFF0008($zero) # Load display control register
   bne $t0, 1, select_difficulty_check_display # Check again if not ready yet

select_difficulty_show_display:

   # Load input
   la $t1, select_difficulty_label # Get the address of the label
   
select_difficulty_show_display_loop:

   # Display all characters
   lb $t2, ($t1) # Load the byte
   sb $t2, 0xFFFF000C($zero) # Store the byte to the address
   addi $t1, $t1, 1 # Move 1 byte
   bne $t2, $zero, select_difficulty_show_display_loop # If the null character is not reached, loop
   
   # Restore the value
   move $t0, $zero # Move 0 to $t0
   sw $t0, 0xFFFF0008($zero) # Store it to the address

select_difficulty_check_keyboard:
   
   # Check the keyboard control register
   lw $t0, 0xFFFF0000($zero) # Load keyboard control register
   beq $t0, $zero, select_difficulty_check_keyboard # Check again if no input yet
   
select_difficulty_read_keyboard:

   # Load the keyboard data
   lw $t1, 0xFFFF0004($zero) # Read keyboard data
   beq $t1, 69, select_difficulty_end # Compare it with the goal
   beq $t1, 101, select_difficulty_end # Compare it with the goal
   beq $t1, 77, select_difficulty_end # Compare it with the goal
   beq $t1, 109, select_difficulty_end # Compare it with the goal
   beq $t1, 72, select_difficulty_end # Compare it with the goal
   bne $t1, 104, select_difficulty_check_display # Compare it with the goal
   
select_difficulty_end:

   # Store the result to $s6
   li $s6, 1500
   beq $t1, 72, select_difficulty_return
   beq $t1, 104, select_difficulty_return
   li $s6, 2500
   beq $t1, 77, select_difficulty_return
   beq $t1, 109, select_difficulty_return
   li $s6, 3500
   beq $t1, 69, select_difficulty_return
   beq $t1, 101, select_difficulty_return
   
select_difficulty_return:
   
   # Return to the caller
   jr $ra
    
#===================================================================================================
# select_difficulty procedure ends
#===================================================================================================

#===================================================================================================
# display_and_keyboard procedure starts
#===================================================================================================
# $a0 = label
# $a1 = goal 1
# $a2 = goal 2
# No return values
#======================================

display_and_keyboard:

display_and_keyboard_check_display:

   # Check the display control register
   li $t0, 1 # Load 1 to $t0
   sw $t0, 0xFFFF0008($zero) # Store 1 to the display control register
   lw $t0, 0xFFFF0008($zero) # Load display control register
   bne $t0, 1, display_and_keyboard_check_display # Check again if not ready yet

display_and_keyboard_show_display:

   # Load input
   move $t1, $a0 # Get the address of the label
   
display_and_keyboard_show_display_loop:

   # Display all characters
   lb $t2, ($t1) # Load the byte
   sb $t2, 0xFFFF000C($zero) # Store the byte to the address
   addi $t1, $t1, 1 # Move 1 byte
   bne $t2, $zero, display_and_keyboard_show_display_loop # If the null character is not reached, loop
   
   # Restore the value
   move $t0, $zero # Move 0 to $t0
   sw $t0, 0xFFFF0008($zero) # Store it to the address

display_and_keyboard_check_keyboard:
   
   # Check the keyboard control register
   lw $t0, 0xFFFF0000($zero) # Load keyboard control register
   beq $t0, $zero, display_and_keyboard_check_keyboard # Check again if no input yet
   
display_and_keyboard_read_keyboard:

   # Load the keyboard data
   lw $t1, 0xFFFF0004($zero) # Read keyboard data
   beq $t1, $a1, display_and_keyboard_end # Compare it with the goal
   bne $t1, $a2, display_and_keyboard_check_display # Compare it with the goal
   
display_and_keyboard_end:
   
   # Return to the caller
   jr $ra

#===================================================================================================
# display_and_keyboard procedure ends
#===================================================================================================

#===================================================================================================
# draw_board procedure starts
#===================================================================================================
# No inputs
# No return values
#======================================

# Function to draw all 9 holes
draw_board:
    la $t0, bitmap
    addi $t0, $t0, 3120
    lw $t1, hole
    li $t2, 0

row:
    li $t3, 0
    move $t4, $t0

col:
    li $t5, 0
    move $t6, $t4

pixel_row:
    li $t7, 0

pixel_col:
    sw $t1, 0($t6)
    addi $t6, $t6, 4
    addi $t7, $t7, 1
    blt $t7, 8, pixel_col

    addi $t6, $t6, 224
    addi $t5, $t5, 1
    blt $t5, 8, pixel_row

    addi $t4, $t4, 64
    addi $t3, $t3, 1
    blt $t3, 3, col

    addi $t0, $t0, 4096
    addi $t2, $t2, 1
    blt $t2, 3, row

    jr $ra
    
#===================================================================================================
# draw_board procedure ends
#===================================================================================================

#===================================================================================================
# draw_mole procedure starts
#===================================================================================================
# No inputs
# No return values
#======================================

# Function to draw mole at random position
draw_mole:
    # Convert position from 1-9 to 0-8
    addi $t0, $s4, -1

    # Calculate row and column
    li $t1, 3
    div $t0, $t1
    mflo $t2              # Row
    mfhi $t3              # Column

    # Get starting position
    la $t0, bitmap
    addi $t0, $t0, 3120

    # Move to correct row
    sll $t2, $t2, 12
    addu $t0, $t0, $t2

    # Move to correct column
    sll $t3, $t3, 6
    addu $t0, $t0, $t3

    # Save mole starting position
    move $t8, $t0

    # Get mole color
    lw $t1, mole

    # Draw 8x8 mole
    li $t2, 0

mole_row:
    li $t3, 0
    move $t4, $t0

mole_col:
    # Skip the corners
    beq $t2, $zero, check_corner
    li $t5, 7
    beq $t2, $t5, check_corner
    j draw_red

check_corner:
    beq $t3, $zero, skip_pixel
    li $t5, 7
    beq $t3, $t5, skip_pixel

draw_red:
    sw $t1, 0($t4)

skip_pixel:
    addi $t4, $t4, 4
    addi $t3, $t3, 1
    blt $t3, 8, mole_col

    addi $t0, $t0, 256
    addi $t2, $t2, 1
    blt $t2, 8, mole_row

    # Get black color
    lw $t1, black

    # Draw eyes
    sw $t1, 520($t8)
    sw $t1, 532($t8)

    # Draw mouth
    sw $t1, 1288($t8)
    sw $t1, 1292($t8)
    sw $t1, 1296($t8)
    sw $t1, 1300($t8)

    jr $ra
    
#===================================================================================================
# draw_mole procedure ends
#===================================================================================================

#===================================================================================================
# total_time procedure starts
#===================================================================================================
# $s1 = starting time
# $v0 = (0 == Time is not up) or (1 == Time is up)
#======================================

# Check if 30 seconds have passed
total_time:
    li $v0, 30
    syscall

    subu $t0, $a0, $s1    # Time elapsed

    li $v0, 0            # Time not up
    bltu $t0, 30000, time_return

    li $v0, 1            # Time is up

time_return:
    jr $ra
    
#===================================================================================================
# total_time procedure ends
#===================================================================================================

#===================================================================================================
# delay procedure starts
#===================================================================================================
# No inputs
# No return values
#======================================

# Wait 0.5 seconds
delay:

    li $v0, 32
    li $a0, 500
    syscall

    jr $ra
    
#===================================================================================================
# delay procedure ends
#===================================================================================================

#===================================================================================================
# point_add procedure starts
#===================================================================================================
# $a0 = (0 == not correct) or (1 == correct)
# No return values
#======================================

# Add 1 point if correct, subtract 1 if incorrect
point_add:
    
    # If correct, jump to add point
    bne $a0, $zero, point_add_correct
    
    # If incorrect, subtract a point
    lw $t5, score
    blez $t5, point_add_end
    addi $t5, $t5, -1
    sw $t5, score
    j point_add_end
   
point_add_correct:
    #If correct, add a point
    lw $t5, score
    addi $t5, $t5, 1
    sw $t5, score
    
point_add_end:

    # Return to the caller
    jr $ra
    
#===================================================================================================
# point_add procedure ends
#===================================================================================================

#===================================================================================================
# draw_hammer procedure starts
#===================================================================================================
# $a0 = Converted user input
# $a1 = Hammer color
# No return values
#======================================

# Draw a hammer above a specific hole based on the user input
draw_hammer:

   # If $a0 == 0 or the user input is NULL, jump to the end
   beq $a0, $zero, draw_hammer_end

   # Load the address of bitmap to $t7
   la $t7, bitmap
   
   # Add hammer color to $t6
   move $t6, $a1
   
   # $t0=x1, $t1=y1, $t2=width, $t3=height
   li $t0, 12	# x1
   li $t1, 6	# y1
   li $t2, 4	# width
   li $t3, 5	# height
   
   # Add based on the user input
   sub $a0, $a0, 1 # Make 1-9 to 0-8
   div $t4, $a0, 3 # Divide the input by 3 = the index of the row
   mul $t5, $t4, 3 # Multiply the index of the row by 3
   sub $t5, $a0, $t5 # Calculate the remainder
   sll $t5, $t5, 4 # x distance = 16
   addu $t0, $t0, $t5 # Adjust x1
   sll $t4, $t4, 4 # y distance = 16
   addu $t1, $t1, $t4 # Adjust y1
   
   # Get the location of the handle
   div $t5, $t3, 2
   add $t5, $t1, $t5
   
   # $t2=x2 and $t3=y2
   add $t2, $t0, $t2 # x2
   add $t3, $t1, $t3 # y2
   
   # Scale x1, y1, x2, and y2
   sll $t0, $t0, 2 # x1 scale by 4
   sll $t1, $t1, 8 # y1 scale by 512 x 4 / 8
   sll $t2, $t2, 2 # x2 scale by 4
   sll $t3, $t3, 8 # y2 scale by 512 x 4 / 8
   
   # Scale the location of handle
   sll $t5, $t5, 8 # scale the location by 512 x 4 / 8
   
   # Calculate the coordinates
   addu $t1, $t7, $t1 # Row starting address
   addu $t3, $t7, $t3 # Row ending address
   addu $t3, $t3, $t0 # Procedure ending address
   addu $t5, $t7, $t5 # Handle row starting address
   addu $t5, $t5, $t2 # Handle starting address
   addu $t0, $t1, $t0 # Hammer starting address (row)
   addu $t2, $t1, $t2 # Hammer ending address (row)
   
draw_hammer_row:
   
   # Create a pointer
   move $t4, $t0

draw_hammer_column:
   
   # Color the pixel
   sw $t6, ($t4)
   
   # Move to the next pixel
   addiu $t4, $t4, 4
   
   # Check if need to loop
   bne $t4, $t2, draw_hammer_column
   
   # Check if need to draw the handle
   bne $t5, $t4, draw_hammer_column_end
   
   # Color the handle
   sw $t6, 0($t5)
   sw $t6, 4($t5)
   sw $t6, 8($t5)
   sw $t6, 12($t5)
   
draw_hammer_column_end:
   
   # Move on to the next row
   addiu $t0, $t0, 256
   addiu $t2, $t2, 256
   
   # Check if need to loop
   bne $t3, $t0, draw_hammer_row  
   
draw_hammer_end:
   
   # Return to the caller
   jr $ra
   
#===================================================================================================
# draw_hammer procedure ends
#===================================================================================================

#===================================================================================================
# get_input procedure starts
#===================================================================================================
# $s6 = difficulty
# $v0 = User input
#======================================

# Get an input until time is up or the input is received
get_input:

   # Get the starting time
   li $v0, 30
   syscall
   move $t0, $a0 # $t0 = the starting time

   # Set the time limit
   move $t1, $s6 # $t1 = the time limit

get_input_check_time:

   # Get the current time
   li $v0, 30
   syscall
   move $t2, $a0 # $t2 = the current time

   # Check if time is up
   sub $t2, $t2, $t0 # $t2 = the current time - the starting time
   bleu $t1, $t2, get_input_end # End if time is up
   
get_input_check_keyboard:
   
   # Check the keyboard control register
   lw $t3, 0xFFFF0000($zero) # Load keyboard control register
   beq $t3, $zero, get_input_check_time # Check time again if no input yet
   
get_input_read_keyboard:

   # Load the keyboard data
   lw $t4, 0xFFFF0004($zero) # Read keyboard data
   move $v0, $t4 # Move the input to $v0
   
get_input_end:
   
   # Return to the caller
   jr $ra
   
#===================================================================================================
# get_input procedure ends
#===================================================================================================

#===================================================================================================
# convert_input procedure starts
#===================================================================================================
# $a0 = the user input (ASCII)
# $v0 = the converted user input (# or NULL=0)
#======================================

# Convert the user input to its corresponding number or NULL=0
convert_input:
   
   # input == 49
   li $v0, 1 # $v0 = 1
   beq $a0, 49, convert_input_end # Do not change $v0 after this
   
   # input == 50
   addi $v0, $v0, 1 # $v0 = 2
   beq $a0, 50, convert_input_end # Do not change $v0 after this
   
   # input == 51
   addi $v0, $v0, 1 # $v0 = 3
   beq $a0, 51, convert_input_end # Do not change $v0 after this
   
   # input == 52
   addi $v0, $v0, 1 # $v0 = 4
   beq $a0, 52, convert_input_end # Do not change $v0 after this
   
   # input == 53
   addi $v0, $v0, 1 # $v0 = 5
   beq $a0, 53, convert_input_end # Do not change $v0 after this
   
   # input == 54
   addi $v0, $v0, 1 # $v0 = 6
   beq $a0, 54, convert_input_end # Do not change $v0 after this
   
   # input == 55
   addi $v0, $v0, 1 # $v0 = 7
   beq $a0, 55, convert_input_end # Do not change $v0 after this
   
   # input == 56
   addi $v0, $v0, 1 # $v0 = 8
   beq $a0, 56, convert_input_end # Do not change $v0 after this
   
   # input == 57
   addi $v0, $v0, 1 # $v0 = 9
   beq $a0, 57, convert_input_end # Do not change $v0 after this
   
   # input == Else
   li $v0, 0 # $v0 = 0
   
convert_input_end:
   
   # Return to the caller
   jr $ra

#===================================================================================================
# convert_input procedure ends
#===================================================================================================

#===================================================================================================
# check_input procedure starts
#===================================================================================================
# $s4 = the mole's position (1-9)
# $a0 = the converted user input (0-9)
# $v0 = (0 == not correct) or (1 == correct)
#======================================

# Compare the user input with the mole's position
check_input:
   
   # Set the initial value of $v0
   li $v0, 0
   
   # Do not change $v0 if not correct
   bne $s4, $a0, check_input_end
   
   # Change $v0 if correct
   li $v0, 1
   
check_input_end:

   # Return to the caller
   jr $ra

#===================================================================================================
# check_input procedure ends
#===================================================================================================

#===================================================================================================
# print_current_score procedure starts
#===================================================================================================
# No inputs
# No return values
#======================================

# Print the current score
print_current_score:

   # Print score_label
   li $v0, 4
   la $a0, score_label
   syscall
   
   # Print score
   li $v0, 1
   lw $a0, score
   syscall
   
   # Print score_nextline
   li $v0, 4
   la $a0, score_nextline
   syscall
   
   # Return to the caller
   jr $ra

#===================================================================================================
# print_current_score procedure ends
#===================================================================================================

#================================================
# draw_game_over procedure
#================================================
# Clears bitmap and draws game over screen
#================================================

draw_game_over:

    # Save return address
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    #------------------------------------------
    # 1. Clear the entire bitmap
    #------------------------------------------

    la $t0, bitmap
    li $t1, 0
    lw $t2, black
    
clear_bitmap:

    # Set the current pixel to black
    sw $t2, 0($t0)

    # Move to the next pixel
    addi $t0, $t0, 4

    # Increment the pixel counter
    addi $t1, $t1, 1

    # Continue until all 4096 pixels are cleared
    blt $t1, 4096, clear_bitmap

game_over_bitmap:

    #------------------------------------------
    # 2. Draw GAME in red, white, yellow, and blue
    #------------------------------------------

    li $a0, 19
    li $a1, 23
    la $a2, letter_G
    lw $a3, red
    jal draw_letter

    li $a0, 26
    li $a1, 23
    la $a2, letter_A
    lw $a3, white
    jal draw_letter

    li $a0, 33
    li $a1, 23
    la $a2, letter_M
    lw $a3, yellow
    jal draw_letter

    li $a0, 40
    li $a1, 23
    la $a2, letter_E
    lw $a3, blue
    jal draw_letter

    #------------------------------------------
    # 3. Draw OVER in red, white, yellow, and blue
    #------------------------------------------

    li $a0, 19
    li $a1, 34
    la $a2, letter_O
    lw $a3, red
    jal draw_letter

    li $a0, 26
    li $a1, 34
    la $a2, letter_V
    lw $a3, white
    jal draw_letter

    li $a0, 33
    li $a1, 34
    la $a2, letter_E
    lw $a3, yellow
    jal draw_letter

    li $a0, 40
    li $a1, 34
    la $a2, letter_R
    lw $a3, blue
    jal draw_letter
    
    # Restore return address
    lw $ra, 0($sp)
    addi $sp, $sp, 4

    jr $ra

#================================================
# draw_game_over procedure ends
#================================================

#================================================
# draw_pixel procedure
#================================================
# $a0 = X coordinate
# $a1 = Y coordinate
# $a2 = Color
#================================================

draw_pixel:

    # Get bitmap address
    la $t0, bitmap

    # Calculate row offset (Y * 256)
    sll $t1, $a1, 8

    # Calculate column offset (X * 4)
    sll $t2, $a0, 2

    # Calculate final address
    addu $t0, $t0, $t1
    addu $t0, $t0, $t2

    # Draw pixel
    sw $a2, 0($t0)

    jr $ra

#================================================
# draw_letter procedure
#================================================
# $a0 = Starting X coordinate
# $a1 = Starting Y coordinate
# $a2 = Address of letter pattern
# $a3 = Letter color
#================================================

draw_letter:

    # Save return address
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    # Save starting coordinates and color
    move $t7, $a0
    move $t8, $a1
    move $t9, $a3

    # Save the address of the letter pattern
    move $t6, $a2

    li $t0, 0

letter_row:

    # Load the current row of the letter
    lw $t1, 0($t6)

    li $t2, 0

letter_column:

    # Determine which bit to check
    li $t3, 4
    subu $t3, $t3, $t2

    srlv $t4, $t1, $t3
    andi $t4, $t4, 1

    # Skip if the bit is zero
    beq $t4, $zero, skip_letter_pixel

    # Calculate pixel coordinates
    addu $a0, $t7, $t2
    addu $a1, $t8, $t0

    # Set pixel color
    move $a2, $t9

    # Save working registers
    addi $sp, $sp, -12
    sw $t0, 0($sp)
    sw $t1, 4($sp)
    sw $t2, 8($sp)

    # Draw pixel
    jal draw_pixel

    # Restore working registers
    lw $t0, 0($sp)
    lw $t1, 4($sp)
    lw $t2, 8($sp)
    addi $sp, $sp, 12

skip_letter_pixel:

    # Move to next column
    addi $t2, $t2, 1
    blt $t2, 5, letter_column

    # Move to next row of the letter pattern
    addi $t6, $t6, 4
    addi $t0, $t0, 1

    blt $t0, 7, letter_row

    # Restore return address
    lw $ra, 0($sp)
    addi $sp, $sp, 4

    jr $ra
    
#===================================================================================================
# game_replay procedure starts
#===================================================================================================
# No inputs
# No return values
#======================================

# Wait for the user to play again or quit
game_replay:

    # Check the keyboard control register
    lw $t0, 0xFFFF0000($zero)
    andi $t0, $t0, 1
    beq $t0, $zero, game_replay

    # Get the keyboard input
    lw $t1, 0xFFFF0004($zero)
    andi $t1, $t1, 0xFF

    # Check if the user pressed R or r
    beq $t1, 82, game_replay_reset
    beq $t1, 114, game_replay_reset

    # Check if the user pressed Q or q
    beq $t1, 81, game_replay_end
    beq $t1, 113, game_replay_end

    # Check the keyboard again if the input is invalid
    j game_replay

game_replay_reset:

    # Reset the score
    sw $zero, score

    # Reset the mole position and converted user input
    li $s4, 0
    li $s5, 0

    # Get the starting address of the bitmap
    la $t0, bitmap
    li $t1, 0
    lw $t2, black

game_replay_clear_bitmap:

    # Set the current pixel to black
    sw $t2, 0($t0)

    # Move to the next pixel
    addi $t0, $t0, 4

    # Increment the pixel counter
    addi $t1, $t1, 1

    # Continue until all 4096 pixels are cleared
    blt $t1, 4096, game_replay_clear_bitmap

    # Start a new game with the same difficulty
    j game_start

game_replay_end:

    # Terminate the program
    li $v0, 10
    syscall

#===================================================================================================
# game_replay procedure ends
#===================================================================================================
