.386
EXTRN num: word
EXTRN buffer: byte

PUBLIC PowTwo

EXTRN PrintString: near , PrintChar: near, PrintNewLine: near, GetChar: near
EXTRN PrintDecimal: near

EXTRN PowMessage: byte
EXTRN PowError: byte

OPTION segment:use16
Code SEGMENT PARA PUBLIC 'CODE'
    assume CS:Code

PowTwo PROC
    ; Печать новой строки

    mov dx, OFFSET PowMessage
    call PrintString
    
    mov ax, [num]            ; Загружаем число из переменной num
    cmp ax, 0                 ; Если число равно 0
    je  is_zero               ; Переходим к обработке нуля

    ; Считаем степень двойки, используя побитовый сдвиг
    mov bx, 0                 ; Счетчик степени двойки (позиция первого нуля)
    mov si, OFFSET [buffer + 15]   ; Указатель на начало буфера

    mov cx, 16                ; Читаем 16 бит из буфера
count_bit_loop:
    mov al, [si]              ; Загружаем очередной бит из буфера
    cmp al, 1               ; Проверяем, если это ноль
    je  found_one           ; Если ноль, то нашли нужную степень
    inc bx                    ; Иначе увеличиваем степень двойки (позицию)
    dec si                    ; Переходим к следующему биту
    loop count_bit_loop       ; Повторяем цикл, пока не обработаем все биты
    
    call found_one        
    ret 

found_one:
    ; Печатаем позицию первого нуля (первый ноль - это степень двойки)
    mov ax, bx                ; Сохраняем позицию первого нуля в ax
    call PrintDecimal         ; Выводим степень двойки
    ret

is_zero:
    ; Если число равно 0, то выводим сообщение об ошибке
    mov dx, OFFSET PowError
    call PrintString
    ret
PowTwo ENDP


Code ENDS
END