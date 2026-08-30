section .note.GNU-stack

section .rodata
; format pentru scanf, citeste maxim 63 de caractere ca string, iar 0 este terminatorul de string c
fmt_scan: db "%63s", 0
; format pentru printf, afiseaza un long, apoi newline 10, iar 0 este terminatorul de string c
fmt_out: db "%ld", 10, 0

section .text

extern scanf
extern atol
extern printf

global reverse_polish_notation

reverse_polish_notation:
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13
	push r15

	; rezervam 4160 bytes pe stiva
	; 4096 bytes sunt pentru stiva de numere, iar 64 bytes sunt pentru elementul citit
	sub rsp, 4160
	; rbx va indica inceputul zonei unde pastram stiva de numere
	lea rbx, [rsp]
	; r15 va indica bufferul de 64 bytes unde citim fiecare element cu scanf
	lea r15, [rsp + 4096]

	;r13d index al stivei initial 0
	xor r13d, r13d

; bucla principala de citire a elementelor sirului
read_token:
	; pun adresa formatului "%63s" in rdi pentru scanf
	lea rdi, [rel fmt_scan]
	; punem adresa bufferului de token in rsi pentru scanf
	mov rsi, r15
	xor eax, eax

	;citesc urmatorul element
	call scanf

	;verific daca s a citit corect elementul
	cmp eax, 1
	jne finish

	; daca elementul are mai mult de un caracter, il tratez ca numar
	cmp byte [r15 + 1], 0
	jne token_number

	;iau primul caracter in al
	mov al, [r15]

	cmp al, '+'
	je op_add

	cmp al, '-'
	je op_sub

	cmp al, '*'
	je op_mul

	cmp al, '/'
	je op_div

;dc e numar
token_number:
	mov rdi, r15
	;transform stringul citit in long
	call atol

	; salvez numarul obtinut pe stiva
	; r13 este indexul liber, iar fiecare long ocupa 8 bytes
	mov [rbx + r13 * 8], rax

	;cresc indexul stivei
	inc r13d

	jmp read_token

op_add:
;dc op e adunare
	mov r12d, 1
	jmp prepare_operands

op_sub:
;dc op e scadere
	mov r12d, 2
	jmp prepare_operands

op_mul:
;dc op e inmultire
	mov r12d, 3
	jmp prepare_operands

op_div:
;dc op e impartire
	mov r12d, 4
	jmp prepare_operands

;scot cei 2 operanzi necesari pentru operatie
prepare_operands:
	; scad varful stivei ca sa ajung la ultimul operand introdus
	dec r13d
	; fiecare valoare din stiva mea este un long si ocupa 8 bytes
	mov rcx, [rbx + r13 * 8]

	;scad din nou ca sa ajung la primul
	dec r13d
	; fiecare valoare din stiva mea este un long si ocupa 8 bytes
	mov rax, [rbx + r13 *8]

	;1 e codul pentru adunare
	cmp r12d, 1
	je do_add

	; 2 este codul pentru scadere
	cmp r12d, 2
	je do_sub

	; 3 este codul pentru inmultire
	cmp r12d, 3
	je do_mul

	jmp do_div

do_add:
	add rax, rcx
	jmp store_result

do_sub:
	sub rax, rcx
	jmp store_result

do_mul:
	imul rax, rcx
	jmp store_result

do_div:
	mov rdx, rax
	; extind semnul lui rax in rdx
	; 63 este numarul de biti deplasati pentru a obtine semnul unui long pe 64 de biti
	sar rdx, 63

	;impart nr format din rdx:rax la rcx
	idiv rcx

	;pun rezultatul pe stiva
	jmp store_result

store_result:
	;scriu rezultatul la pozitia curenta
	mov [rbx + r13 * 8], rax

	;cresc varful stivei
	inc r13d

	jmp read_token

;daca nu mai gasesc elemente de citit
finish:
	;verific daca am cel putin un rezultat pe stiva
	cmp r13d, 0
	je done

	lea rdi, [rel fmt_out]
	mov rsi, [rbx]
	xor eax, eax
	call printf

done:
	; eliberez cei 4160 bytes rezervati pe stiva
	add rsp, 4160

	pop r15
	pop r13
	pop r12
	pop rbx

	leave
	ret
