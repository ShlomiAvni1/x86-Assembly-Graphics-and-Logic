;Afek Shafir  211794045 & Shlomi Avni 322634981  
.model small        ; Define small memory model
.stack 100h         ; Reserve 256 bytes for stack

.data               ; Begin data segment
    id1         db '211794045'   ; First ID string, 9 ASCII digits
    id2         db '322634981'   ; Second ID string, 9 ASCII digits
    ptr_id1     dw offset id1    ; 16-bit pointer to id1 data
    ptr_id2     dw offset id2    ; 16-bit pointer to id2 data

    colors      db 1,2,3,4,5,6,7,8,9,14  ; Array of 10 color codes
    sum_result  db 10 dup(?)     ; Buffer for result digits (max 10)
    sum_len     db ?             ; Actual number of digits in sum

.code               ; Begin code segment
start:              
    ; Setup data and extra segments
    mov ax, @data  ; Load DS with data segment address
    mov ds, ax     ; DS = address of .data
    mov ax, 0B800h ; Video memory segment for text mode
    mov es, ax     ; ES = video segment

    ; Print first ID on row 21
    mov si, ptr_id1   ; SI = offset to id1 string
    mov di, 21 * 160  ; DI = screen offset (row*columns*2 bytes)
    call PrintIDBG    ; Draw digits with colored bg

    ; Print second ID on row 22
    mov si, ptr_id2
    mov di, 22 * 160
    call PrintIDBG

    ; Compute sum of the two IDs
    call ComputeSum   ; Result stored in sum_result, sum_len set

    ; Print sum on row 23
    mov di, 23 * 160  ; Screen offset for row 23
    call PrintSumBG   ; Draw sum with per-digit colors

    ; Return to DOS
    mov ah, 4Ch       ; DOS terminate function
    int 21h           ; Call DOS interrupt

;---------------------------------------
; PrintIDBG: print 9 digits from DS:SI to ES:DI
; sets bg color based on digit value
PrintIDBG:
    mov cx,9          ; Loop 9 characters
PIB_Loop:
    lodsb             ; Load byte [DS:SI] into AL, SI++
    mov dl, al        ; Save character in DL
    sub al, '0'       ; Convert ASCII to numeric digit
    mov bl, al        ; BL = digit for color index

    ; Build attribute byte: bg in high nibble, fg white
    shl bl, 1
    shl bl, 1
    shl bl, 1
    shl bl, 1       ; Move color to high nibble
    or  bl, 0Fh     ; Set foreground (white)
    and bl, 7Fh     ; Clear blink bit

    mov ah, bl       ; AH = attribute
    mov al, dl       ; AL = original character
    stosw            ; Store AX at [ES:DI], DI+=2
    loop PIB_Loop    ; Repeat for all digits
    ret              ; Return from procedure

;---------------------------------------
; ComputeSum: add id1 + id2 digit by digit
; handles carry, stores ASCII in sum_result
ComputeSum:
    mov cx,9         ; Process 9 digits
    xor dl, dl       ; DL = carry (0)
    mov bp,8         ; Start index at last digit (0-based)
    lea di, sum_result+9 ; DI points to end of buffer

CS_Loop:
    ; Load id1 digit
    mov bx, ptr_id1
    add bx, bp
    mov al, [bx]
    sub al, '0'

    ; Load id2 digit
    mov bx, ptr_id2
    add bx, bp
    mov bl, [bx]
    sub bl, '0'

    ; Add digits + carry
    add al, bl
    add al, dl
    mov dl,0        ; Clear carry flag
    cmp al,10       ; Check overflow
    jb  CS_NoCarry
      sub al,10     ; Subtract ten if >=10
      mov dl,1      ; Set new carry
CS_NoCarry:
    add al,'0'      ; Convert back to ASCII
    mov [di], al    ; Store in buffer
    dec di          ; Move buffer pointer left
    dec bp          ; Next digit position
    loop CS_Loop    ; Repeat loop

    ; Handle final carry
    cmp dl,0
    je  CS_9digits  ; If no carry, 9-digit result
    mov [di],'1'    ; Store '1' as most significant digit
    mov sum_len,10  ; Set length = 10
    jmp CS_Done

CS_9digits:
    inc di          ; Skip unused slot
    mov sum_len,9   ; Set length = 9

CS_Done:
    mov si,di       ; SI = start of valid digits
    ret             ; Return

;---------------------------------------
; PrintSumBG: print sum_result[sum_len]
; with background colors from array
PrintSumBG:
    mov cl, sum_len ; CL = number of digits
    xor bp, bp      ; BP = index for colors
PSB_Loop:
    lodsb           ; Load sum char into AL
    mov dl, al      ; Save character

    ; Get color for this position
    mov bx, offset colors
    add bx, bp
    mov bl, [bx]

    ; Build attribute byte same as above
    shl bl, 1
    shl bl, 1
    shl bl, 1
    shl bl, 1
    or  bl, 0Fh
    and bl, 7Fh

    mov ah, bl      ; AH = attribute
    mov al, dl      ; AL = digit char
    stosw           ; Store to screen
    inc bp          ; Next color index
    loop PSB_Loop   ; Loop for all digits
    ret             ; Return

end start         ; Mark end of program and entry point
