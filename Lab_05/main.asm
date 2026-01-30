.386
EXTRN exit: near
EXTRN Read_binary: near
EXTRN PrintHexadecimal: near
EXTRN PowTwo: near


StkSeg SEGMENT PARA STACK 'STACK'
    DB 200h DUP (?)
StkSeg ENDS

PUBLIC PrintString
PUBLIC GetChar
PUBLIC PrintNewLine

PUBLIC num
PUBLIC InputMessage
PUBLIC HexMessage
PUBLIC PowMessage
PUBLIC PowError
PUBLIC len
PUBLIC buffer
PUBLIC Error
PUBLIC buf_tmp


OPTION segment:use16

DataS SEGMENT PARA public 'DATA'
    Menu         DB 13, 10
                 DB '1. Enter unsigned binary number: '
                 DB 0, 13, 10
                 DB '2. Print unsigned decimal number: '
                 DB 0, 13, 10
                 DB '3. Print short signed hex number: '
                 DB 0, 13, 10
                 DB '4. Find the required pow of 2: '
                 DB 0, 13, 10
                 DB '0. Exit $'

    EnterMessage DB 13, 10, 'Enter the required option: $'

    InputMessage DB 13, 10, 'Enter the binary number: $'

    OnInputMessage DB 13, 10, 'You have entered num: $'
    ToDecimalEnter DB 13, 10, 'In binary this number equals: $'

    HexMessage DB 13, 10, 'The 8-byte num is : $'

    PowMessage DB 13, 10, 'The reqired pow of 2 is: $'
    PowError DB 13, 10, 'Cannot calculate for zero $'

    com DB 0  ; изменено на слово (2 байта)
    num DW 0
    F_arr        DW 5 DUP (0)
    buf_tmp db 16 dup(?)
    buffer db 16 dup(?)
    len DW 16

    ErrorMessage DB 13, 10, 'Wrong option! $'
    Error  DB 13, 10, 'ERROR! $'

DataS ENDS

Code SEGMENT para public 'CODE'
    ASSUME CS:Code, DS:DataS, SS:StkSeg

; Процедуры для печати строк, символов и новой строки
PrintString PROC
    mov    AH, 9
    int    21h
    ret
PrintString ENDP

PrintNewLine PROC
    mov    DL, 13
    call   PrintChar
    mov    DL, 10
    call   PrintChar
    ret
PrintNewLine ENDP

PrintChar PROC
    mov    AH, 2
    int    21h
    ret
PrintChar ENDP

GetChar PROC
    mov    AH, 1
    int    21h
    ret
GetChar ENDP



PrintDecimal PROC
    ; Здесь передаем число через регистры: ax для вывода
    ; Если значение в AX равно 0, сразу выводим 0
    cmp     ax, 0
    je      print_zero

    ; Начинаем цикл для вывода чисел
    mov     bx, 10           ; Основание системы счисления (десятичное)
    xor     cx, cx           ; Очищаем остаток, который будет хранить цифры

decimal_loop:
    xor     dx, dx           ; Очищаем dx (остаток от деления)
    div     bx               ; AX / 10, результат в AX, остаток в DX
    add     dl, '0'          ; Преобразуем остаток в символ
    push    dx               ; Сохраняем символ в стеке
    inc     cx               ; Увеличиваем счетчик символов
    test    ax, ax           ; Проверяем, если результат деления == 0
    jnz     decimal_loop     ; Если не ноль, продолжаем делить

    ; Выводим символы из стека (цифры числа)
print_decimal:
    pop     dx               ; Извлекаем символ из стека
    mov     ah, 2
    int     21h              ; Выводим символ
    loop    print_decimal    ; Повторяем для всех цифр

    ret

print_zero:
    mov     dl, '0'          ; Если num == 0, выводим 0
    mov     ah, 2
    int     21h              ; Выводим символ
    ret
PrintDecimal ENDP



; Процедура для вывода буфера
PrintBuffer PROC
    mov    DX, OFFSET OnInputMessage
    call   PrintString

    mov ax, [num]

    call PrintDecimal
    call PrintNewLine

    mov    DX, OFFSET ToDecimalEnter
    call   PrintString

    mov DI, OFFSET buffer
    mov    cx, [len]
print_loop:
    mov DL, [DI]
    add DL, '0'
    call PrintChar
    inc DI
    loop    print_loop        ; Повторяем цикл

print_done:
    ret
PrintBuffer ENDP








main:        
    mov    AX, DataS
    mov    DS, AX

    ; Заполняем массив функций
    mov    f_arr[0], exit
    mov    f_arr[2], Read_binary
    mov    f_arr[4], PrintBuffer
    mov    f_arr[6], PrintHexadecimal
    mov    f_arr[8], PowTwo

main_loop:   
    mov    DX, OFFSET Menu
    call   PrintString
    mov    DX, OFFSET EnterMessage
    call   PrintString

    call   GetChar
    sub    AL, '0'
    mov    [com], AL

    cmp    [com], 0
    jl     ErrorOption
    cmp    [com], 4
    jg     ErrorOption

    mov al, [com]
    mov dl, 2
    mul dl
    mov bx, ax
    call f_arr[bx] 

    jmp    main_loop

ErrorOption: 
    mov    DX, OFFSET ErrorMessage
    call   PrintString

    jmp    main_loop

Code ENDS
END main
