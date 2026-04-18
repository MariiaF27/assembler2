bits 64 

%ifdef MORE 
    %define DIRECTION jl
%else 
    %define DIRECTION jg
%endif

section .data

    matrix: 
        db 3, 4
        
        db 10, -5, 4, 2
        db  1, 8, -2, 0
        db -3, 1, 6, 5

section .bss 
    sums: resq 256 
    col_ptrs: resq 256
    temp_matrix: resb 65536

section .text   
    global _start

_start:
    movzx r8, byte [matrix]    ; строки
    movzx r9, byte [matrix+1]   ;столбцы

    xor rcx, rcx  ; индекс текущего столбца j

init_ptrs:

    cmp rcx, r9
    jge culc_sums
    ;lea rax, [matrix + 2 + rcx]
    mov rax, matrix
    add rax, 2
    add rax, rcx
    mov rax, rcx
    mov [col_ptrs + rcx * 8], rax
    inc rcx 
    jmp init_ptrs

culc_sums:
    xor rcx, rcx
culc_sums_loop:

    cmp rcx, r9  
    jge init_comb_sort 
 
    xor r10, r10  
    xor rsi, rsi ; i - строки 2

row_loop:

    cmp rsi, r8
    jge save_sums

    ;адрес ячейки
    mov rax, rsi
    mul r9
    add rax, rcx

    movsx rbx, byte [matrix + 2 + rax]
    add r10, rbx

    inc rsi
    jmp row_loop


save_sums:

    mov [sums + rcx * 8], r10
    inc rcx
    jmp culc_sums_loop

init_comb_sort:

    mov r10, r9   ; gap
  ;  mov r11, 1

gap_calculation:

    cmp r10, 1
    jle check_swapped

    imul r10, 10
    mov rax, r10
    xor rdx, rdx
    mov rbx, 13
    div rbx
    mov r10, rax

    test r10, r10
    jnz begining_pass
    mov r10, 1

begining_pass:
    xor r11, r11  ; swapped
    xor rcx, rcx    ; i=0

pass_loop:

    mov r13, rcx
    add r13, r10
    cmp r13, r9
    jge gap_calculation

    mov rax, [sums + rcx * 8]
    mov rbx, [sums + r13 * 8]

    cmp rax, rbx 
    DIRECTION swap_ptrs
    jmp next_pair

swap_ptrs:

    mov [sums + r13 * 8], rax
    mov [sums + rcx * 8], rbx

    mov r14, [col_ptrs + rcx*8]
    mov r15, [col_ptrs + r13*8]
    mov [col_ptrs + rcx*8], r15
    mov [col_ptrs + r13*8], r14

    mov r11, 1

next_pair:
    inc rcx
    jmp pass_loop

check_swapped:
    cmp r11, 1
    je begining_pass

    xor rsi, rsi ; i=0

rebuild_row:
    cmp rsi, r8
    jge copy_back
    xor rcx, rcx
rebuild_columns:
    cmp rcx, r9
    jge next_row

    ; find row = rdx + i*M
    mov rax, rsi 
    mul r9
    mov rdx, [col_ptrs + rcx*8]
    mov al, [rdx + rax]

    mov rdi, rsi 
    imul rdi, r9 
    add rdi, rcx
    mov [temp_matrix + rdi], al

    inc rcx 
    jmp rebuild_columns

next_row:
    inc rsi
    jmp rebuild_row

copy_back:

    mov rax, r8 
    mul r9
    mov rcx, rax
    xor rsi, rsi ; i=0

copy_loop:
    mov al, [temp_matrix + rsi]
    mov [matrix + 2 + rsi], al
    inc rsi 
    loop copy_loop


exit:
    mov rax, 60
    xor rdi, rdi
    syscall

