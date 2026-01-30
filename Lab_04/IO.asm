PUBLIC PrintString, PrintNewLine, PrintChar, GetChar

Code SEGMENT para public 'CODE'
    assume CS:Code

PrintString PROC
    mov AH, 9
    int 21h
    ret
PrintString ENDP

PrintNewLine PROC
    mov DL, 13
    call PrintChar
    mov DL, 10
    call PrintChar
    ret
PrintNewLine ENDP

PrintChar PROC
    mov AH, 2
    int 21h
    ret
PrintChar ENDP

GetChar PROC
    mov AH, 1
    int 21h
    ret
GetChar ENDP

Code ENDS
END
