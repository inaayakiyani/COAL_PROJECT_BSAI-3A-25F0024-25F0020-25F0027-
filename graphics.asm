; =========================================================================
; GRAPHICS AND RENDERING PROCEDURES
; Extracted unchanged from main.asm.
; =========================================================================

update_camera:
    mov ax, [player_x]
    cmp ax, 160
    jbe .done
    sub ax, 160
    cmp ax, MAX_CAMERA_X
    jbe .chk_forward
    mov ax, MAX_CAMERA_X
.chk_forward:
    cmp ax, [camera_x]
    jbe .done
    mov [camera_x], ax
.done:
    ret

blit_buffer:
    mov dx, 03DAh
.wait_end:
    in al, dx
    test al, 08h
    jnz .wait_end
.wait_start:
    in al, dx
    test al, 08h
    jz .wait_start

    push ds
    push es
    mov ax, [buffer_seg]
    mov ds, ax
    mov ax, 0A000h
    mov es, ax
    xor si, si
    xor di, di
    mov cx, 32000
    rep movsw
    pop es
    pop ds
    ret

fill_rect:
    push ax
    push bx
    push cx
    push dx
    push di
    push es

    mov di, [buffer_seg]
    mov es, di

    push ax
    mov ax, bx
    mov di, 320
    push dx
    mul di
    pop dx
    pop di
    add di, ax

    mov al, [fill_col]
    mov bx, 320
    sub bx, cx

.rloop:
    push cx
    rep stosb
    add di, bx
    pop cx
    dec dx
    jnz .rloop

    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

render_play_frame:
    call render_world_scene
    call draw_hud
    call blit_buffer
    ret

render_world_scene:
    mov ax, [buffer_seg]
    mov es, ax

    ; Fill sky (Y = 16..191)
    mov di, 16 * 320
    mov ax, 2020h
    mov cx, (176 * 320) / 2
    rep stosw

    ; Bottom 8 pixels pure black (Y = 192..199)
    mov di, 192 * 320
    mov ax, 1F1Fh
    mov cx, (8 * 320) / 2
    rep stosw

    call draw_background_scenery

    mov ax, [camera_x]
    mov cl, 4
    shr ax, cl
    mov [vis_col_start], ax
    add ax, 21
    cmp ax, MAP_COLS
    jle .cols_ok
    mov ax, MAP_COLS
.cols_ok:
    mov [vis_col_end], ax

    mov word [cur_row], 1
.tile_row_loop:
    mov ax, [cur_row]
    cmp ax, MAP_ROWS
    jl .do_tile_row
    jmp near .draw_castle
.do_tile_row:
    mov bx, [vis_col_start]
    mov [cur_col], bx
.tile_col_loop:
    mov bx, [cur_col]
    cmp bx, [vis_col_end]
    jge .next_tile_row

    mov ax, [cur_row]
    mov cl, MAP_COLS
    mul cl
    add ax, bx
    mov si, ax
    mov al, [work_level_map + si]
    cmp al, T_EMPTY
    je .next_tile_col

    mov dx, bx
    mov cl, 4
    shl dx, cl
    sub dx, [camera_x]
    mov [draw_x], dx

    mov dx, [cur_row]
    shl dx, cl
    mov [draw_y], dx

    call draw_map_tile

.next_tile_col:
    inc word [cur_col]
    jmp .tile_col_loop
.next_tile_row:
    inc word [cur_row]
    jmp near .tile_row_loop

.draw_castle:
    call draw_end_castle

    mov ax, FLAGPOLE_X - 12
    sub ax, [camera_x]
    mov [draw_x], ax
    mov ax, [flag_y]
    mov [draw_y], ax
    mov si, spr_flag
    mov bx, 16
    mov byte [flip_x], 0
    call blit_sprite_clipped

    cmp byte [popup_coin_timer], 0
    je .draw_mush
    mov ax, [popup_coin_x]
    sub ax, [camera_x]
    mov [draw_x], ax
    mov ax, [popup_coin_y]
    mov [draw_y], ax
    mov si, spr_coin_0
    mov bx, 16
    mov byte [flip_x], 0
    call blit_sprite_clipped

.draw_mush:
    cmp byte [mush_active], 0
    je .draw_particles
    mov ax, [mush_x]
    sub ax, [camera_x]
    mov [draw_x], ax
    mov ax, [mush_y]
    mov [draw_y], ax
    mov si, spr_mushroom
    mov bx, 16
    mov byte [flip_x], 0
    call blit_sprite_clipped

.draw_particles:
    mov si, particles
    mov cx, MAX_PARTICLES
