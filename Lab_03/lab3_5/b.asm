EXTRN num: byte          

PUBLIC hello             

CODE SEGMENT para public 'CODE'
    assume CS:CODE

hello:

    add [num], '1'

    mov dl, [num]        
    mov ah, 2             
    int 21h   
    
    mov ax, 4C00h         
    int 21h

CODE ENDS
END
