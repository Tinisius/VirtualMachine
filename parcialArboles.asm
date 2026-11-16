;FUNCION HEAPINIT Y ALLOC, DEBERIA DEFINIRLAS????
\\EXTRA 1024
NULL    EQU -1

;CALL Heap_init
;inicializa el extra sexmente para el uso de Alloc

Heap_init:      MOV [ES],   ES
                ADD [ES],   4
                RET

;PUSH <<size>>
;CALL Alloc
;ADD SP, 4
;retorna en EAX el puntero a la memoria reservada en el ES

Alloc:          PUSH BP
                MOV  BP,    SP
                PUSH EBX
                PUSH ECX
                MOV  EAX,   NULL
                MOV  ECX,   ES
                ADD  ECX,   1024 
                MOV  EBX,   [ES]
                ADD  EBX,   [BP+8]
                CMP  EBX,   ECX
                JP   AllocFin
                MOV  EAX,   [ES]
                ADD  [ES],   [BP+8]
AllocFin:       POP  ECX
                POP  EBX
                MOV  SP,    BP
                POP  BP
                RET


;-------------------PARCIAL ARBOL

;PUSH <<ARBOL*>>
;CALL CrearLPN
;ADD SP, 4
;retorna en EAX el puntero a lista

A_Size  EQU 8;
valorA  EQU 0;
Hijos   EQU 4;

N_Size  EQU 12;
ValorN  EQU 0;
Nivel   EQU 4;
Sig     EQU 8;

CrearLPN:       PUSH BP
                MOV  BP,    SP
                PUSH 4
                CALL Alloc
                ADD  SP, 4
                MOV [EAX], NULL
                PUSH 0
                PUSH EAX
                PUSH [BP+8]
                CALL RecorreArbol
                ADD  SP,    12
FinCrearLPN:    MOV  SP,    BP
                POP  BP
                RET

;PUSH <<NIVEL>>
;PUSH <<LISTA*>>
;PUSH <<ARBOL*>>
;CALL RecorreArbol
;ADD  SP,   12
;no retorna nada, resulve el enunciado

RecorreArbol:   PUSH BP
                MOV  BP, SP
                PUSH EBX
                PUSH EDX
                PUSH EFX
                MOV  EBX,     [BP+8]
                MOV  EDX,     [EBX+valorA]

                PUSH [BP+16]
                PUSH EDX
                PUSH [BP+12]
                CALL InsertaLista
                ADD  SP, 12

                MOV  EFX,     [EBX+Hijos]
                ADD  [BP+16], 1
Otro:           CMP  [EFX],     NULL
                JZ   FinArbol
                PUSH [BP+16]
                PUSH [BP+12]
                PUSH [EFX]
                CALL RecorreArbol
                ADD  SP,      12
                ADD  EFX,     4 
                JMP  Otro
FinArbol:       POP  EFX
                POP  EDX
                POP  EBX
                MOV  SP,      BP
                POP  BP
                RET

;PUSH <<Nivel>>
;PUSH <<Valor>>
;PUSH <<lista>>
;CALL InsertaLista
;ADD  SP,   12
;No retorna nada, inserta el nodo en la lista (modifica lista)

InsertaLista:   PUSH BP
                MOV  BP,      SP
                PUSH EBX
                PUSH ECX
                PUSH EDX
                PUSH EAX
                PUSH N_Size
                CALL Alloc
                ADD  SP,      4
                MOV  EDX,     [BP+8]
                MOV  EBX,     [EDX]
OtroIns:        CMP  EBX,   NULL
                JZ   Inserta
                CMP  [EBX+Nivel], [BP+16]
                JP   Inserta
                MOV  ECX,     EBX
                MOV  EBX,     [EBX+Sig]
                JMP  OtroIns
Inserta:        MOV  [EAX+ValorN], [BP+12]
                MOV  [EAX+Nivel],  [BP+16]
                CMP  [EDX],   NULL
                JNZ  ListaNoVacia
                MOV  [EDX],   EAX
                MOV  [EAX+Sig], NULL
                JMP  InsertaFin
ListaNoVacia:   CMP  EBX,   [EDX]
                JNZ  InsMedio
                MOV  [EAX+Sig], EBX
                MOV  [EDX],   EAX
                JMP  InsertaFin
InsMedio:       MOV  [ECX+Sig], EAX
                MOV  [EAX+Sig], EBX
InsertaFin:     POP  EAX
                POP  EDX
                POP  ECX
                POP  EBX
                MOV  SP,      BP
                POP  BP
                RET

main:           CALL Heap_init
                PUSH A_Size
                CALL Alloc
                ADD  SP,      4
                PUSH EAX            ;MANDAMOS el puntero a arbol, ponele que se inicializa
                CALL CrearLPN
                ADD  SP,      4
                RET