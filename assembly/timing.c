// goal is for this to be compilable with either asm implementaiton
#define _POSIX_C_SOURCE 199309L

#include "matrix.h"
#include <stdio.h>
#include <time.h>

// later i should make a script which checks L1-L3 sizes and inteligently gives array sizes and also some rotated to test memory locality

int main(int argc, char *argv[]) {
    if (argc < 1) {
        printf("Width and height must be provided. Usage: <executable path> <width (integer)> <height (integer)>");
        return 1;
    } else if (argc < 2) {
        printf("Height must be provided. Usage: <executable path> <width (integer)> <height (integer)>");
        return 1;
    }

    int width = (int) argv[0];
    int height = (int) argv[1];

    int size = width * height; // width * height
    double* input1 = malloc(size * sizeof(double));
    if (input1 == NULL) {
        printf("Error: memory allocation for test input 1 array failed");
        return 1;
    }
    double* input2 = malloc(size * sizeof(double));
     if (input2 == NULL) {
        printf("Error: memory allocation for test input 2 array failed");
        return 1;
    }
    double* output = malloc(size * sizeof(double));
     if (output == NULL) {
        printf("Error: memory allocation for output array failed");
        return 1;
    }

    time_t start, end;


    // do i verify for correctness?
    start = time(NULL);
    matrix_multiplication(input1, input2, output, width, height);
    end = time(NULL);
    double seconds_taken = difftime(end, start);
    printf("Time taken: %.2fs.", seconds_taken);

    free(input1);
    free(input2);
    free(output);
    free(start);
    free(end);
    

    return 0;
}