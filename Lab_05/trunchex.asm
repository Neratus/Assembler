EXTRN num: word
EXTRN buffer: byte
EXTRN buf_tmp: byte
EXTRN len: word
EXTRN InputMessage: byte
EXTRN HexMessage: byte
EXTRN Error: byte

EXTRN PrintString: near
EXTRN PrintChar: near
EXTRN PrintNewLine: near


PUBLIC PrintHexadecimal


Code SEGMENT PARA PUBLIC 'CODE'
    assume CS:Code

PrintHexadecimal PROC
    ; Вывод сообщения
    mov dx, OFFSET HexMessage
    call PrintString
	

    mov bx, num                      ; Помещаем наше число в регистр bx

	cmp bx, 7FFFh                       ; Сравниваем с 32767 (макс. положительное для 16 бит) 
										; Если число неотрицательное (первый двоичный разряд равен 0), то не печатаем минус
	jna skip_sign						; Если <= 32767, пропускаем вывод минуса

	mov dl, '-'							; Иначе выводим '-'
	mov ah, 02h
	int 21h

	neg bx                              ; Инвертируем число (делаем положительным), чтобы корректно вывести его hex-представление
										; Без neg вывелось бы технически верный результат, но нечитаемый для человека
										; Под капотом: инвертируем все биты (not bx) + прибавляем 1
	skip_sign:
	mov cl, 12
	ror bx, cl                          ; Циклический сдвиг на 12 бит вправо, чтобы старшие 4 разряда числа оказались в конце числа | Rotate Right
										; Число хранится в обычном формате (младшие биты справа)
										; Чтобы вывести первую цифру, нужно получить доступ к старшим 4 битам, но они находятся слева

	mov cx, 2                           ; Будем выводить 4 цифры (16 бит = 4 hex-цифры), счётчик на 4 итерации
	mov ah, 02h                         ; Выставляем функцию вывода символа

output_digits_loop:
	mov dl, bl                      ; Копируем младшие 4 бита (текущую hex-цифру) в регистр dl, которая содержит часть числа после предыдущих сдвигов
	and dl, 0Fh                     ; Оставляем только последнюю цифру (0x0..0xF) | Побитовое И с 00001111b

	cmp dl, 9                      	; Сравниваем цифру с 9
	ja make_letter					; Если > 9, переходим к обработке букв, делаем в регистре dl код соответствующей буквы, иначе код цифры |
										; | Jump if Above (для беззнаковых чисел) === CF=1 и ZF=0

	add dl, '0'                    	; Получаем в регистре dl код выводимого символа (цифры), цифры 0-9: преобразуем в ASCII ('0'-'9')
	jmp output_digit

make_letter:
		sub dl, 10d					; Буквы A-F: вычитаем 10 (10->0, 11->1, ...)
		add dl, 'A'                 ; И добавляем код 'A', получаем 'A'-'F', код выводимого символа (буквы)

output_digit:
	int 21h                         ; Выводим получившуюся шестнадцатеричную цифру

	mov dx, cx                      ; Сохраняем CX (счётчик цикла) в DX, ведь ror испльзует регистр cl
	mov cl, 4						; Готовимся к сдвигу на 4 бита
	rol bx, cl                      ; Циклический сдвиг влево на 4 бита (следующая шестнадцатеричная цифра теперь стоит в конце числа)
	mov cx, dx                      ; Восстанавливаем CX
		
	loop output_digits_loop
    
	call PrintNewLine

	ret
PrintHexadecimal ENDP
Code ENDS
END
