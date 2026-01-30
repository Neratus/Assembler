EXTRN hello: near       
PUBLIC num

StkSeg SEGMENT PARA STACK 'STACK'
    DB 200h DUP (?)
StkSeg ENDS

SD1 SEGMENT para public 'DATA'
    num db 0             
SD1 ENDS

CODE SEGMENT para public 'CODE'
    assume CS:CODE, DS:SD1

main:
    mov ax, SD1
    mov ds, ax

    mov ah, 1             
    int 21h          

    mov [num], al

    mov dl, 10            
    mov ah, 2           
    int 21h

    call hello

CODE ENDS
END main
