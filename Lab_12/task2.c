#include <stdio.h>

#define NMAX 256

int arrScan(double *arr, int len)
{
    for (int i = 0; i < len; ++i)
        if (scanf("%lf", &arr[i]) != 1)
            return 1;
    return 0;
}

double scalarProduct(double *arr1, double *arr2, int len)
{
    double result = 0.0;

    asm volatile (
        "mov x0, #0\n"                
        "dup v4.2d, xzr\n"            

        "loop_dot:\n"
        "cmp x0, %2\n"
        "b.ge end_loop\n"

        "subs x1, %2, x0\n"           
        "cmp x1, #2\n"
        "b.lt remainder\n"

        "ld1 {v0.2d}, [%0], #16\n"    
        "ld1 {v1.2d}, [%1], #16\n"     
        "fmla v4.2d, v0.2d, v1.2d\n"   

        "add x0, x0, #2\n"
        "b loop_dot\n"

        "remainder:\n"
        "ldr d0, [%0], #8\n"
        "ldr d1, [%1], #8\n"
        "umov x2, v4.d[0]\n"
        "umov x3, v4.d[1]\n"
        "fmov d2, x2\n"
        "fmov d3, x3\n"
        "fadd d2, d2, d3\n"
        "fmadd d2, d0, d1, d2\n"
        "b store_result\n"

        "end_loop:\n"
        "umov x2, v4.d[0]\n"
        "umov x3, v4.d[1]\n"
        "fmov d0, x2\n"
        "fmov d1, x3\n"
        "fadd d2, d0, d1\n"

        "store_result:\n"
        "str d2, [%3]\n"

        :
        : "r"(arr1), "r"(arr2), "r"(len), "r"(&result)
        : "x0", "x1", "x2", "x3", "v0", "v1", "v4", "d0", "d1", "d2", "d3", "memory"
    );

    return result;
}

int main()
{
    double arr1[NMAX], arr2[NMAX];
    int len = 0;

    printf("Введите длину массивов: ");
    if ((scanf("%d", &len) != 1) || (len <= 0) || (len > NMAX))
    {
        printf("Некорректный ввод\n");
        return 1;
    }

    printf("Ввод первого массива: ");
    if (arrScan(arr1, len) != 0)
    {
        printf("Ошибка ввода\n");
        return 1;
    }

    printf("Ввод второго массива: ");
    if (arrScan(arr2, len) != 0)
    {
        printf("Ошибка ввода\n");
        return 1;
    }

    double result = scalarProduct(arr1, arr2, len);
    printf("Скалярное произведение: %lf\n", result);

    return 0;
}
