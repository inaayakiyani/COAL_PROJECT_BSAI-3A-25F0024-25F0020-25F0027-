draw_map_tile:
    mov byte [flip_x], 0
    mov bx, 16

    cmp al, T_GROUND_TOP
    je .t_gtop
    cmp al, T_GROUND_DEEP
    je .t_gdeep
    cmp al, T_BRICK
    je .t_brick
    cmp al, T_QBLOCK_COIN
    je .t_qblock
    cmp al, T_QBLOCK_MUSH
    je .t_qblock
    cmp al, T_USED
    je .t_used
    cmp al, T_PIPE_TL
    je .t_ptl
    cmp al, T_PIPE_TR
    je .t_ptr
    cmp al, T_PIPE_BL
    je .t_pbl
    cmp al, T_PIPE_BR
    je .t_pbr
    cmp al, T_STONE
    je .t_stone
    cmp al, T_POLE_TOP
    je .t_ptop
    cmp al, T_POLE
    je .t_pole
    cmp al, T_COIN
    je .t_coin
    ret

.t_gtop:
    mov si, spr_ground_top
    jmp .blit
.t_gdeep:
    mov si, spr_ground_deep
    jmp .blit
.t_brick:
    mov si, spr_brick
    jmp .blit
.t_qblock:
    mov ax, [global_frame]
    shr ax, 1
    shr ax, 1
    and ax, 3
    cmp al, 1
    je .qb1
    cmp al, 2
    je .qb2
    mov si, spr_qblock_0
    jmp .blit
.qb1:
    mov si, spr_qblock_1
    jmp .blit
.qb2:
    mov si, spr_qblock_2
    jmp .blit
.t_used:
    mov si, spr_used_block
    jmp .blit
.t_ptl:
    mov si, spr_pipe_tl
    jmp .blit
.t_ptr:
    mov si, spr_pipe_tr
    jmp .blit
.t_pbl:
    mov si, spr_pipe_bl
    jmp .blit
.t_pbr:
    mov si, spr_pipe_br
    jmp .blit
.t_stone:
    mov si, spr_stone
    jmp .blit
.t_ptop:
    mov si, spr_pole_top
    jmp .blit
.t_pole:
    mov si, spr_pole
    jmp .blit
.t_coin:
    mov ax, [global_frame]
    shr ax, 1
    shr ax, 1
    and ax, 3
    cmp al, 1
    je .cn1
    cmp al, 2
    je .cn2
    cmp al, 3
    je .cn1
    mov si, spr_coin_0
    jmp .blit
.cn1:
    mov si, spr_coin_1
    jmp .blit
.cn2:
    mov si, spr_coin_2
.blit:
    call blit_sprite_clipped
    ret
