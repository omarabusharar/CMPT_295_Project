# This file makes use of SIMD instructions
.section .note.GNU-stack
.global matrix_multiplication
.text

# this accepts two pointers to double arrays, a ptr to output array, then width and height, arrays must have same width and height, outputs array ptr
matrix_multiplication:
mov $0, %r9    // 6th param as index
mov %rcx, %r10
mov %rdx, %rax
imul %r8, %r10
imul $8, %r10 # take into account SIMD
jmp matrix_multiplication_core

matrix_multiplication_core:
cmp %r9, %r10
jae jmp matrix_multiplication_end
vmulpd (%rdi, %r9), (%rsi, %r9), (%rax, %r9);
add $32, %r9
jmp matrix_multiplication_core

matrix_multiplication_end:
ret
