#include <stdio.h>
#include <math.h>

#define EPSILON 1e-6
#define MAX_ITERATIONS 100

typedef double (*Func)(double);

double f_asm(double x) {
    double res;
    __asm__(
        "fld qword ptr %1      \n\t"
        "fld st(0)             \n\t"
        "fmulp st(1), st(0)    \n\t"
        "fld1                  \n\t"
        "fld1                  \n\t"
        "faddp st(1), st(0)    \n\t"
        "fld1                  \n\t"
        "faddp st(1), st(0)    \n\t"
        "fld1                  \n\t"
        "faddp st(1), st(0)    \n\t"
        "fld1                  \n\t"
        "faddp st(1), st(0)    \n\t"
        "fsubp st(1), st(0)    \n\t"
        "fsin                  \n\t"
        "fld1                  \n\t"
        "fadd st(0), st(0)     \n\t"
        "fmulp st(1), st(0)    \n\t"
        "fstp qword ptr %0     \n\t"
        : "=m"(res)
        : "m"(x)
    );
    return res;
}

double f_cpp(double x) {
    return 2 * sin(x * x - 5);
}

double bisection_asm_inner(double a, double b, int max_iter, Func f) {
    double c = 0.0;
    for (int i = 0; i < max_iter; i++) {
        c = (a + b) / 2;
        double fc;

        if (f == f_asm) {
            __asm__(
                "fld qword ptr %1      \n\t"
                "fld st(0)             \n\t"
                "fmulp st(1), st(0)    \n\t"
                "fld1                  \n\t"
                "fld1                  \n\t"
                "faddp st(1), st(0)    \n\t"
                "fld1                  \n\t"
                "faddp st(1), st(0)    \n\t"
                "fld1                  \n\t"
                "faddp st(1), st(0)    \n\t"
                "fld1                  \n\t"
                "faddp st(1), st(0)    \n\t"
                "fsubp st(1), st(0)    \n\t"
                "fsin                  \n\t"
                "fld1                  \n\t"
                "fadd st(0), st(0)     \n\t"
                "fmulp st(1), st(0)    \n\t"
                "fstp qword ptr %0     \n\t"
                : "=m"(fc)
                : "m"(c)
            );
        } else {
            fc = f(c);
        }

        if (fabs(fc) < EPSILON) {
            break;
        }
        if (fc * f(a) < 0) {
            b = c;
        } else {
            a = c;
        }
    }
    return c;
}

int main() {
    double a, b, root;
    int max_iter;

    printf("Введите интервал [a, b]: ");
    if (scanf("%lf %lf", &a, &b) != 2) {
        printf("Ошибка ввода интервала\n");
        return 1;
    }
    printf("%f %f ", f_cpp(a), f_cpp(b));

    if (f_cpp(a) * f_cpp(b) >= 0) {
        printf("f(a) и f(b) должны быть разных знаков\n");
        return 1;
    }

    printf("Введите максимальное число итераций: ");
    if (scanf("%d", &max_iter) != 1 || max_iter <= 0) {
        printf("Ошибка ввода числа итераций\n");
        return 1;
    }

    printf("\nРезультат для C-функции:\n");
    root = bisection_asm_inner(a, b, max_iter, f_cpp);
    printf("x    = %.15f\n", root);
    printf("f(x) = %.15e\n", f_cpp(root));

    printf("\nРезультат для ассемблерной функции:\n");
    root = bisection_asm_inner(a, b, max_iter, f_asm);
    printf("x    = %.15f\n", root);
    printf("f(x) = %.15e\n", f_asm(root));

    return 0;
}
