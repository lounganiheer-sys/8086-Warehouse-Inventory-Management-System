
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt
.model small
.stack 100h

.data

; ==========================================
; PRODUCT NAMES
; ==========================================

productNames dw offset keyboardName
             dw offset mouseName
             dw offset monitorName
             dw offset usbName
             dw offset printerName

keyboardName db 'Keyboard$'
mouseName    db 'Mouse$'
monitorName  db 'Monitor$'
usbName      db 'USB Drive$'
printerName  db 'Printer$'

; ==========================================
; INVENTORY DATA
; ==========================================

stocks       dw 0, 0, 0, 0, 0

thresholds   dw 10, 15, 5, 20, 8

maxStocks    dw 100, 100, 50, 150, 80

selected     dw 0

totalIn      dw 0
totalOut     dw 0
transactions dw 0

reorderFound db 0

; ==========================================
; INPUT BUFFER
; Maximum 4 digits
; ==========================================

inputBuf db 4, 0, 5 dup(0)

; ==========================================
; MESSAGES
; ==========================================

titleMsg db 13,10
         db '====================================',13,10
         db ' WAREHOUSE INVENTORY MANAGEMENT',13,10
         db '====================================',13,10,'$'

menuMsg db 13,10
        db '1. Stock In (Receive Goods)',13,10
        db '2. Stock Out (Issue Goods)',13,10
        db '3. Inventory Report',13,10
        db '4. Low Stock / Reorder Report',13,10
        db '5. Movement Summary',13,10
        db '6. Exit',13,10
        db 'Enter Choice: $'

productMsg db 13,10
           db 'Select Product:',13,10
           db '1. Keyboard ',13,10
           db '2. Mouse ',13,10
           db '3. Monitor ',13,10
           db '4. USB Drive ',13,10
           db '5. Printer ',13,10
           db 'Enter Product Number: $'

quantityMsg db 13,10,'Enter Quantity: $'

invalidMsg db 13,10
           db 'Invalid input! Enter digits only.',13,10,'$'

invalidProduct db 13,10
               db 'Invalid product selection!',13,10,'$'

invalidChoice db 13,10
              db 'Invalid menu choice!',13,10,'$'

invalidQty db 13,10
           db 'Quantity must be greater than zero!',13,10,'$'

capacityMsg db 13,10,13,10
            db '********************************',13,10
            db '       !!! STOCK LIMIT !!!',13,10
            db '  MAXIMUM CAPACITY EXCEEDED!',13,10
            db '********************************',13,10,'$'
            

availableMsg db 'Max you can add: $'

successIn db 13,10  
          
          db 'Stock received successfully!',13,10,'$'

successOut db 13,10
           db 'Stock issued successfully!',13,10,'$'

insufficientMsg db 13,10,13,10
                db '********************************',13,10
                db '    !!! INSUFFICIENT STOCK !!!',13,10
                db '  NOT ENOUGH STOCK AVAILABLE!',13,10
                db '********************************',13,10,'$'

currentMsg db 'Current Stock: $'

inventoryTitle db 13,10
               db '========== INVENTORY REPORT ==========',13,10,'$'

lowTitle db 13,10
         db '======= LOW STOCK / REORDER REPORT =======',13,10,'$'

summaryTitle db 13,10
             db '========== MOVEMENT SUMMARY ==========',13,10,'$'

stockLabel db ' | Stock: $'

normalMsg db ' | NORMAL',13,10,'$'
lowMsg    db ' | LOW STOCK',13,10,'$'
outMsg    db ' | OUT OF STOCK',13,10,'$'

reorderLabel db ' | Reorder Needed: $'

totalLabel db 13,10,'Total Inventory Units: $'
receivedLabel db 13,10,'Total Units Received: $'
issuedLabel db 13,10,'Total Units Issued: $'
transactionLabel db 13,10,'Total Transactions: $'

noReorderMsg db 13,10
             db 'All products have sufficient stock!',13,10,'$'

lineMsg db 13,10
        db '------------------------------------',13,10,'$'

exitMsg db 13,10
        db 'System closed. Thank you!',13,10,'$'

.code

main proc

    mov ax, @data
    mov ds, ax

    lea dx, titleMsg
    mov ah, 09h
    int 21h

; ==========================================
; MAIN MENU
; ==========================================

