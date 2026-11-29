#include <stdio.h>

void matrix_multiplication_c(double *input1, double *input2, double *output, int outer1, int outer2, int inner) {
    // input1 is outer1 x inner
    // input2 is inner x outer2
    // output is outer1 x outer2
    for (int row_1 = 0; row_1 < outer1; row_1++) {
        for (int col_2 = 0; col_2 < outer2; col_2++) {
            double sum = 0;
            for (int col_1 = 0; col_1 < inner; col_1++) {
                double result = input1[row_1 * inner + col_1] * input2[col_1 * outer2 + col_2];
                sum += result;
            }
            output[row_1 * outer2 + col_2] = sum;
        }
    }
    return;
}