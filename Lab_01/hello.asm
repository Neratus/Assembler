.MODEL TINY
.STACK 100h

.DATA
MSG  DB  "Hello, World!", 0Dh, 0Ah, '$'

.CODE
START:
    MOV  AH, 09h
    MOV  DX, OFFSET MSG
    INT  21h

    MOV  AH, 4Ch
    INT  21h

END START
