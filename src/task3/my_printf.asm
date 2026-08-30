section .note.GNU-stack

section .text

extern putc
extern stdout

global my_printf

my_printf:
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13
	push r14
	push r15

	; rezervam 120 bytes pe stiva pentru argumentele salvate si bufferul de cifre
	sub rsp, 120

	; salvez prima valoare pentru afisare, venita in rsi
	mov [rbp -48], rsi
	; salvez a doua valoare pentru afisare, venita in rdx
	mov [rbp -56], rdx
	; salvez a treia valoare pentru afisare, venita in rcx
	mov [rbp -64], rcx
	; salvez a patra valoare pentru afisare, venita in r8
	mov [rbp -72], r8
	; salvez a cincia valoare pentru afisare, venita in r9
	mov [rbp -80], r9

	; rbx tine pozitia curenta din sirul primit
	mov rbx, rdi

	; r12 tine cate valori pentru afisare am folosit pana acum
	xor r12d, r12d

	; r13 tine numarul total de caractere afisate
	xor r13d, r13d

; bucla principala care citeste sirul primit caracter cu caracter
main_loop:
	; citesc caracterul curent din format in al
	mov al, [rbx]
	; daca al este 0, am terminat afisarea
	test al, al
	jz print_end

	; verific daca acest caracter este %
	cmp al, '%'

	; daca nu este %, il afisez ca un caracter normal
	jne ordinary_char

	; daca este %, trebuie sa verific ce urmeaza dupa el
	jmp format_procent

; cazul in care caracterul curent este un caracter normal
ordinary_char:
	; afisez caracterul aflat in al
	call output_char

	; trec la urmatorul caracter din sir
	inc rbx

	jmp main_loop

; cazul in care am gasit caracterul %
format_procent:
	; trec peste % 
	inc rbx
	; citesc caracterul de dupa %
	mov al, [rbx]

	;verific daca e s si afisez un string
	cmp al, 's'
	je format_string

	; daca este c, afisam un caracter
	cmp al, 'c'
	je format_char

	; daca este l, verific daca este cazul pentru %lu
	cmp al, 'l'
	je format_long

	; daca nu recunosc ce este dupa %, afisez caracterul respectiv
	call output_char

	; trec la urmatorul caracter din format
	inc rbx

	jmp main_loop

; cazul pentru specificatorul %s
format_string:

	call get_next_arg

	; valoarea este adresa stringului, deci o pun in rdi
	mov rdi, rax

	; afisez stringul caracter cu caracter
	call output_string

	;trecem peste specificatorul s
	inc rbx

	jmp main_loop

format_char:
	call get_next_arg

	; al contine partea de jos din rax, adica valoarea caracterului
	mov al, al

	; afisez caracterul
	call output_char

	;trec peste litera c
	inc rbx

	jmp main_loop

format_long:

	; verific daca am %lu
	cmp byte [rbx + 1], 'u'
	; daca nu urmeaza u, tratez l ca text normal
	jne skip_long

	call get_next_arg

	; afisez valoarea din rax ca numar unsigned long
	call output_unsigned_long

	; trec peste literele l si u
	add rbx, 2

	jmp main_loop

skip_long:
	; iau caracterul curent din sir
	mov al, [rbx]
	call output_char

	; trec la urmatorul caracter din sir
	inc rbx

	jmp main_loop

print_end:
	; returnez numarul de caractere afisate
	mov eax, r13d
	; eliberez cei 120 bytes rezervati pe stiva
	add rsp, 120

	pop r15
	pop r14
	pop r13
	pop r12
	pop rbx

	leave 
	ret

output_char:
	;aliniez stiva
	sub rsp, 8

	; mut caracterul din al in edi, extins la int pentru putc
	movzx edi, al

	; pun stdout in rsi, locul unde se face afisarea
	mov rsi, [rel stdout]

	call putc

	; refac cei 8 bytes folositi pentru aliniere
	add rsp, 8

	; cresc contorul de caractere afisate
	inc r13d
	ret

output_string:
	push r15
	mov r15, rdi

.string_loop:
	; citesc caracterul curent din string
	mov al, [r15]
	; verific daca am ajuns la terminatorul 0
	test al, al
	jz .string_end

	call output_char
	; trec la urmatorul caracter din string
	inc r15
	jmp .string_loop

.string_end:
	pop r15
	ret

get_next_arg:

	cmp r12, 5
	; daca am folosit primele 5 valori, urmatoarea valoare este pe stiva
	jae .arg_from_stack

	; copiez numarul valorii curente in rax
	mov rax, r12
	; inmultesc cu 8, fiecare valoare salvata ocupa 8 bytes
	shl rax, 3

	; pornesc de la adresa primei valori salvate, adica rbp - 48
	lea rdx, [rbp - 48]
	; ajung la valoarea dorita scazand indexul inmultit cu 8
	sub rdx, rax

	mov rax, [rdx]
	;cresc contorul
	inc r12
	ret

.arg_from_stack:
	; copiez numarul valorii curente in rax
	mov rax, r12
	; primele 5 valori de afisat au venit in registre
	sub rax, 5

	; citesc valoarea de pe stiva apelantului
	; rbp + 16 este prima valoare aflata pe stiva dupa rbp vechi si adresa de retur
	mov rax, [rbp + 16 + rax * 8]

	;cresc contorul
	inc r12
	ret

output_unsigned_long:
	;aliniez stiva
	sub rsp, 8

	; daca numarul nu este 0, il convertesc in cifre
	test rax, rax
	jne .convert_nr

	;afisez caracterul 0
	mov al, '0'
	call output_char

	;refac cei 8 bytes
	add rsp, 8
	ret

.convert_nr:
	; r14 tine adresa bufferului unde salvez cifrele numarului
	lea r14, [rbp -120]
	; r15 tine numarul de cifre salvate in buffer
	xor r15d, r15d

.digit_loop:
	xor rdx, rdx

	; pun baza 10 in r10 pentru conversia in zecimal
	mov r10, 10
	; impart rdx:rax la 10, catul ramane in rax, restul ramane in rdx
	div r10

	; transform restul in caracter ascii
	add dl, '0'
	; salvez cifra in buffer
	mov [r14 + r15], dl
	;cresc nr de cifre
	inc r15

	;daca mai am cifre de extras continui
	test rax, rax
	jne .digit_loop

.print_digits_loop:
	; scad indexul ca sa iau ultima cifra salvata
	dec r15
	; citesc cifra curenta din buffer
	mov al, [r14 + r15]
	call output_char

	;verific daca mai am cifre de afisat
	cmp r15, 0
	jne .print_digits_loop

	;refac cei 8 bytes
	add rsp, 8
	ret


