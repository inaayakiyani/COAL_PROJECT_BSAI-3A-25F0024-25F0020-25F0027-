; Module 5: Frame Buffer and Block Operations

; Allocate 64 KB for frame buffer
; Input: None
; Output: buffer_seg and CF status

AllocFrameBuffer:
    push ax
    push bx

    mov bx, 1000h
    mov ah, 48h
    int 21h

    jc .done
    mov [cs:buffer_seg], ax
.done:
    pop bx
    pop ax
    ret

; Clear the complete frame buffer
; Input: AX = two copies of the palette index
; Registers and flags: Preserved

ClearFrame:
    pushf
    push cx
    push di
    push es

    mov di, [cs:buffer_seg]
    mov es, di

    xor di, di
    mov cx, (320 * 200) / 2

    cld
    rep stosw

    pop es
    pop di
    pop cx
    popf
    ret

; Copy frame buffer to VGA memory
; Input: buffer_seg
; Output: Frame displayed on screen
; Registers: Preserved

CopyFrame:
    pushf
    push ax
    push cx
    push si
    push di
    push ds
    push es

    mov ax, [cs:buffer_seg]
    mov ds, ax

    mov ax, 0A000h
    mov es, ax

    xor si, si
    xor di, di
    mov cx, (320 * 200) / 2

    cld
    rep movsw

    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop ax
    popf
    ret
