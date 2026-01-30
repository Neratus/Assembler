PUBLIC exit

Code SEGMENT PARA PUBLIC 'CODE'
    assume CS:Code

exit PROC near
    mov    AH, 4Ch
    int    21h
exit ENDP

Code ENDS
END