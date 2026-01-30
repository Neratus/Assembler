EXTRN PrintString: near , PrintChar: near, PrintNewLine: near, GetChar: near

StkSeg SEGMENT PARA STACK 'STACK'
    DB 200h DUP (?)
StkSeg ENDS

DataS SEGMENT WORD 'DATA'
    StringMessage DB 13, 10, 'Enter the number of strings of the matrix (max 9): $'
    ColomnMessage DB 13, 10, 'Enter the number of columns of the matrix (max 9): $'
    MatrixMessage DB 13, 10, 'Enter matrix:  $'
    ResultMessage DB 13, 10, 'Result:  $'
    ErrorMessage DB 13, 10, 'Wrong size of matrix! $'

    Matrix DB 81 DUP (?)

    NumRows DB 0
    NumCols DB 0
    TotalElements DW 0
DataS ENDS

Code SEGMENT para public 'CODE'
    ASSUME CS:Code, DS:DataS


InputMatrix PROC
    mov DI, OFFSET Matrix
    mov BL, [NumRows]
    mov BH, [NumCols]

InputRows:
    mov DX, OFFSET MatrixMessage
    call PrintString

    mov CL, [NumCols]
InputColumns:
    call GetChar
    mov [DI], AL
    inc DI
    loop InputColumns

    dec BL
    jnz InputRows

    ret
InputMatrix ENDP

ModMatrix PROC
    mov DI, OFFSET Matrix
    mov BL, [NumCols]
    mov BH, [NumRows]

Process_colomn:
    mov SI, DI
    mov CL, [NumRows]
    xor DX, DX

Process_str:
    mov DL, [SI]
    cmp DL, '0'
    jb NotDigit
    cmp DL, '9'
    ja NotDigit

    jmp CheckNext

NotDigit:
    mov DL, 1
    mov AL, [NumRows]
    cbw
    add SI, AX
    loop Process_str

CheckNext:
    cmp DL, 1
    jz NextColumn

    mov SI, DI
    mov CL, [NumRows]

ReplaceWithStar:
    mov byte ptr [SI], '*'
    mov AL, [NumRows]
    cbw
    add SI, AX
    loop ReplaceWithStar

NextColumn:
    inc DI
    dec BL
    jnz Process_colomn

    ret
ModMatrix ENDP

DispMsg:
    mov AX, DataS 
    mov DS, AX 

    mov DX, OFFSET StringMessage
    call PrintString

    call GetChar
    sub AL, '0'
    mov [NumRows], AL

    cmp [NumRows], 1         
    jl InvalidSize   
       
    cmp [NumRows], 10      
    jg InvalidSize          

    mov DX, OFFSET ColomnMessage
    call PrintString

    call GetChar
    sub AL, '0'
    mov [NumCols], AL

    cmp [NumCols], 1         
    jl InvalidSize          
    cmp [NumCols], 10       
    jg InvalidSize  

    mov AL, [NumRows]
    mov CL, [NumCols]

    mov AX, 0
    mov AL, [NumRows]
    mul CL

    mov [TotalElements], AX

    call InputMatrix

    call ModMatrix

    mov DX, OFFSET ResultMessage
    call PrintString

    call PrintNewLine

    mov BL, [NumRows]
    mov BH, [NumCols]
    mov DI, OFFSET Matrix

PrintMatrixRows:
    mov CL, [NumCols]
PrintMatrixColumns:
    mov DL, [DI]
    call PrintChar
    inc DI
    loop PrintMatrixColumns

    call PrintNewLine

    dec BL
    jnz PrintMatrixRows

    mov AH, 4Ch
    int 21h

InvalidSize:
    mov DX, OFFSET ErrorMessage
    call PrintString
    mov AH, 4Ch
    int 21h

Code ENDS
END DispMsg
