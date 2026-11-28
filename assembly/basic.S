# This file is non-vectorized so no data parellelism at play
.section .note.GNU-stack
.global matrix_multiplication
.text

# this accepts two pointers to double arrays, a ptr to output array, then width and height, arrays must have same width and height, outputs array ptr
matrix_multiplication:
mov $0, %r9    // 6th param as index
mov %rcx, %r10 
imul %r8, %r10 // imul width and height to get the total length
jmp matrix_multiplication_core

matrix_multiplication_core:
cmp %r9, %r10
jae jmp matrix_multiplication_end 
mov (%rdi, %r9, 8), (%rdx, %r9, 8);
imul (%rsi, %r9, 8), (%rdx, %r9, 8);
add $1, %r9
jmp matrix_multiplication_core

matrix_multiplication_end:
mov %rdx, %rax
ret