.part_loop:
    cmp byte [si + 0], 0
    je .part_next
    mov ax, [si + 2]
    sub ax, [camera_x]
    cmp ax, 0
    jl .part_next
    cmp ax, 315
    jg .part_next
    mov bx, [si + 4]
    cmp bx, HUD_H
    jl .part_next
    cmp bx, PLAY_BOTTOM_Y - 4
    jg .part_next
    push cx
    mov cx, 4
    mov dx, 4
    mov byte [fill_col], 22
    call fill_rect
    pop cx
.part_next:
    add si, PARTICLE_SZ
    loop .part_loop

    call draw_all_enemies
    call draw_mario_sprite
    ret

draw_background_scenery:
    mov si, cloud_positions
    mov cx, 6
.cloud_loop:
    lodsw
    mov bx, [camera_x]
    shr bx, 1
    sub ax, bx
    mov [draw_x], ax
    lodsw
    mov [draw_y], ax
    push cx
    push si
    call draw_cloud_cluster
    pop si
    pop cx
    loop .cloud_loop

    mov si, hill_positions
    mov cx, 4
.hill_loop:
    lodsw
    sub ax, [camera_x]
    mov [draw_x], ax
    push cx
    push si
    call draw_scenic_hill
    pop si
    pop cx
    loop .hill_loop

    mov si, bush_positions
    mov cx, 5
.bush_loop:
    lodsw
    sub ax, [camera_x]
    mov [draw_x], ax
    push cx
    push si
    call draw_scenic_bush
    pop si
    pop cx
    loop .bush_loop
    ret

draw_cloud_cluster:
    mov si, spr_cloud_l
    mov bx, 16
    mov byte [flip_x], 0
    call blit_sprite_clipped
    add word [draw_x], 16
    mov si, spr_cloud_m
    call blit_sprite_clipped
    add word [draw_x], 16
    mov si, spr_cloud_r
    call blit_sprite_clipped
    ret

draw_scenic_hill:
    mov word [draw_y], 128
    mov si, spr_hill_tl
    mov bx, 16
    mov byte [flip_x], 0
    call blit_sprite_clipped
    add word [draw_x], 16
    mov si, spr_hill_tr
    call blit_sprite_clipped
    sub word [draw_x], 16
    mov word [draw_y], 144
    mov si, spr_hill_bl
    call blit_sprite_clipped
    add word [draw_x], 16
    mov si, spr_hill_br
    call blit_sprite_clipped
    ret

draw_scenic_bush:
    mov word [draw_y], 144
    mov si, spr_bush_l
    mov bx, 16
    mov byte [flip_x], 0
    call blit_sprite_clipped
    add word [draw_x], 16
    mov si, spr_bush_r
    call blit_sprite_clipped
    ret

draw_end_castle:
    mov ax, 912
    sub ax, [camera_x]
    cmp ax, 320
    jge .done
    cmp ax, -48
    jle .done

    mov [draw_x], ax
    mov word [draw_y], 128
    mov si, spr_brick
    mov bx, 16
    mov byte [flip_x], 0
    call blit_sprite_clipped
    add word [draw_x], 16
    call blit_sprite_clipped
    add word [draw_x], 16
    call blit_sprite_clipped

    sub word [draw_x], 32
    mov word [draw_y], 144
    call blit_sprite_clipped
    add word [draw_x], 16
    mov si, spr_castle_door
    call blit_sprite_clipped
    add word [draw_x], 16
    mov si, spr_brick
    call blit_sprite_clipped

    sub word [draw_x], 32
    mov word [draw_y], 112
    mov si, spr_battlement
    call blit_sprite_clipped
    add word [draw_x], 16
    call blit_sprite_clipped
    add word [draw_x], 16
    call blit_sprite_clipped
.done:
    ret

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

draw_all_enemies:
    mov di, enemies
    mov cx, MAX_ENEMIES
.loop:
    cmp byte [di + 0], EN_NONE
    jne .active
    jmp near .next
.active:
    mov ax, [di + 2]
    sub ax, [camera_x]
    cmp ax, -16
    jge .chk_r
    jmp near .next
.chk_r:
    cmp ax, 320
    jl .pos_ok
    jmp near .next
.pos_ok:
    mov [draw_x], ax
    mov ax, [di + 5]
    mov [draw_y], ax

    mov byte [flip_x], 0
    cmp byte [di + 14], 0
    jle .dir_set
    mov byte [flip_x], 1
.dir_set:
    cmp byte [di + 0], EN_GOOMBA
    jne .koopa

    cmp byte [di + 1], ES_FLAT
    je .g_flat
    test byte [di + 13], 04h
    jnz .g_walk2
    mov si, spr_goomba_0
    jmp .draw_e
.g_walk2:
    mov si, spr_goomba_1
    jmp .draw_e
.g_flat:
    mov si, spr_goomba_flat
    mov byte [flip_x], 0
    jmp .draw_e

