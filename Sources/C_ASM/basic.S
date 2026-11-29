# This file is non-vectorized so no data parellelism at play
# i dont have the typical section jargon cause its macOS
# specified q for quadword cause clang is strict about those
# NEED TO FINISH THIS
.global _matrix_multiplication_asm_basic
.text

# this accepts two pointers to double arrays, a ptr to output array, then width and height
# arrays must have width = other height, and vice versa

 _matrix_multiplication_asm_basic:
    movq $0, %r9    // 6th param as index
    push %r9
    jmp matrix_multiplication_row1_loop

matrix_multiplication_row1_loop:
    pop %r9
    addq $1, %r9
    cmp %r9, %rcx
    jb matrix_multiplication_end 
    push %r9
    movq $0, %r9
    jmp matrix_multiplication_col2_loop

matrix_multiplication_col2_loop:
    cmp %r9, %rcx
    jb matrix_multiplication_row1_loop 
    jmp matrix_multiplication_col1_loop

    addq $1, %r9
    jmp matrix_multiplication_col2_loop

matrix_multiplication_col1_loop:
    cmp %r9, %rdx
    jb matrix_multiplication_col2_loop 
    # actual loop stuff here
    addq $1, %r9
    jmp matrix_multiplication_col1_loop

matrix_multiplication_end:
    mov %rdx, %rax
    ret