mainMenu:

    lea dx, menuMsg
    call inputNum

    jc invalidMenu

    cmp ax, 1
    je stockIn

    cmp ax, 2
    je stockOut

    cmp ax, 3
    je inventoryReport

    cmp ax, 4
    je reorderReport

    cmp ax, 5
    je movementSummary

    cmp ax, 6
    je exitProgram

    jmp invalidMenu


invalidMenu:

    lea dx, invalidChoice
    mov ah, 09h
    int 21h

    jmp mainMenu


; ==========================================
; STOCK IN
; ==========================================

stockIn:

    call selectProduct

    jc mainMenu 
    
    mov bx, selected
    shl bx, 1

    lea dx, lineMsg
    mov ah, 09h
    int 21h

    lea dx, availableMsg
    mov ah, 09h
    int 21h

    ; FIX: show remaining capacity (max - current stock)

    mov ax, maxStocks[bx]
    sub ax, stocks[bx]
    call printNum


    lea dx, quantityMsg
    call inputNum

    jc mainMenu

    cmp ax, 0
    je zeroQuantity

    mov bx, selected
    shl bx, 1

    ; Check maximum capacity

    mov cx, stocks[bx]
    add cx, ax

    cmp cx, maxStocks[bx]
    ja capacityError

    ; Update stock

    add stocks[bx], ax
    add totalIn, ax

    inc transactions

    lea dx, successIn
    mov ah, 09h
    int 21h

    jmp mainMenu


capacityError:

    lea dx, capacityMsg
    mov ah, 09h
    int 21h

    ; Calculate remaining capacity

    lea dx, availableMsg
    mov ah, 09h
    int 21h

    mov ax, maxStocks[bx]
    sub ax, stocks[bx]

    call printNum

    jmp mainMenu


; ==========================================
; STOCK OUT
; ==========================================

stockOut:

    call selectProduct

    jc mainMenu

    lea dx, quantityMsg
    call inputNum

    jc mainMenu

    cmp ax, 0
    je zeroQuantity

    mov bx, selected
    shl bx, 1

    ; Check available stock

    cmp ax, stocks[bx]
    ja insufficientStock

    ; Deduct stock

    sub stocks[bx], ax

    add totalOut, ax

    inc transactions

    lea dx, successOut
    mov ah, 09h
    int 21h

    jmp mainMenu


insufficientStock:

    lea dx, insufficientMsg
    mov ah, 09h
    int 21h

    lea dx, currentMsg
    mov ah, 09h
    int 21h

    mov ax, stocks[bx]
    call printNum

    jmp mainMenu


; ==========================================
; ZERO QUANTITY ERROR
; ==========================================

zeroQuantity:

    lea dx, invalidQty
    mov ah, 09h
    int 21h

    jmp mainMenu


; ==========================================
; SELECT PRODUCT
; ==========================================

selectProduct proc

    lea dx, productMsg
    call inputNum

    jc badProduct

    cmp ax, 1
    jb badProduct

    cmp ax, 5
    ja badProduct

    dec ax

    mov selected, ax

    clc
    ret

badProduct:

    lea dx, invalidProduct
    mov ah, 09h
    int 21h

    stc
    ret

selectProduct endp


; ==========================================
; INVENTORY REPORT
; ==========================================

inventoryReport:

    lea dx, inventoryTitle
    mov ah, 09h
    int 21h

    mov si, 0

inventoryLoop:

    cmp si, 5
    jae inventoryDone

    mov bx, si
    shl bx, 1

    ; Display product name

    mov dx, productNames[bx]
    mov ah, 09h
    int 21h

    ; Display stock

    lea dx, stockLabel
    mov ah, 09h
    int 21h

    mov ax, stocks[bx]
    call printNum

    ; Check zero stock

    cmp stocks[bx], 0
    je showOut

    ; Check low stock

    mov ax, stocks[bx]
    cmp ax, thresholds[bx]
    jbe showLow

    ; Normal stock

    lea dx, normalMsg
    mov ah, 09h
    int 21h

    jmp nextInventory


showOut:

    lea dx, outMsg
    mov ah, 09h
    int 21h

    jmp nextInventory


showLow:

    lea dx, lowMsg
    mov ah, 09h
    int 21h


nextInventory:

    inc si
    jmp inventoryLoop


inventoryDone:

    lea dx, lineMsg
    mov ah, 09h
    int 21h

    jmp mainMenu


; ==========================================
; LOW STOCK / REORDER REPORT
; ==========================================

reorderReport:

    lea dx, lowTitle
    mov ah, 09h
    int 21h

    mov si, 0
    mov reorderFound, 0

