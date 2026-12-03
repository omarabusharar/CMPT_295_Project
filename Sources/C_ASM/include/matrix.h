#ifndef MATRIX_H_
#define MATRIX_H_

void matrix_multiplication_asm_basic(double *input1, double *input2, double *output, int outer1, int outer2, int inner);
void matrix_multiplication_asm_simd(double *input1, double *input2, double *output, int outer1, int outer2, int inner);
void matrix_multiplication_c(double *input1, double *input2, double *output, int outer1, int outer2, int inner);

#endif
