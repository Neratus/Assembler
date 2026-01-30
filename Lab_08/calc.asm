section .data
    five: dq 5.0
    two: dq 2.0
    eps: dq 1e-8
    x: dq 0
    it: dq 0
    x0: dq 0
    x1: dq 0
    x2: dq 0
    f0: dq 0
    f1: dq 0

section .text
    global secantMethod

    f:
        push rbp
        mov rbp, rsp

        movq qword [rel x], xmm0
        fld qword [rel x]
        fmul qword [rel x]
        fsub qword [rel five]
        fsin
        fmul qword [rel two]
        fstp qword [rel x]
        movq xmm0, qword [rel x]
        
        pop rbp
        ret

    secantMethod:
        push rbp
        mov rbp, rsp

        movq qword [rel x0], xmm0
        movq qword [rel x1], xmm1
        mov qword [rel it], rdi

        movq xmm0, qword [rel x0]
        call f
        movq qword [rel f0], xmm0
        fld qword [rel f0]
        movq xmm0, qword [rel x1]
        call f
        movq qword [rel f1], xmm0
        fmul qword [rel f1]

        fld qword [rel eps]
        fcompp
        fstsw ax
        sahf
        jb _err

        mov rcx, qword [rel it]
        _main_loop:
            fld qword [rel f1]
            fsub qword [rel f0]
            fabs
            fld qword [rel eps]
            fcompp
            fstsw ax
            sahf
            ja _err

            fld qword [rel x1]
            fld qword [rel f1]
            fld qword [rel x1]
            fsub qword [rel x0]
            fld qword [rel f1]
            fsub qword [rel f0]
            fdivp
            fmulp
            fsubp
            fstp qword [rel x2]

            fld qword [rel x2]
            fsub qword [rel x1]
            fabs
            fld qword [rel eps]
            fcompp
            fstsw ax
            sahf
            ja _found

            movq xmm0, qword [rel x1]
            movq qword [rel x0], xmm0
            movq xmm0, qword [rel x2]
            movq qword [rel x1], xmm0

            movq xmm0, qword [rel x0]
            call f
            movq qword [rel f0], xmm0
            movq xmm0, qword [rel x1]
            call f
            movq qword [rel f1], xmm0

            dec rcx
            jnz _main_loop

        jmp _ok

    _err:
        mov rdx, 1
        jmp _exit
    _ok:
        movq xmm0, qword [rel x1]
        mov rdx, 0
        jmp _exit
    _found:
        movq xmm0, qword [rel x2]
        mov rdx, 0
        jmp _exit
    _exit:
        pop rbp
        ret