# This file makes use of SIMD instructions

.global  _matrix_multiplication_asm_simd
.text

# this accepts two pointers to double arrays, a ptr to output array, then width and height
# void matrix_multiplication_asm_simd(double *input1, double *input2, double *output, int outer1, int outer2, int inner);
# code assumes width of b is divisble by 4
# rdi, rsi, rdx, rcx, r8, r9

# outer1 = rows (height) of input1 = rcx
# outer2 = cols (width) of input2 = r8
# inner = the other dimension = r9

 _matrix_multiplication_asm_simd:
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

    vxorpd %ymm0, %ymm0, %ymm0
    movq $0, %r12
    jmp col1_loop

col1_loop:
    cmp %r9, %r12
    jge next_col

    # input1[i][k]
    movq %r10, %r13
    imulq %r9, %r13
    addq %r12, %r13

    # across YMM
    vmovsd (%rdi, %r13, 8), %xmm1
    vbroadcastsd %xmm1, %ymm1

    # input2[k][j to j+4]
    movq %r12, %rax
    imulq %r8, %rax
    addq %r11, %rax

    vmovupd (%rsi, %rax, 8), %ymm2
    vmulpd %ymm1, %ymm2, %ymm2
    vaddpd %ymm2, %ymm0, %ymm0

    addq $1, %r12
    jmp col1_loop

next_col:
    movq %r10, %rax
    imulq %r8, %rax
    addq %r11, %rax

    vmovupd %ymm0, (%rdx, %rax, 8)

    addq $4, %r11
    jmp col2_loop

next_row:
    addq $1, %r10
    jmp row1_loop

end:
    mov %rdx, %rax
    pop %r13
    pop %r12
    ret
    