.koopa:
    mov al, [di + 1]
    cmp al, ES_SHELL_IDLE
    je .k_shell
    cmp al, ES_SHELL_MOVE
    je .k_shell_spin
    test byte [di + 13], 04h
    jnz .k_walk2
    mov si, spr_koopa_0
    jmp .draw_e
.k_walk2:
    mov si, spr_koopa_1
    jmp .draw_e
.k_shell_spin:
    test byte [di + 13], 02h
    jnz .k_shell_alt
.k_shell:
    mov si, spr_koopa_shell
    mov byte [flip_x], 0
    jmp .draw_e
.k_shell_alt:
    mov si, spr_koopa_shell2
    mov byte [flip_x], 0

.draw_e:
    push cx
    push di
    mov bx, 16
    call blit_sprite_clipped
    pop di
    pop cx

.next:
    add di, ENEMY_STRUCT_SZ
    dec cx
    jz .done
    jmp near .loop
.done:
    ret

draw_mario_sprite:
    cmp byte [invuln_timer], 0
    je .visible
    test byte [invuln_timer], 02h
    jz .visible
    ret

.visible:
    mov ax, [player_x]
    sub ax, [camera_x]
    mov [draw_x], ax
    mov ax, [player_y]
    mov [draw_y], ax

    mov byte [flip_x], 0
    cmp byte [facing_dir], 0
    jge .dir_ok
    mov byte [flip_x], 1
.dir_ok:
    cmp byte [game_state], ST_DYING
    je .small_die

    cmp byte [power_state], 1
    je .super_mario

    mov al, [mario_anim]
    cmp al, 0
    je .sm_stand
    cmp al, 1
    je .sm_walk1
    cmp al, 2
    je .sm_walk2
    cmp al, 3
    je .sm_walk1
    mov si, spr_mario_s_jump
    jmp .blit_sm
.sm_stand:
    mov si, spr_mario_s_stand
    jmp .blit_sm
.sm_walk1:
    mov si, spr_mario_s_walk1
    jmp .blit_sm
.sm_walk2:
    mov si, spr_mario_s_walk2
    jmp .blit_sm
.small_die:
    mov si, spr_mario_s_die
    mov byte [flip_x], 0
.blit_sm:
    mov bx, 16
    call blit_sprite_clipped
    ret

.super_mario:
    mov al, [mario_anim]
    cmp al, 0
    je .bg_stand
    cmp al, 1
    je .bg_walk1
    cmp al, 2
    je .bg_walk2
    cmp al, 3
    je .bg_walk1
    mov si, spr_mario_b_jump
    jmp .blit_bg
.bg_stand:
    mov si, spr_mario_b_stand
    jmp .blit_bg
.bg_walk1:
    mov si, spr_mario_b_walk1
    jmp .blit_bg
.bg_walk2:
    mov si, spr_mario_b_walk2
.blit_bg:
    mov bx, 32
    call blit_sprite_clipped
    ret

blit_sprite_clipped:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov ax, [buffer_seg]
    mov es, ax

    mov [spr_h], bx
    mov [spr_ptr], si
    mov word [spr_row_idx], 0

.row_loop:
    mov ax, [spr_row_idx]
    cmp ax, [spr_h]
    jae .done

    mov dx, [draw_y]
    add dx, ax
    cmp dx, HUD_H
    jl .next_row
    cmp dx, PLAY_BOTTOM_Y
    jge .done

    push ax
    mov ax, dx
    mov di, 320
    mul di
    mov di, ax
    pop ax

    mov bx, ax
    shl bx, 1
    shl bx, 1
    shl bx, 1
    shl bx, 1
    add bx, [spr_ptr]

    xor cx, cx
.col_loop:
    cmp cx, 16
    jae .next_row

    mov ax, [draw_x]
    add ax, cx
    cmp ax, 0
    jl .next_col
    cmp ax, SCREEN_W
    jge .next_row

    push di
    add di, ax

    mov si, cx
    cmp byte [flip_x], 1
    jne .read_px
    mov si, 15
    sub si, cx
.read_px:
    mov al, [bx + si]
    or al, al
    jz .skip_px
    mov [es:di], al
.skip_px:
    pop di
.next_col:
    inc cx
    jmp .col_loop

.next_row:
    inc word [spr_row_idx]
    jmp .row_loop

.done:
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =========================================================================
; FIXED TOP 16-PIXEL PROFESSIONAL HUD (Y = 0..15)
; =========================================================================

.draw_time_normal:
    mov bl, 8
.draw_time_val:
    mov dh, 1
    mov dl, 23
    mov cx, 3
    call draw_uint_padded
