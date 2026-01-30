EXTRN num: word
EXTRN buffer: byte
EXTRN buf_tmp: byte
EXTRN len: word
EXTRN InputMessage: byte
EXTRN Error: byte

EXTRN PrintString: near
EXTRN GetChar: near
EXTRN PrintNewLine: near

PUBLIC Read_binary


Code SEGMENT PARA PUBLIC 'CODE'
    assume CS:Code

BinaryToDecimal PROC
    mov DI, OFFSET buffer
    mov    AX, 0               ; Обнуляем AX, где будем хранить результат (num)
    mov    CX, [len]              ; Количество битов

convert_loop:
    mov    BL, [DI]            ; Загружаем текущий символ из buffer
    shl    AX, 1               ; Сдвигаем результат влево (умножаем на 2)
    or     AX, BX              ; Добавляем текущий бит к числу
    inc    DI                  ; Переходим к следующему символу в буфере
    loop   convert_loop        ; Повторяем для всех битов

    mov    [num], AX           ; Сохраняем результат в num

    ret
BinaryToDecimal ENDP

Read_binary PROC
    mov    DX, OFFSET InputMessage
    call   PrintString

    mov DI, OFFSET [buffer]
    mov [len], 16
    mov    cx, [len]     

input_loop:
    call GetChar
    cmp    al, 0Dh     ; если нажата Enter (код 0Dh), прекращаем ввод
    je     end_p       ; завершаем ввод

    ; Проверяем, что введен правильный символ (0 или 1)
    cmp    al, '0'
    je     valid_input
    cmp    al, '1'
    je     valid_input

    ; Если не 0 и не 1, выводим ошибку
    call    err_inp
    ret

mov    DX, OFFSET InputMessage
call   PrintString

valid_input:
    sub AL, '0'
    mov [DI], AL
    inc DI
    loop   input_loop

    call end_p
    ret

err_inp:
    mov    DX, OFFSET Error
    call   PrintString
    ret

end_p:
    call PrintNewLine
    call BinaryToDecimal
    ret
Read_binary ENDP

Code ENDS
END


