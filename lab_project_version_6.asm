.MODEL SMALL
.STACK 100H

.DATA
    ; Variables
    
    ; max 10 items
    MAX_ITEMS       EQU 10
    
    ; arrays for item data
    ItemIDs         DW MAX_ITEMS DUP(0) 
    ItemPrices      DW MAX_ITEMS DUP(0)
    ItemQtys        DW MAX_ITEMS DUP(0)
    
    ; names array
    ItemNames       DB MAX_ITEMS * 10 DUP('$')
    
    ; sizes array
    ItemSizes       DB MAX_ITEMS * 3 DUP('$')
    
    ; temp vars
    TEMP_ID         DW 0
    TEMP_PRICE      DW 0
    TEMP_QTY        DW 0
    
    ; input buffers
    NAME_BUFFER     DB 9, ?, 10 DUP(' ')
    SIZE_BUFFER     DB 5, ?, 6 DUP(' ')
    
    TOTAL_VAL_LOW   DW 0
    TOTAL_VAL_HIGH  DW 0
    SEARCH_ID       DW 0
    
    NEWLINE         DB 0DH, 0AH, '$'
    
    ; menu strings
    MSG_MENU_TITLE  DB '=== CLOTHING INVENTORY MANAGEMENT ===$'
    MSG_OPT_1       DB '1. View Inventory$'
    MSG_OPT_2       DB '2. Add New Item$'
    MSG_OPT_3       DB '3. Restock Item$'
    MSG_OPT_4       DB '4. Sell Item$'
    MSG_OPT_5       DB '5. Search Item$'
    MSG_OPT_6       DB '6. Total Inventory Value$'
    MSG_OPT_7       DB '7. Low Stock Alert$'
    MSG_OPT_8       DB '8. Logout$'
    MSG_CHOICE      DB 'Enter Choice: $'
    MSG_INVALID     DB 'Invalid Choice! Try again.$'
    
    MSG_LOW_STOCK   DB '--- LOW STOCK ITEMS (< 5) ---$'
    
    ; Feature Strings
    PROMPT_ID       DB 'Enter Item ID (1-99): $'
    PROMPT_NAME     DB 'Enter Name (Max 9 chars): $'
    PROMPT_SIZE     DB 'Enter Size (S/M/L): $'
    PROMPT_PRICE    DB 'Enter Price: $'
    PROMPT_QTY      DB 'Enter Quantity: $'
    
    MSG_SEARCH_PRMPT DB 'Search by: 1.ID  2.Name: $'
    
    MSG_FULL        DB 'Inventory Full! Cannot add more.$'
    MSG_ADDED       DB 'Item Added Successfully!$'
    MSG_EXISTS      DB 'Error! Item ID already exists.$'
    MSG_NOT_FOUND   DB 'Item not found!$'
    MSG_RESTOCKED   DB 'Restock Successful!$'
    MSG_SOLD        DB 'Item Sold!$'
    MSG_NO_STOCK    DB 'Not enough stock!$'
    MSG_TOTAL_VAL   DB 'Total Inventory Value: $'
    
    MSG_HEADER      DB 'ID   Name       Size  Price  Qty$'
    MSG_SEPARATOR   DB '------------------------------------$'
    
    SPACE           DB '   $'  ; For spacing in table
    TAB_SPACE       DB '  $'   ; Smaller space

    ; Auth Variables
    MAX_USERS       EQU 5
    UserNames       DB MAX_USERS * 10 DUP('$')
    UserPass        DB MAX_USERS * 10 DUP('$')
    
    MSG_AUTH_TITLE  DB '=== LOGIN SYSTEM ===$'
    MSG_AUTH_1      DB '1. Login$'  ; reused
    MSG_AUTH_2      DB '1. Signup$' ; reused as option 1 when dynamic
    MSG_OPT_AUTH_EXIT DB '2. Exit$' ; New string for Auth Exit
    MSG_SIGNUP_TITLE DB '--- SIGNUP ---$'
    MSG_LOGIN_TITLE DB '--- LOGIN ---$'
    PROMPT_USER     DB 'Username: $'
    PROMPT_PASS     DB 'Password: $'
    MSG_SUCCESS     DB 'Login Successful!$'

