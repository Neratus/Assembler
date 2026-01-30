
#include <stdio.h>
#include <stdlib.h>
#include <xmmintrin.h>

#define IO_ERROR 1
#define MEMORY_ERROR 2

float** allocate_matrix(int rows, int cols) {
    float** matrix = (float**)malloc(rows * sizeof(float*));
    if (matrix == NULL)
        return matrix;

    for (int i = 0; i < rows; i++)
    {
        matrix[i] = (float*)malloc(cols * sizeof(float));
        if (matrix[i] == NULL)
        {
            for (int j = 0; j < i; j++)
                free(matrix[j]);
            free(matrix);
            return NULL;
        }
    }
    return matrix;
}

void free_matrix(float** matrix, int rows)
{
    for (int i = 0; i < rows; i++)
        free(matrix[i]);
    free(matrix);
    matrix = NULL;
}

void matrix_multiply(float **A, float **B, float **C, int L, int M, int N) {
    for (int i = 0; i < L; i++) {
        for (int j = 0; j < N; j += 4) {
            int remaining = N - j;
            if (remaining >= 4) {
                __asm__ volatile (
                    "xorps %%xmm0, %%xmm0\n"          // sum = {0, 0, 0, 0}
                    "mov %[M], %%ecx\n"               // ECX = M (счетчик k)
                    "mov %[A_row], %%rsi\n"          // RSI = A[i]
                    "mov %[B_ptr], %%rdi\n"          // RDI = &B[0][j]

                    "1:\n"
                    "movss (%%rsi), %%xmm1\n"         // A[i][k] в xmm1[0]
                    "shufps $0x00, %%xmm1, %%xmm1\n"  // A[i][k] на все 4 позиции
                    "movups (%%rdi), %%xmm2\n"        // 4 значения B[k][j..j+3]
                    "mulps %%xmm1, %%xmm2\n"         // A[i][k] * B[k][j..j+3]
                    "addps %%xmm2, %%xmm0\n"         // sum +=

                    "add $4, %%rsi\n"                // к A[i][k+1] (float = 4 байта)
                    "add %[B_row_stride], %%rdi\n"  // к B[k+1][j]
                    "dec %%ecx\n"                    // k--
                    "jnz 1b\n"                       // цикл по k

                    "movups %%xmm0, %[C_ptr]\n"      // результат в C[i][j..j+3]
                    : [C_ptr] "=m" (*(float(*)[4])&C[i][j])
                    : [M] "r" (M),
                      [A_row] "r" (A[i]),
                      [B_ptr] "r" (&B[0][j]),
                      [B_row_stride] "r" (N * sizeof(float))
                    : "rcx", "rsi", "rdi", "xmm0", "xmm1", "xmm2", "memory", "cc"
                );
            } else {
                for (int k = 0; k < M; k++) {
                    for (int l = 0; l < remaining; l++) {
                        C[i][j + l] += A[i][k] * B[k][j + l];
                    }
                }
            }
        }
    }
}

int fill_matrix(float **matrix, int rows, int cols)
{
    for (int i = 0; i < rows; i++)
        for (int j = 0; j < cols; j++)
            if (scanf("%f", &matrix[i][j]) != 1)
            {
                free_matrix(matrix, rows);
                return IO_ERROR;
            }
    return 0;
}

void print_matrix(float** matrix, int rows, int cols)
{
    for (int i = 0; i < rows; i++)
    {
        for (int j = 0; j < cols; j++)
            printf("%.2f ", matrix[i][j]);
        printf("\n");
    }
}

int main(void)
{
    int L, M, N;
    printf("Введите L, M, N для матриц A(LxM) и B(MxN): ");
    int rc = scanf("%d %d %d", &L, &M, &N);
    if (rc != 3)
    {
        printf("Ошибка ввода размерностей!\n");
        return IO_ERROR;
    }

    float **A = allocate_matrix(L, M);
    if (!A)
    {
        printf("Ошибка памяти\n");
        return MEMORY_ERROR;
    }
    float **B = allocate_matrix(M, N);
    if (!B)
    {
        printf("Ошибка памяти\n");
        free_matrix(A, L);
        return MEMORY_ERROR;
    }
    float **C = allocate_matrix(L, N);
    if (!C)
    {
        printf("Ошибка памяти\n");
        free_matrix(A, L);
        free_matrix(B, M);
        return MEMORY_ERROR;
    }

    printf("Введите значения матрицы A (%dx%d):\n", L, M);
    rc = fill_matrix(A, L, M);
    if (rc)
    {
        printf("Ошибка ввода элементов\n");
        free_matrix(A, L);
        free_matrix(B, M);
        free_matrix(C, L);
        return rc;
    }

    printf("Введите значения матрицы B (%dx%d):\n", M, N);
    rc = fill_matrix(B, M, N);
    if (rc)
    {
        printf("Ошибка ввода элементов\n");
        free_matrix(A, L);
        free_matrix(B, M);
        free_matrix(C, L);
        return rc;
    }

    matrix_multiply(A, B, C, L, M, N);

    printf("Результирующая матрица C (%dx%d):\n", L, N);
    print_matrix(C, L, N);

    free_matrix(A, L);
    free_matrix(B, M);
    free_matrix(C, L);
    return 0;
}
