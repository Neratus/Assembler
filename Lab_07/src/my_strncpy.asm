section .text
global _my_strncpy

_my_strncpy:
    ; rdi - dest
    ; rsi - src
    ; rdx - count

    push rbx               
    mov rcx, rdx          
    inc rcx                 

    mov rbx, rdi          

    cmp rdi, rsi            
    ja copy_from_the_end   
copy_at_first:
    rep movsb              
    jmp finish

copy_from_the_end:
    add rdi, rcx
    add rsi, rcx
    dec rdi
    dec rsi

    std                   
    rep movsb
    cld                    

finish:
    mov rax, rbx           
    pop rbx
    ret