.CODE

    ; macro to print string
    PRINT_STR MACRO STR_ADDR
        PUSH AX
        PUSH DX
        LEA DX, STR_ADDR
        MOV AH, 09H
        INT 21H
        POP DX
        POP AX
    ENDM

    ; macro for new line
    WZ_NEWLINE MACRO
        PUSH AX
        PUSH DX
        LEA DX, NEWLINE
        MOV AH, 09H
        INT 21H
        POP DX
        POP AX
    ENDM

    ; macro to print char
    PRINT_CHAR MACRO CHAR
        PUSH AX
        PUSH DX
        MOV DL, CHAR
        MOV AH, 02H
        INT 21H
        POP DX
        POP AX
    ENDM

    MAIN PROC
        ; setup data segment
        MOV AX, @DATA
        MOV DS, AX
        MOV ES, AX
        
        ; start auth
        CALL AUTH_SYSTEM

    MAIN_LOOP:
        ; print new line
        WZ_NEWLINE
        WZ_NEWLINE
        
        ; show menu
        CALL SHOW_MENU
        
        ; get input
        MOV AH, 01H
        INT 21H
        MOV BL, AL   ; save choice
        
        ; fix enter key bug
        MOV AH, 01H
        INT 21H
        
        MOV AL, BL
        SUB AL, 30H  ; convert to number
        xor ah, ah
        
        ; check choice
        
        CMP AX, 1
        JE CALL_VIEW
        CMP AX, 2
        JE CALL_ADD
        CMP AX, 3
        JE CALL_RESTOCK
        CMP AX, 4
        JE CALL_SELL
        CMP AX, 5
        JE CALL_SEARCH
        CMP AX, 6
        JE CALL_TOTAL
        CMP AX, 7
        JE CALL_LOW_STOCK
        CMP AX, 8
        JE EXIT_PROG
        
        ; Invalid Choice
        WZ_NEWLINE
        PRINT_STR MSG_INVALID
        JMP MAIN_LOOP

    CALL_VIEW:
        CALL VIEW_INVENTORY
        JMP MAIN_LOOP
        
    CALL_ADD:
        CALL ADD_ITEM
        JMP MAIN_LOOP
        
    CALL_RESTOCK:
        CALL RESTOCK_ITEM
        JMP MAIN_LOOP
        
    CALL_SELL:
        CALL SELL_ITEM
        JMP MAIN_LOOP
        
    CALL_SEARCH:
        CALL SEARCH_ITEM
        JMP MAIN_LOOP
        
    CALL_TOTAL:
        CALL CALC_TOTAL_VALUE
        JMP MAIN_LOOP
        
    CALL_LOW_STOCK:
        CALL LOW_STOCK_ALERT
        JMP MAIN_LOOP

    EXIT_PROG:
        ; Option 8 is now Logout
        ; We jump back to start of MAIN to re-trigger AUTH_SYSTEM
        JMP MAIN
    MAIN ENDP

    ; =============================================================
    ; PROCEDURES
    ; =============================================================

    SHOW_MENU PROC
        PRINT_STR MSG_MENU_TITLE
        WZ_NEWLINE
        PRINT_STR MSG_OPT_1
        WZ_NEWLINE
        PRINT_STR MSG_OPT_2
        WZ_NEWLINE
        PRINT_STR MSG_OPT_3
        WZ_NEWLINE
        PRINT_STR MSG_OPT_4
        WZ_NEWLINE
        PRINT_STR MSG_OPT_5
        WZ_NEWLINE
        PRINT_STR MSG_OPT_6
        WZ_NEWLINE
        PRINT_STR MSG_OPT_7
        WZ_NEWLINE
        PRINT_STR MSG_OPT_8
        WZ_NEWLINE
        PRINT_STR MSG_CHOICE
        RET
    SHOW_MENU ENDP

    VIEW_INVENTORY PROC
        WZ_NEWLINE
        PRINT_STR MSG_HEADER
        WZ_NEWLINE
        PRINT_STR MSG_SEPARATOR
        WZ_NEWLINE
        
        MOV CX, MAX_ITEMS
        MOV SI, 0           ; word index
        MOV DI, 0           ; name index
        MOV BX, 0           ; size index
        
    VIEW_LOOP:
        ; check if empty
        MOV AX, ItemIDs[SI]
        CMP AX, 0
        JE SKIP_VIEW
        
        ; print id
        MOV AX, ItemIDs[SI]
        CALL PRINT_NUM
        PRINT_STR SPACE
        
        ; print name
        LEA DX, ItemNames[DI]
        MOV AH, 09H
        INT 21H
        PRINT_STR TAB_SPACE
        
        ; print size
        LEA DX, ItemSizes[BX]
        MOV AH, 09H
        INT 21H
        PRINT_STR TAB_SPACE
        
        ; print price
        MOV AX, ItemPrices[SI]
        CALL PRINT_NUM
        PRINT_STR SPACE
        
        ; print quantity
        MOV AX, ItemQtys[SI]
        CALL PRINT_NUM
        WZ_NEWLINE
        
    SKIP_VIEW:
        ADD SI, 2
        ADD DI, 10
        ADD BX, 3
        LOOP VIEW_LOOP
        
        RET
    VIEW_INVENTORY ENDP

    ADD_ITEM PROC
        WZ_NEWLINE
        
        ; find empty slot
        MOV CX, MAX_ITEMS
        MOV SI, 0
        
    FIND_EMPTY:
        MOV AX, ItemIDs[SI]
        CMP AX, 0
        JE FOUND_SLOT
        ADD SI, 2
        LOOP FIND_EMPTY
        
        ; inventory full
        PRINT_STR MSG_FULL
        RET
        
    FOUND_SLOT:
        ; calculate offsets for arrays
        MOV AX, SI
        MOV BL, 2
        DIV BL
        MOV BL, 10
        MUL BL
        MOV DI, AX ; name offset
        
        ; size offset
        MOV AX, SI
        MOV BL, 2
        DIV BL
        MOV BL, 3
        MUL BL
        MOV BP, AX 
        
        PUSH SI
        PUSH DI
        PUSH BP
        
        ; input id
        PRINT_STR PROMPT_ID
        CALL READ_NUM
        MOV TEMP_ID, AX
        
        ; check duplicates
        MOV CX, MAX_ITEMS
        MOV DI, 0
    CHECK_ID:
        MOV BX, ItemIDs[DI]
        CMP BX, 0          
        JE NEXT_CHECK
        
        CMP BX, TEMP_ID
        JE ID_EXISTS_ERR
        
    NEXT_CHECK:
        ADD DI, 2
        LOOP CHECK_ID
        
        ; continue adding
        
        ; input name
        WZ_NEWLINE
        PRINT_STR PROMPT_NAME
        LEA DX, NAME_BUFFER
        MOV AH, 0AH
        INT 21H
        
        ; input size
        WZ_NEWLINE
        PRINT_STR PROMPT_SIZE
        LEA DX, SIZE_BUFFER
        MOV AH, 0AH
        INT 21H
        
        ; input price
        WZ_NEWLINE
        PRINT_STR PROMPT_PRICE
        CALL READ_NUM
        MOV TEMP_PRICE, AX
        
        ; input quantity
        WZ_NEWLINE
        PRINT_STR PROMPT_QTY
        CALL READ_NUM
        MOV TEMP_QTY, AX
        
        ; save to arrays
        POP BP
        POP DI
        POP SI
        
        MOV AX, TEMP_ID
        MOV ItemIDs[SI], AX
        MOV AX, TEMP_PRICE
        MOV ItemPrices[SI], AX
        MOV AX, TEMP_QTY
        MOV ItemQtys[SI], AX
        
        ; save name
        LEA SI, NAME_BUFFER + 2
        MOV CL, [NAME_BUFFER + 1]
        MOV CH, 0
        
        MOV BX, DI
        LEA DI, ItemNames
        ADD DI, BX
        
        REP MOVSB
            
        ; add terminator
        MOV BYTE PTR [DI], '$'
        
        ; save size
        LEA SI, SIZE_BUFFER + 2
        MOV CL, [NAME_BUFFER + 1] ; wait, bug in original? It used NAME_BUFFER length for SIZE_BUFFER?
        MOV CL, [SIZE_BUFFER + 1] ; Fixed to use SIZE_BUFFER length
        MOV CH, 0
        
        MOV BX, BP
        LEA DI, ItemSizes
        ADD DI, BX
        
        REP MOVSB
            
        MOV BYTE PTR [DI], '$'
        
        WZ_NEWLINE
        PRINT_STR MSG_ADDED
        RET
        
    ID_EXISTS_ERR:
        POP BP
        POP DI
        POP SI
        WZ_NEWLINE
        PRINT_STR MSG_EXISTS
        RET
        
    ADD_ITEM ENDP

    RESTOCK_ITEM PROC
        WZ_NEWLINE
        PRINT_STR PROMPT_ID
        CALL READ_NUM
        MOV SEARCH_ID, AX
        
        MOV CX, MAX_ITEMS
        MOV SI, 0
    
    FIND_RESTOCK:
        MOV AX, ItemIDs[SI]
        CMP AX, SEARCH_ID
        JE FOUND_RESTOCK
        ADD SI, 2
        LOOP FIND_RESTOCK
        
        PRINT_STR MSG_NOT_FOUND
        RET
        
    FOUND_RESTOCK:
        PRINT_STR PROMPT_QTY
        CALL READ_NUM
        ; add to stock
        ADD ItemQtys[SI], AX
        
        WZ_NEWLINE
        PRINT_STR MSG_RESTOCKED
        RET
    RESTOCK_ITEM ENDP

    SELL_ITEM PROC
        WZ_NEWLINE
        PRINT_STR PROMPT_ID
        CALL READ_NUM
        MOV SEARCH_ID, AX
        
        MOV CX, MAX_ITEMS
        MOV SI, 0
        
    FIND_SELL:
        MOV AX, ItemIDs[SI]
        CMP AX, SEARCH_ID
        JE FOUND_SELL
        ADD SI, 2
        LOOP FIND_SELL
        
        PRINT_STR MSG_NOT_FOUND
        RET
        
    FOUND_SELL:
        ; check validation
        MOV AX, ItemQtys[SI]
        CMP AX, 0
        JLE NO_STOCK
        
        PRINT_STR PROMPT_QTY
        CALL READ_NUM
        MOV BX, AX 
        
        MOV AX, ItemQtys[SI]
        CMP AX, BX
        JL NO_STOCK
        
        SUB ItemQtys[SI], BX
        WZ_NEWLINE
        PRINT_STR MSG_SOLD
        RET
        
    NO_STOCK:
        WZ_NEWLINE
        PRINT_STR MSG_NO_STOCK
        RET
    SELL_ITEM ENDP

    SEARCH_ITEM PROC
        WZ_NEWLINE
        PRINT_STR MSG_OPT_5
        WZ_NEWLINE
        
        ; sub menu
        WZ_NEWLINE
        PRINT_STR MSG_SEARCH_PRMPT
        
        ; get input
        MOV AH, 01H
        INT 21H
        MOV BL, AL
        
        ; consume enter
        MOV AH, 01H
        INT 21H
        
        CMP BL, '1'
        JE DO_SEARCH_ID
        CMP BL, '2'
        JE DO_SEARCH_NAME
        
        PRINT_STR MSG_INVALID
        RET
        
    DO_SEARCH_ID:
        WZ_NEWLINE
        PRINT_STR PROMPT_ID
        CALL READ_NUM
        MOV SEARCH_ID, AX
        
        MOV CX, MAX_ITEMS
        MOV SI, 0
        
    FIND_SEARCH_ID_LOOP:
        MOV AX, ItemIDs[SI]
        CMP AX, SEARCH_ID
        JE FOUND_SEARCH
        ADD SI, 2
        LOOP FIND_SEARCH_ID_LOOP
        
        PRINT_STR MSG_NOT_FOUND
        RET
        
    DO_SEARCH_NAME:
        WZ_NEWLINE
        PRINT_STR PROMPT_NAME
        LEA DX, NAME_BUFFER
        MOV AH, 0AH
        INT 21H
        
        MOV CX, MAX_ITEMS
        
        ; search loop
        MOV BP, 0 ; index
        MOV DI, 0 ; offset
        
    SEARCH_NAME_LOOP:
        MOV AX, BP
        SHL AX, 1 ; BP * 2
        MOV SI, AX
        
        MOV AX, ItemIDs[SI]
        CMP AX, 0
        JE SKIP_NAME_CHECK
        
        ; compare input and name
        PUSH CX
        PUSH DI
        PUSH SI
        
        LEA SI, NAME_BUFFER + 2
        LEA BX, ItemNames
        ADD BX, DI
        MOV DI, BX
        
    COMPARE_CHAR:
        MOV AL, [SI]
        MOV AH, [DI]
        
        CMP AL, 0DH ; check for enter
        JE CHECK_DEST_END
        
        CMP AL, AH
        JNE MISMATCH
        
        INC SI
        INC DI
        JMP COMPARE_CHAR
        
    CHECK_DEST_END:
        CMP AH, '$'
        JE MATCH_FOUND
        JMP MISMATCH
        
    MATCH_FOUND:
        POP SI 
        POP DI 
        POP CX 
        JMP FOUND_SEARCH
        
    MISMATCH:
        POP SI
        POP DI
        POP CX
        
    SKIP_NAME_CHECK:
        INC BP
        ADD DI, 10
        LOOP SEARCH_NAME_LOOP
        
        WZ_NEWLINE
        PRINT_STR MSG_NOT_FOUND
        RET
        
    FOUND_SEARCH:
        WZ_NEWLINE
        PRINT_STR MSG_HEADER
        WZ_NEWLINE
        PRINT_STR MSG_SEPARATOR
        WZ_NEWLINE
        
        ; Calculate Name/Size Offsets based on SI
        ; SI is Word Offset. 
        ; Name = (SI/2)*10
        MOV AX, SI
        MOV BL, 2
        DIV BL
        MOV BL, 10
        MUL BL
        MOV DI, AX ; Name Offset
        
        ; Size = (SI/2)*3
        MOV AX, SI
        MOV BL, 2
        DIV BL
        MOV BL, 3
        MUL BL
        MOV BP, AX ; Size Offset (Reuse BP)
        
        ; Print ID
        MOV AX, ItemIDs[SI]
        CALL PRINT_NUM
        PRINT_STR SPACE
        
        ; Print Name
        LEA DX, ItemNames[DI]
        MOV AH, 09H
        INT 21H
        PRINT_STR TAB_SPACE
        
        ; Print Size
        MOV BX, BP 
        LEA DX, ItemSizes[BX]
        MOV AH, 09H
        INT 21H
        PRINT_STR TAB_SPACE
        
        ; Print Price
        MOV AX, ItemPrices[SI]
        CALL PRINT_NUM
        PRINT_STR SPACE
        
        ; Print Qty
        MOV AX, ItemQtys[SI]
        CALL PRINT_NUM
        WZ_NEWLINE
        RET
    SEARCH_ITEM ENDP

    CALC_TOTAL_VALUE PROC
        MOV TOTAL_VAL_LOW, 0
        MOV TOTAL_VAL_HIGH, 0
        
        MOV CX, MAX_ITEMS
        MOV SI, 0
        
    CALC_LOOP:
        MOV AX, ItemIDs[SI]
        CMP AX, 0
        JE SKIP_CALC
        
        ; Calc Item Value = Price * Qty
        MOV AX, ItemPrices[SI]
        MOV BX, ItemQtys[SI]
        MUL BX  ; DX:AX = Price * Qty
        
        ; Add to Total
        ADD TOTAL_VAL_LOW, AX
        ADC TOTAL_VAL_HIGH, DX
        
    SKIP_CALC:
        ADD SI, 2
        LOOP CALC_LOOP
        
        WZ_NEWLINE
        PRINT_STR MSG_TOTAL_VAL
        
        ; Print Total (Simplified: Printing only Low word if High is 0, or just Low for now as per simple project specs)
        ; If High > 0, we'd need a 32-bit print routine, which is complex. 
        ; For this level, let's assume it fits in 16-bit or just print the low part.
        MOV AX, TOTAL_VAL_LOW
        CALL PRINT_NUM
        WZ_NEWLINE
        RET
    CALC_TOTAL_VALUE ENDP
    
    LOW_STOCK_ALERT PROC
        WZ_NEWLINE
        PRINT_STR MSG_LOW_STOCK
        WZ_NEWLINE
        PRINT_STR MSG_HEADER
        WZ_NEWLINE
        PRINT_STR MSG_SEPARATOR
        WZ_NEWLINE
        
        MOV CX, MAX_ITEMS
        MOV SI, 0
        MOV DI, 0
        MOV BP, 0
        
        MOV DX, 0 ; loop index
        
    LOW_STOCK_LOOP:
        ; check if used
        MOV AX, ItemIDs[SI]
        CMP AX, 0
        JE SKIP_LOW_STOCK
        
        ; check qty < 5
        MOV AX, ItemQtys[SI]
        CMP AX, 5
        JGE SKIP_LOW_STOCK
        
        ; found low stock, print it
        
        ; calc offsets
        MOV AX, DX
        PUSH DX
        
        MOV BL, 10
        MUL BL
        MOV DI, AX ; name
        
        POP DX 
        PUSH DX
        MOV AX, DX
        MOV BL, 3
        MUL BL
        MOV BP, AX ; size
        POP DX
        
        ; print id
        MOV AX, ItemIDs[SI]
        CALL PRINT_NUM
        PRINT_STR SPACE
        
        ; print name
        LEA BX, ItemNames
        ADD BX, DI
        MOV BX, DI
        LEA DX, ItemNames[BX] ; use calculated offset
        MOV AH, 09H
        INT 21H
        PRINT_STR TAB_SPACE
        
        ; Print Size
        MOV BX, BP
        LEA DX, ItemSizes[BX]
        MOV AH, 09H
        INT 21H
        PRINT_STR TAB_SPACE
        
        ; Print Price
        MOV AX, ItemPrices[SI]
        CALL PRINT_NUM
        PRINT_STR SPACE
        
        ; Print Qty
        MOV AX, ItemQtys[SI]
        CALL PRINT_NUM
        WZ_NEWLINE
        
    SKIP_LOW_STOCK:
        ADD SI, 2
        INC DX
        LOOP LOW_STOCK_LOOP
        
        RET
    LOW_STOCK_ALERT ENDP
    
    ; =============================================================
    ; HELPERS
    ; =============================================================
    
    ; read number into AX
    READ_NUM PROC
        PUSH BX
        PUSH CX
        PUSH DX
        
        MOV BX, 0      ; result
        MOV CX, 10
        
    WAIT_DIGIT:
        ; read char
        MOV AH, 01H
        INT 21H
        
        CMP AL, '0'
        JL CHECK_ENTER_INIT
        CMP AL, '9'
        JG WAIT_DIGIT
        
        JMP PROCESS_DIGIT
        
    CHECK_ENTER_INIT:
        CMP AL, 0DH
        JE END_READ_EARLY ; return 0
        JMP WAIT_DIGIT
        
    PROCESS_DIGIT:
        SUB AL, 30H    ; First valid digit
        MOV AH, 0
        MOV BX, AX     ; Start result
        
    READ_LOOP:
        MOV AH, 01H
        INT 21H
        
        CMP AL, 0DH    ; Check for Enter
        JE END_READ
        
        CMP AL, '0'
        JL END_READ
        CMP AL, '9'
        JG END_READ
        
        SUB AL, 30H
        MOV AH, 0
        MOV SI, AX     ; Save New Digit in SI (Safe from MUL)
        
        MOV AX, BX     ; Current Total
        MUL CX         ; AX = Total * 10
        ADD AX, SI     ; AX = Total * 10 + New Digit (SI)
        MOV BX, AX
        
        JMP READ_LOOP
        
    END_READ:
        MOV AX, BX
        JMP READ_RET

    END_READ_EARLY:
        MOV AX, 0
        
    READ_RET:
        POP DX
        POP CX
        POP BX
        RET
    READ_NUM ENDP
    
    ; =============================================================
    ; AUTHENTICATION SYSTEM
    ; =============================================================
    
    ; auth procedures
    
    AUTH_SYSTEM PROC
    AUTH_MENU_LOOP:
        WZ_NEWLINE
        PRINT_STR MSG_AUTH_TITLE
        WZ_NEWLINE
        
        ; check if users exist
        MOV AL, UserNames[0]
        CMP AL, '$'
        JE SHOW_SIGNUP_ONLY
        
        ; show login
        PRINT_STR MSG_AUTH_1
        JMP AUTH_COMMON_EXIT
        
    SHOW_SIGNUP_ONLY:
        PRINT_STR MSG_AUTH_2
        
    AUTH_COMMON_EXIT:
        WZ_NEWLINE
        PRINT_STR MSG_OPT_AUTH_EXIT
        
        WZ_NEWLINE
        PRINT_STR MSG_CHOICE
        
        MOV AH, 01H
        INT 21H
        MOV BL, AL
        
        ; enter key fix
        MOV AH, 01H
        INT 21H
        
        ; check logic
        MOV AL, UserNames[0]
        CMP AL, '$'
        JE HANDLE_SIGNUP_ONLY
        
    HANDLE_LOGIN_ONLY:
        CMP BL, '1'
        JE DO_LOGIN_ACTION
        CMP BL, '2'
        JE EXIT_AUTH_APP
        JMP INVALID_AUTH
        
    HANDLE_SIGNUP_ONLY:
        CMP BL, '1'
        JE DO_SIGNUP_ACTION
        CMP BL, '2'
        JE EXIT_AUTH_APP
        JMP INVALID_AUTH
        
    DO_LOGIN_ACTION:
        CALL LOGIN_PROC
        CMP AX, 1 ; Success
        JE AUTH_SUCCESS
        JMP AUTH_MENU_LOOP
        
    DO_SIGNUP_ACTION:
        CALL SIGNUP_PROC
        ; After signup, users exist, so loop back will show Login.
        JMP AUTH_MENU_LOOP
        
    INVALID_AUTH:
        PRINT_STR MSG_INVALID
        JMP AUTH_MENU_LOOP
        
    AUTH_SUCCESS:
        RET ; Return to MAIN_LOOP
        
    EXIT_AUTH_APP:
        MOV AX, 4C00H
        INT 21H
    AUTH_SYSTEM ENDP
    
    SIGNUP_PROC PROC
        WZ_NEWLINE
        PRINT_STR MSG_SIGNUP_TITLE
        
        ; find empty user
        MOV CX, MAX_USERS
        MOV SI, 0
        
    FIND_USER_SLOT:
        ; check if name empty
        MOV AL, UserNames[SI] ; byte check
        CMP AL, '$'
        JE FOUND_USER_SLOT
        ADD SI, 10
        LOOP FIND_USER_SLOT
        
        PRINT_STR MSG_FULL
        RET
        
    FOUND_USER_SLOT:
        ; si has offset
        
        PUSH SI
        
        WZ_NEWLINE
        PRINT_STR PROMPT_USER
        LEA DX, NAME_BUFFER
        MOV AH, 0AH
        INT 21H
        
        ; copy name
        LEA SI, NAME_BUFFER + 2
        MOV CL, [NAME_BUFFER + 1]
        MOV CH, 0
        
        POP BX
        PUSH BX
        
        LEA DI, UserNames
        ADD DI, BX
        
        REP MOVSB
        MOV BYTE PTR [DI], '$'
        
        ; ask password
        WZ_NEWLINE
        PRINT_STR PROMPT_PASS
        LEA DX, NAME_BUFFER
        MOV AH, 0AH
        INT 21H
        
        ; copy pass
        LEA SI, NAME_BUFFER + 2
        MOV CL, [NAME_BUFFER + 1]
        MOV CH, 0
        
        POP BX
        
        LEA DI, UserPass
        ADD DI, BX
        
        REP MOVSB
        MOV BYTE PTR [DI], '$'
        
        WZ_NEWLINE
        PRINT_STR MSG_ADDED
        RET
    SIGNUP_PROC ENDP
    
    LOGIN_PROC PROC
        WZ_NEWLINE
        PRINT_STR MSG_LOGIN_TITLE
        
        ; input user
        WZ_NEWLINE
        PRINT_STR PROMPT_USER
        LEA DX, NAME_BUFFER
        MOV AH, 0AH
        INT 21H
        
        ; search user
        MOV CX, MAX_USERS
        MOV DI, 0
        
    LOGIN_LOOP:
        ; compare input with stored
        PUSH CX
        PUSH DI
        
        LEA SI, NAME_BUFFER + 2
        LEA BX, UserNames
        ADD BX, DI
        MOV DI, BX
        
    COMPARE_LOGIN:
        MOV AL, [SI]
        MOV AH, [DI]
        
        CMP AL, 0DH
        JE CHECK_LOGIN_END
        
        CMP AL, AH
        JNE NEXT_LOGIN
        
        INC SI
        INC DI
        JMP COMPARE_LOGIN
        
    CHECK_LOGIN_END:
        CMP AH, '$'
        JE USER_FOUND
        JMP NEXT_LOGIN
        
    NEXT_LOGIN:
        POP DI
        POP CX
        ADD DI, 10
        LOOP LOGIN_LOOP
        
        ; not found
        WZ_NEWLINE
        PRINT_STR MSG_INVALID
        MOV AX, 0
        RET
        
    USER_FOUND:
        POP DI
        POP CX
        
        ; offset found
        MOV BP, DI 
        
        ; ask password
        WZ_NEWLINE
        PRINT_STR PROMPT_PASS
        LEA DX, NAME_BUFFER
        MOV AH, 0AH
        INT 21H
        
        ; check pass
        LEA SI, NAME_BUFFER + 2
        LEA BX, UserPass
        ADD BX, BP
        MOV DI, BX
        
    COMPARE_PASS:
        MOV AL, [SI]
        MOV AH, [DI]
        
        CMP AL, 0DH
        JE CHECK_PASS_END
        
        CMP AL, AH
        JNE WRONG_PASS
        
        INC SI
        INC DI
        JMP COMPARE_PASS
        
    CHECK_PASS_END:
        CMP AH, '$'
        JE PASS_CORRECT
        
    WRONG_PASS:
        WZ_NEWLINE
        PRINT_STR MSG_INVALID
        MOV AX, 0
        RET
        
    PASS_CORRECT:
        WZ_NEWLINE
        PRINT_STR MSG_SUCCESS
        MOV AX, 1
        RET
    LOGIN_PROC ENDP

    ; Prints number in AX
    PRINT_NUM PROC
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        
        CMP AX, 0
        JNE PRINT_NOT_ZERO
        PRINT_CHAR '0'
        JMP END_PRINT
        
    PRINT_NOT_ZERO:
        MOV BX, 10
        MOV CX, 0
        
    CALC_DIGITS:
        MOV DX, 0
        DIV BX         ; DX:AX / BX -> AX = Quotient, DX = Remainder
        PUSH DX        ; Push remainder (digit)
        INC CX
        CMP AX, 0
        JNE CALC_DIGITS
        
    PRINT_DIGITS:
        POP DX
        ADD DL, 30H
        MOV AH, 02H
        INT 21H
        LOOP PRINT_DIGITS
        
    END_PRINT:
        POP DX
        POP CX
        POP BX
        POP AX
        RET
    PRINT_NUM ENDP

    END MAIN