reorderLoop:

    cmp si, 5
    jae reorderDone

    mov bx, si
    shl bx, 1

    ; Check stock against threshold

    mov ax, stocks[bx]

    cmp ax, thresholds[bx]
    ja skipReorder

    mov reorderFound, 1

    ; Display product name

    mov dx, productNames[bx]
    mov ah, 09h
    int 21h

    ; Display current stock

    lea dx, stockLabel
    mov ah, 09h
    int 21h

    mov ax, stocks[bx]
    call printNum

    ; Calculate reorder quantity

    lea dx, reorderLabel
    mov ah, 09h
    int 21h

    mov ax, maxStocks[bx]
    sub ax, stocks[bx]

    call printNum

    lea dx, lineMsg
    mov ah, 09h
    int 21h


skipReorder:

    inc si
    jmp reorderLoop


reorderDone:

    cmp reorderFound, 0
    je showNoReorder

    jmp mainMenu


showNoReorder:

    lea dx, noReorderMsg
    mov ah, 09h
    int 21h

    jmp mainMenu


; ==========================================
; MOVEMENT SUMMARY
; ==========================================

movementSummary:

    lea dx, summaryTitle
    mov ah, 09h
    int 21h

    ; Calculate total inventory
    ; FIX: dw array, so offsets are 0,2,4,6,8

    mov ax, 0

    add ax, stocks[0]
    add ax, stocks[2]
    add ax, stocks[4]
    add ax, stocks[6]
    add ax, stocks[8]  ;memory bytes

    lea dx, totalLabel
    push ax

    mov ah, 09h
    int 21h

    pop ax
    call printNum

    ; Total received

    lea dx, receivedLabel
    mov ah, 09h
    int 21h

    mov ax, totalIn
    call printNum

    ; Total issued

    lea dx, issuedLabel
    mov ah, 09h
    int 21h

    mov ax, totalOut
    call printNum

    ; Total transactions

    lea dx, transactionLabel
    mov ah, 09h
    int 21h

    mov ax, transactions
    call printNum

    lea dx, lineMsg
    mov ah, 09h
    int 21h

    jmp mainMenu


; ==========================================
; EXIT
; ==========================================

exitProgram:

    lea dx, exitMsg
    mov ah, 09h
    int 21h

    mov ah, 4Ch
    int 21h


; ==========================================
; INPUT NUMBER ROUTINE
; AX = entered number
; CF = 1 if invalid
; ==========================================

inputNum proc

    push bx
    push cx
    push dx
    push si
    push di

    ; Display prompt

    mov ah, 09h
    int 21h

    ; Read input

    lea dx, inputBuf
    mov ah, 0Ah
    int 21h

    ; Get input length

    xor dx, dx
    mov dl, inputBuf[1]
    mov di, dx

    ; Check empty input

    cmp di, 0
    je inputBad

    xor bx, bx
    xor si, si


parseLoop:

    cmp si, di
    jae parseDone

    mov al, inputBuf[si+2]

    ; Validate digit

    cmp al, '0'
    jb inputBad

    cmp al, '9'
    ja inputBad

    sub al, '0'
    mov ah, 0

    ; Multiply previous value by 10

    mov ax, bx
    mov cx, 10
    mul cx

    mov bx, ax

    ; Add current digit

    mov al, inputBuf[si+2]
    sub al, '0'
    mov ah, 0

    add bx, ax

    inc si
    jmp parseLoop


parseDone:

    mov ax, bx
    clc
    jmp inputExit


inputBad:

    lea dx, invalidMsg
    mov ah, 09h
    int 21h

    stc


inputExit:

    pop di
    pop si
    pop dx
    pop cx
    pop bx

    ret

inputNum endp


; ==========================================
; PRINT NUMBER ROUTINE
; Displays AX in decimal
; ==========================================

printNum proc

    push ax
    push bx
    push cx
    push dx

    cmp ax, 0
    jne numberConvert

    mov dl, '0'
    mov ah, 02h
    int 21h

    jmp numberExit


numberConvert:

    mov bx, 10
    mov cx, 0


divideLoop:

    mov dx, 0
    div bx

    push dx
    inc cx

    cmp ax, 0
    jne divideLoop


displayDigits:

    pop dx

    add dl, '0'

    mov ah, 02h
    int 21h

    loop displayDigits


numberExit:

    pop dx
    pop cx
    pop bx
    pop ax

    ret

printNum endp

end main
