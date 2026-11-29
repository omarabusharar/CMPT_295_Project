# This file makes use of SIMD instructions
# NEED TO FINISH THIS
.global  _matrix_multiplication_asm_simd
.text

# this accepts two pointers to double arrays, a ptr to output array, then width and height, arrays must have same width and height, outputs array ptr
_matrix_multiplication_asm_simd:
mov $0, %r9    // 6th param as index
mov %rcx, %r10
mov %rdx, %rax
imul %r8, %r10
imul $8, %r10 # take into account SIMD
jmp matrix_multiplication_core

matrix_multiplication_core:
cmp %r9, %r10
jae matrix_multiplication_end
vmovupd (%rsi, %r9), %ymm0
vmulpd (%rdi, %r9), %ymm0,  %ymm1;
add $32, %r9
jmp matrix_multiplication_core

matrix_multiplication_end:
ret
