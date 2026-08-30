section .note.GNU-stack

section .data

; 10 este newline, iar 0 este terminatorul de string c
heavy_msg db "The number is heavy", 10, 0
; 10 este newline, iar 0 este terminatorul de string c
not_heavy_msg db "The number is not heavy", 10, 0
; format pentru afisarea unui int
; 10 este newline, iar 0 este terminatorul de string c
int_fmt db "%d", 10, 0

section .text

extern printf

global ave
global switch_cases
global heavy
global flat_matrix

ave:
	push rbp
	mov rbp, rsp
	xor rax, rax
	mov r8d, edx

; bucla prin care parcurg sirul sursa caracter cu caracter
ave_loop:
	; citesc caracterul curent din sirul sursa si il extind la int
	movzx eax, byte [rdi]

	; daca al este 0, sirul s-a terminat
	test al, al
	je ave_done

	; scad codul ascii pentru A ca sa transform litera intr-un indice pornind de la 0
	sub eax, 'A'
	; adaug deplasarea primita ca parametru
	add eax, r8d

	; pun 31 in ecx pentru operatia de modulo 31
	mov ecx, 31
	; extind semnul lui eax in edx pentru impartirea cu semn
	cdq
	; impart edx:eax la 31, iar restul ramane in edx
	idiv ecx

	; adaug inapoi codul ascii pentru A ca sa transform indicele in litera
	add edx, 'A'
	; scriu caracterul rezultat in sirul destinatie
	mov byte [rsi], dl

	; trec la urmatorul caracter din sirul sursa
	inc rdi
	; trec la urmatoarea pozitie din sirul destinatie
	inc rsi
	jmp ave_loop

ave_done:
	; pun terminatorul de string 0 la finalul sirului destinatie
	mov byte [rsi], 0
	leave
	ret

; functie care schimba literele mici in mari si literele mari in mici
switch_cases:
	push rbp
	mov rbp, rsp
	xor rcx, rcx

; bucla prin care parcurg sirul caracter cu caracter
.loop:
	xor eax, eax
	; citesc caracterul curent din sirul sursa
	mov al, byte [rdi + rcx]

	; daca al este 0, sirul s-a terminat
	cmp al, 0
	je .done

	; daca este mai mica decat a, nu este litera mica si verific daca este litera mare
	cmp al, 'a'
	jl .check_upper

	; daca este mai mare decat z, nu este litera mica si verific daca este litera mare
	cmp al, 'z'
	jg .check_upper

	; scad 32 ca sa transform litera mica in litera mare
	sub al, 32
	jmp .store

.check_upper:
	; daca este mai mica decat A, nu o modific
	cmp al, 'A'
	jl .store

	; daca este mai mare decat Z, nu o modific
	cmp al, 'Z'
	jg .store

	; adaug 32 ca sa transform litera mare in litera mica
	add al, 32

.store:
	; scriu caracterul curent in sirul destinatie
	mov byte [rsi + rcx], al
	inc rcx
	jmp .loop

.done:
	; pun terminatorul de string 0 la finalul sirului destinatie
	mov byte [rsi + rcx], 0
	leave
	ret

heavy:
	push rbp
	mov rbp, rsp

	; daca numarul este pozitiv sau 0, nu este heavy
	cmp edi, 0
	jge .not_heavy

	mov eax, edi
	; mut partea superioara a numarului in partea de jos
	; 16 inseamna ca pastrez in al informatia din bitii 16-23 ai numarului initial
	shr eax, 16

	; verific daca byte-ul obtinut este 0
	cmp al, 0
	je .not_heavy

.heavy_case:
	; pun adresa mesajului heavy in rdi pentru printf
	lea rdi, [rel heavy_msg]
	xor eax, eax
	call printf
	jmp .done

.not_heavy:
	; pun adresa mesajului not heavy in rdi pentru printf
	lea rdi, [rel not_heavy_msg]
	xor eax, eax
	call printf

.done:
	leave
	ret

flat_matrix:
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13
	push r14
	push r15

	;aliniez stiva
	sub rsp, 8

	; salvez adresa matricei in r12
	mov r12, rdi
	; salvez dimensiunea matricei in r13d
	mov r13d, esi

	; daca n <= 0, nu am nimic de afisat
	cmp r13d, 0
	jle .done

	; copiez n in r15d
	mov r15d, r13d
	; inmultesc n cu 4 deoarece fiecare element int ocupa 4 bytes
	shl r15d, 2

	; initializez indexul coloanei cu 0
	xor r14d, r14d

.col_loop:
	; daca am trecut de ultima coloana, termin functia
	cmp r14d, r13d
	jge .done

	; calculez adresa primului element de pe coloana curenta
	; r14 * 4 inseamna coloana * sizeof int
	lea rbx, [r12 + r14 *4]

	; citesc primul element de pe coloana curenta
	mov eax, dword [rbx]
	; il pun ca maxim initial pentru coloana curenta
	mov r11d, eax

	; pornesc de la randul 1, deoarece randul 0 este deja folosit ca maxim initial
	mov ecx, 1

.row_loop:
	; daca am verificat toate randurile, afisez maximul coloanei
	cmp ecx, r13d
	jge .print_max

	; trec la urmatorul rand pe aceeasi coloana
	; r15 contine n * 4 bytes
	add rbx, r15

	; citesc elementul de pe randul curent si coloana curenta
	mov eax, dword [rbx]

	; compar elementul curent cu maximul gasit pana acum
	cmp eax, r11d
	jle .next_row

	; actualizez maximul cu elementul curent
	mov r11d, eax

.next_row:
	; cresc indexul randului
	inc ecx
	jmp .row_loop

; afisez maximul gasit pe coloana curenta
.print_max:

	lea rdi, [rel int_fmt]
	mov esi, r11d
	xor eax, eax
	call printf

	; trec la urmatoarea coloana
	inc r14d
	jmp .col_loop

.done:
	;refac cei 8 bytes folositi pt aliniere
	add rsp, 8

	pop r15
	pop r14
	pop r13
	pop r12
	pop rbx

	leave
	ret
