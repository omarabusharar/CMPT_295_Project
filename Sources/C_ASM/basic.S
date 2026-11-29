# This file is non-vectorized so no data parellelism at play
# i dont have the typical section jargon cause its macOS
# specified q for quadword cause clang is strict about those

.global _matrix_multiplication_asm_basic
.text

# this accepts two pointers to double arrays, a ptr to output array, then width and height
# void matrix_multiplication_asm_basic(double *input1, double *input2, double *output, int outer1, int outer2, int inner);
# rdi, rsi, rdx, rcx, r8, r9

# outer1 = rows (height) of input1 = rcx
# outer2 = cols (width) of input2 = r8
# inner = the other dimension = r9

 _matrix_multiplication_asm_basic:
    push %r12
    push %r13

    movq $0, %r10    // 6th param as index
    movq $0, %r11
    movq $0, %r12
    jmp row1_loop

row1_loop:
    cmp %rcx, %r10
    jge end
    movq $0, %r11
    jmp col2_loop

col2_loop:
    cmp %r8, %r11
    jge next_row
    xorpd %xmm0, %xmm0
    movq $0, %r12
    jmp col1_loop


col1_loop:
    cmp %r9, %r12
    jge next_col
    # input1[i][k]
    movq %r10, %r13
    imulq %r9, %r13
    addq %r12, %r13
    movsd (%rdi, %r13, 8), %xmm1

    # input2[k][j]
    movq %r12, %rax
    imulq %r8, %rax
    addq %r11, %rax
    movsd (%rsi, %rax, 8), %xmm2

    mulsd %xmm2, %xmm1
    addsd %xmm1, %xmm0
    
    addq $1, %r12
    jmp col1_loop


next_col:
    movq %r10, %rax
    imulq %r8, %rax
    addq %r11, %rax
    movsd %xmm0, (%rdx, %rax, 8)
    addq $1, %r11
    jmp col2_loop

next_row:
    addq $1, %r10           
    jmp row1_loop

end:
    mov %rdx, %rax
    pop %r13
    pop %r12
    ret


