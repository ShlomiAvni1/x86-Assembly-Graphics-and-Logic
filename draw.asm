;draw asm : Afek Shafir & Shlomi Avni
.model small
.stack 100h
.data
.code
start:
    ; Initialize DS to point to our data segment
    mov ax, @data    ; load data segment address
    mov ds, ax       ; set DS

    ; Set ES to video memory for text mode 
    mov ax, 0B800h   ; VGA text-mode buffer segment
    mov es, ax       ; set ES

    ;-----------------------------
    ; Draw Yellow Rectangle (Top and Bottom Rows)
    mov al, 0DBh      ; ASCII code for rectangle block
    mov ah, 14d       ; color: yellow text (14)

    ; Draw two horizontal lines, 24 characters long
    mov dx, 696       ; video offset for first row
    mov di, 2456      ; video offset for second symmetric row
    mov cx, 24        ; number of characters to draw
print_rectrow:
    mov bx, dx        ; left row position
    mov word ptr es:[bx], ax  ; plot block
    mov bx, di        ; right (mirror) row position
    mov word ptr es:[bx], ax  ; plot block
    add dx, 2         ; move to next character cell (2 bytes)
    add di, 2         ; symmetric move on mirror row
    loop print_rectrow

    ;-----------------------------
    ; Draw Yellow Rectangle (Left and Right Columns)
    mov dx, 856       ; video offset for left column start
    mov di, 902       ; video offset for right symmetric column
    mov cx, 10        ; number of rows tall
print_rectcol:
    mov bx, dx        ; left column position
    mov word ptr es:[bx], ax
    mov bx, di        ; right column mirror
    mov word ptr es:[bx], ax
    add dx, 160       ; move down one text row (80 chars * 2 bytes)
    add di, 160       ; symmetric down
    loop print_rectcol

    ;-----------------------------
    ; Draw Gray Diamonds
    mov al, 32        ; blank character (space)
    mov ah, 126d      ; gray background/foreground

    ; First Diamond (5 rows tall)
    mov di, 1026      ; starting offset
    mov cx, 5         ; half-height
    mov bx, di        ; initial BX = DI
print_diamond_1:
    mov word ptr es:[bx], ax      ; center pixel
    mov dx, 632       ; horizontal spread offset
    add bx, dx        ; move to right pixel
    mov word ptr es:[bx], ax      ; right pixel
    add bx, 26        ; secondary right offset
    mov word ptr es:[bx], ax      ; next right pixel
    sub bx, dx        ; back to center line
    mov word ptr es:[bx], ax      ; center again
    sub bx, 26        ; secondary left offset
    mov word ptr es:[bx], ax      ; left pixel
    add bx, 162       ; move down one row + adjust
    loop print_diamond_1

    ; Print Diamond part 2 (3 rows tall, symmetric below)
    mov di, 1184      ; new start offset
    mov cx, 3         ; smaller half-height
    mov bx, di        ; reset BX
print_diamond_2:
    mov word ptr es:[bx], ax      ; center pixel
    mov dx, 648       ; horizontal spread offset (maybe slight change)
    add bx, dx        ; right pixel
    mov word ptr es:[bx], ax
    add bx, 26        ; further right
    mov word ptr es:[bx], ax
    sub bx, dx        ; back to center
    mov word ptr es:[bx], ax
    sub bx, 26        ; left pixel
    mov word ptr es:[bx], ax
    add bx, 158       ; move down one row
    loop print_diamond_2

    ;-----------------------------
    ; Draw Symmetric 'V' Shapes (Left and Right)
    ; Each V uses same pattern, mirrored horizontally
    ; Left V:
    mov di, 1288      ; starting offset for left V top
    mov cx, 13        ; height of V
    mov bx, di
    mov ah, 174d      ; first color attribute for top segment
print_left_V:
    mov word ptr es:[bx], ax      ; left V draw step 1
    add bx, 2
    mov word ptr es:[bx], ax      ; step 2
    add bx, 2
    mov word ptr es:[bx], ax      ; step 3
    mov ah, 206       ; change color for middle segment
    add bx, 316       ; move down diagonally
    mov word ptr es:[bx], ax
    add bx, 2
    mov word ptr es:[bx], ax
    add bx, 2
    mov word ptr es:[bx], ax
    mov ah, 30d       ; color for bottom segment
    add bx, 316
    mov word ptr es:[bx], ax
    add bx, 2
    mov word ptr es:[bx], ax
    add bx, 2
    mov word ptr es:[bx], ax
    mov ah, 174d      ; reset color for next iteration
    sub bx, 478       ; move back to start of next V row
    loop print_left_V

    ; Right V (mirror of left V):
    mov di, 1430      ; starting offset for right V top
    mov cx, 13
    mov bx, di
    mov ah, 174d
print_right_V:
    mov word ptr es:[bx], ax      ; right V draw step 1
    sub bx, 2       ; move left
    mov word ptr es:[bx], ax
    sub bx, 2
    mov word ptr es:[bx], ax
    mov ah, 206       ; mid color
    add bx, 324       ; move down-right
    mov word ptr es:[bx], ax
    sub bx, 2
    mov word ptr es:[bx], ax
    sub bx, 2
    mov word ptr es:[bx], ax
    mov ah, 30        ; bottom color
    add bx, 324
    mov word ptr es:[bx], ax
    sub bx, 2
    mov word ptr es:[bx], ax
    sub bx, 2
    mov word ptr es:[bx], ax
    mov ah, 174d      ; reset color
    sub bx, 482       ; move back to next iteration start
    loop print_right_V

    ;-----------------------------
    ; Exit to DOS
    mov ax, 4C00h
    int 21h
end start