.skip_time_blink:

    mov dh, 1
    mov dl, 29
    mov bl, 8
    mov si, hud_val_x
    call print_at_color

    mov dh, 1
    mov dl, 30
    mov bl, 12
    xor ax, ax
    mov al, [lives]
    mov cx, 2
    call draw_uint_padded

    mov word [draw_x], 282
    mov word [draw_y], 4
    mov si, spr_heart_full
    cmp byte [game_state], ST_DYING
    jne .draw_h1
    mov si, spr_heart_empty
.draw_h1:
    call blit_8x8_hud

    mov word [draw_x], 294
    mov word [draw_y], 4
    mov si, spr_heart_empty
    cmp byte [power_state], 1
    jne .draw_h2
    mov si, spr_heart_full
.draw_h2:
    call blit_8x8_hud
    ret


.rloop:
    mov cx, 8
.cloop:
    lodsb
    or al, al
    jz .skip
    mov [es:di], al
.skip:
    inc di
    loop .cloop
    add di, 312
    dec dx
    jnz .rloop

    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop ax
    ret

; =========================================================================
; BIOS 8x8 TEXT & NUMBER RENDERING INTO OFF-SCREEN BUFFER
; =========================================================================
print_at_color:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    push ds
    push es

    mov [text_color], bl
    xor ax, ax
    mov al, dl
    shl ax, 1
    shl ax, 1
    shl ax, 1
    mov [text_x], ax

    xor ax, ax
    mov al, dh
    shl ax, 1
    shl ax, 1
    shl ax, 1
    mov [text_y], ax

    mov ax, [cs:buffer_seg]
    mov ds, ax
    mov ax, [cs:font_seg]
    mov es, ax

.char_loop:
    cmp word [cs:text_x], 312
    ja .done
    mov al, [cs:si]
    or al, al
    jz .done
    inc si

    xor ah, ah
    shl ax, 1
    shl ax, 1
    shl ax, 1
    add ax, [cs:font_off]
    mov bp, ax

    mov ax, [cs:text_y]
    mov bx, 320
    mul bx
    add ax, [cs:text_x]
    mov di, ax

    mov byte [cs:text_rows], 8
.glyph_row:
    mov dl, [es:bp]
    inc bp
    mov ah, [cs:text_color]
    mov cx, 8
.glyph_px:
    shl dl, 1
    jnc .skip_px
    mov [ds:di], ah
.skip_px:
    inc di
    loop .glyph_px
    add di, 312
    dec byte [cs:text_rows]
    jnz .glyph_row

    add word [cs:text_x], 8
    jmp .char_loop

.done:
    pop es
    pop ds
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_shadowed:
    push bx
    push si
    mov bl, 4
    call print_at_color
    pop si
    pop bx
    call print_at_color
    ret


.div_loop:
    xor dx, dx
    div bx
    add dl, '0'
    mov [di], dl
    dec di
    loop .div_loop

    mov dh, [num_row]
    mov dl, [num_col]
    mov bl, [num_color]
    mov si, num_buf
    call print_at_color

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


.div32_loop:
    push cx
    mov cx, ax
    mov ax, dx
    xor dx, dx
    div bx
    xchg ax, cx
    div bx
    add dl, '0'
    mov [di], dl
    dec di
    mov dx, cx
    pop cx
    loop .div32_loop

    mov dh, [num_row]
    mov dl, [num_col]
    mov bl, [num_color]
    mov si, num_buf
    call print_at_color

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =========================================================================
; PROFESSIONAL UI SCREENS (TITLE, CONTROLS, PAUSE, LIFE LOST, WIN, GAME OVER)
; =========================================================================
draw_framed_panel:
    mov byte [fill_col], 4
    call fill_rect

    inc ax
    inc bx
    sub cx, 2
    sub dx, 2
    mov byte [fill_col], 17
    call fill_rect

    add ax, 2
    add bx, 2
    sub cx, 4
    sub dx, 4
    mov byte [fill_col], 33
    call fill_rect
    ret

render_lifelost_screen:
    mov ax, [buffer_seg]
    mov es, ax
    xor di, di
    mov ax, 1F1Fh
    mov cx, 32000
    rep stosw

    call draw_hud

    mov dh, 9
    mov dl, 15
    mov bl, 8
    mov si, str_world_11
    call print_at_color

    mov word [draw_x], 136
    mov word [draw_y], 92
    mov si, spr_mario_s_stand
    mov bx, 16
    mov byte [flip_x], 0
    call blit_sprite_clipped

    mov dh, 12
    mov dl, 20
    mov bl, 8
    mov si, hud_val_x
    call print_at_color

    mov dh, 12
    mov dl, 22
    mov bl, 12
    xor ax, ax
    mov al, [lives]
    mov cx, 2
    call draw_uint_padded

    call blit_buffer
    ret
