.386
.model flat, stdcall
option casemap:none

include \masm32\include\windows.inc
include \masm32\include\user32.inc
include \masm32\include\kernel32.inc
include \masm32\include\gdi32.inc
include \masm32\include\masm32.inc

includelib \masm32\lib\user32.lib
includelib \masm32\lib\kernel32.lib
includelib \masm32\lib\gdi32.lib
includelib \masm32\lib\masm32.lib

; 2147483647
; константы для ID элементов
IDC_NUM    = 1001
IDC_POWER  = 1002
IDC_BUTTON = 1003
IDC_RESULT = 1004

WinMain PROTO :DWORD,:DWORD,:DWORD,:DWORD

.data
StaticClass db "STATIC",0
EditClass   db "EDIT",0
ButtonClass db "BUTTON",0
ClassName   db "PowerCalcClass",0
AppTitle    db "Calculator",0
LabelNum    db "Number:",0
LabelPower  db "Power:",0
ButtonText  db "Calculate",0
ResultText  db "Result: ",0
ErrorText   db "Error!",0
FormatStr   db "%d^%d = %d",0
MaxValue    dd 2147483647

.data?
hInstance   HINSTANCE ?
hEditNum    HWND ?
hEditPower  HWND ?
hStatic     HWND ?

.code
start:
    invoke GetModuleHandle, NULL
    mov hInstance, eax
    invoke WinMain, hInstance, NULL, NULL, SW_SHOWDEFAULT
    invoke ExitProcess, eax

Power proc num:DWORD, pwr:DWORD
    mov eax, 1
    mov ecx, pwr
    .if ecx == 0
        ret
    .endif
    
    .if num == 1
        ret
    .endif
    
    .if ecx == 1
        mov eax, num
        ret
    .endif
    
    PowerLoop:
        imul eax, num
        jo PowerOverflow
        loop PowerLoop
    ret
    
    PowerOverflow:
        mov eax, 0
        ret
Power endp

WinMain proc hInst:HINSTANCE, hPrevInst:HINSTANCE, CmdLine:LPSTR, CmdShow:DWORD
    LOCAL wc:WNDCLASSEX
    LOCAL msg:MSG
    LOCAL hwnd:HWND
    
    mov wc.cbSize, sizeof WNDCLASSEX
    mov wc.style, CS_HREDRAW or CS_VREDRAW
    mov wc.lpfnWndProc, offset WndProc
    mov wc.cbClsExtra, 0
    mov wc.cbWndExtra, 0
    push hInst
    pop wc.hInstance
    mov wc.hbrBackground, COLOR_BTNFACE+1
    mov wc.lpszMenuName, NULL
    mov wc.lpszClassName, offset ClassName
    invoke LoadIcon, NULL, IDI_APPLICATION
    mov wc.hIcon, eax
    mov wc.hIconSm, eax
    invoke LoadCursor, NULL, IDC_ARROW
    mov wc.hCursor, eax
    
    invoke RegisterClassEx, addr wc
    
    invoke CreateWindowEx, 0, addr ClassName, addr AppTitle,
           WS_OVERLAPPEDWINDOW, 100, 100, 400, 250,
           NULL, NULL, hInst, NULL
    mov hwnd, eax
    
    invoke ShowWindow, hwnd, CmdShow
    invoke UpdateWindow, hwnd
    
    .while TRUE
        invoke GetMessage, addr msg, NULL, 0, 0
        .break .if (!eax)
        invoke TranslateMessage, addr msg
        invoke DispatchMessage, addr msg
    .endw
    
    mov eax, msg.wParam
    ret
WinMain endp

WndProc proc hWnd:HWND, uMsg:UINT, wParam:WPARAM, lParam:LPARAM
    LOCAL num:DWORD
    LOCAL pwr:DWORD
    LOCAL res:DWORD
    LOCAL buffer[32]:BYTE
    
    .if uMsg == WM_CREATE
        ; создаем элементы управления
        invoke CreateWindowEx, 0, addr StaticClass, addr LabelNum,
               WS_CHILD or WS_VISIBLE,
               20, 20, 80, 20, hWnd, NULL, hInstance, NULL
               
        invoke CreateWindowEx, WS_EX_CLIENTEDGE, addr EditClass, NULL,
               WS_CHILD or WS_VISIBLE or ES_NUMBER,
               120, 20, 100, 20, hWnd, IDC_NUM, hInstance, NULL
        mov hEditNum, eax
        
        invoke CreateWindowEx, 0, addr StaticClass, addr LabelPower,
               WS_CHILD or WS_VISIBLE,
               20, 50, 80, 20, hWnd, NULL, hInstance, NULL
               
        invoke CreateWindowEx, WS_EX_CLIENTEDGE, addr EditClass, NULL,
               WS_CHILD or WS_VISIBLE or ES_NUMBER,
               120, 50, 100, 20, hWnd, IDC_POWER, hInstance, NULL
        mov hEditPower, eax
        
        invoke CreateWindowEx, 0, addr ButtonClass, addr ButtonText,
               WS_CHILD or WS_VISIBLE or BS_PUSHBUTTON,
               120, 90, 100, 30, hWnd, IDC_BUTTON, hInstance, NULL
               
        invoke CreateWindowEx, 0, addr StaticClass, addr ResultText,
               WS_CHILD or WS_VISIBLE,
               20, 140, 350, 40, hWnd, IDC_RESULT, hInstance, NULL
        mov hStatic, eax
    
    .elseif uMsg == WM_COMMAND
        mov eax, wParam
        .if ax == IDC_BUTTON
            ; получаем число
            invoke GetWindowText, hEditNum, addr buffer, sizeof buffer
            invoke atodw, addr buffer
            mov num, eax
            
            cmp num, 2147483647
            ja NumberTooLarge
            
            ; получаем степень
            invoke GetWindowText, hEditPower, addr buffer, sizeof buffer
            invoke atodw, addr buffer
            mov pwr, eax
            
            .if (eax == 0) && (byte ptr [buffer] != '0')
                invoke SetWindowText, hStatic, addr ErrorText
            .else
                invoke Power, num, pwr
                mov res, eax
                
                .if res == 0 && num != 0 && pwr != 0
                    invoke SetWindowText, hStatic, addr ErrorText
                .else
                    ; форматируем результат
                    invoke wsprintf, addr buffer, addr FormatStr, num, pwr, res
                    invoke SetWindowText, hStatic, addr buffer
                .endif
            .endif
            
            jmp ProcessEnd
            
            NumberTooLarge:
                invoke SetWindowText, hStatic, addr ErrorText
                
            ProcessEnd:
        .endif
        
    .elseif uMsg == WM_DESTROY
        invoke PostQuitMessage, 0
    .else
        invoke DefWindowProc, hWnd, uMsg, wParam, lParam
        ret
    .endif
    
    xor eax, eax
    ret
WndProc endp

end start
