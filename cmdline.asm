section .bss
key: resw 2
printmem: resw 2
saveuefi: resq 1

cursorY: resq 1
cursorX: resq 1
cmdlinetxt: resw 250

global efi_cmdline ; tells the linker (thing that puts the files together) where the code to put with other code is
bits 64
default rel

section .text
efi_cmdline:
    mov [rel saveuefi], rdx
    mov [rel cursorX], 0
    mov [rel cursorY], 0
    sub rsp, 40
    call movecursor
    add rsp, 40
    cmdlinelp:
        
        sub rsp, 40
        call getkeys
        add rsp, 40
        mov bx, [rel key + 2]
        
        cmp RAX, 0
        jne skipprint

        mov [rel printmem], bx
        sub rsp, 40
        call print
        add rsp, 40

        add [rel cursorX], 1
        sub rsp, 40
        call movecursor
        add rsp, 40

        cmp word [rel key + 2], 8
        jne skipprint

        cmp [rel cursorX], 0
        je skipprint

        sub [rel cursorX], 1

        mov [rel printmem], ' '
        sub rsp, 40
        call print
        add rsp, 40


        skipprint:

        jmp cmdlinelp

    xor eax, eax
    hang: 
        hlt
        jmp hang

print:
    mov rcx, [rdx + 64]          ; sets 1st perameter to a pointer to the cmd line
    lea rdx, [rel printmem]      ; sends the 2nd perameter the address of the text 
    sub rsp, 40                  ; moves the stack pointer down 40 to get ready for new commands/functions
    call qword [rcx + 8]         ; goes to rcx + 8 reads the 8 bytes after it runs the code at the adress stored there then comes back
    add rsp, 40                  ; moves it back up to get ready for function after
    mov rdx, [rel saveuefi]
    ret                          ; pray that it works

getkeys:
    mov [rsp + 32], rdx   
    mov rdx, [rsp + 32]
    mov rcx, [rdx + 48]
    lea rdx, [rel key]
    sub rsp, 40  
    call qword [rcx + 8]
    add rsp, 40
    mov rdx, [rel saveuefi]
    ret

movecursor:
    mov rax, [rdx + 64]      ; ConOut
    mov rcx, rax             ; console argument
    mov edx, [rel cursorX]   ; column
    mov r8d, [rel cursorY]   ; row
    sub rsp, 40
    call qword [rax + 56]    ; SetCursorPosition
    add rsp, 40
    mov rdx, [rel saveuefi]
    ret
