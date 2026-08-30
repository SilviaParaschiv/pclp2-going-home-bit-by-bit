section .note.GNU-stack


section .text

extern malloc
extern calloc
extern realloc
extern free

global check_langford
global generate_langford_sequences

check_langford:
	push rbp
	mov rbp, rsp

	xor eax, eax

	;daca pointerul la vector e null, termin functia cu 0
	test rdi, rdi
	jz .done

	; daca lungimea < 0 , termin functia cu 0
	test esi, esi
	jle .done

	; daca lungimea este impara, nu poate fi secventa langford valida
	test esi, 1
	jnz .done

	; calculez n ca lungime / 2
	mov r8d, esi
	;impart la 2
	shr r8d, 1

	; initializez indexul de parcurgere cu 0
	xor r9d, r9d

.check_each_elem:
	; compar indexul curent cu lungimea vectorului
	cmp r9d, esi
	jge .check_counts

	; citesc elementul curent din vector
	mov edx, dword [rdi + r9*4]

	; daca elementul este sub 1, secventa nu este valida
	cmp edx, 1
	jl .fail

	; daca elementul este mai mare decat n, secventa nu este valida
	cmp edx, r8d
	jg .fail

	; copiez indexul curent in r10d ca sa verific pozitia din stanga
	mov r10d, r9d
	; scad valoarea elementului din index
	sub r10d, edx
	; mai scad 1 pentru ca intre cele doua aparitii trebuie sa fie edx pozitii
	sub r10d, 1

	; daca pozitia din stanga este negativa, verific pozitia din dreapta
	cmp r10d, 0
	jl .check_right

	; compar elementul din stanga cu elementul curent
	mov r11d, dword [rdi +r10 * 4]
	cmp r11d, edx
	; daca sunt egale, elementul curent respecta regula langford
	je .element_ok

.check_right:
	; copiez indexul curent in r10d ca sa calculez pozitia din dreapta
	mov r10d, r9d
	; adaug valoarea elementului la index
	add r10d, edx
	; mai adaug 1 pentru distanta ceruta
	add r10d, 1

	; daca pozitia din dreapta este in afara vectorului, secventa nu este valida
	cmp r10d, esi
	jge .fail

	; compar elementul din dreapta cu elementul curent
	mov r11d, dword [rdi + r10*4]
	cmp r11d, edx
	; daca nu sunt egale, secventa nu este valida
	jne .fail

; elementul curent are pereche corecta
.element_ok:
	; trec la urmatorul element din vector si continui verificarea
	inc r9d
	jmp .check_each_elem

; verific daca fiecare numar apare exact de doua ori
.check_counts:
	; incep verificarea de la numarul 1
	mov r9d, 1

; parcurg toate valorile k de la 1 la n
.count_for_each_k:
	; daca am trecut de n, secventa este valida
	cmp r9d, r8d
	jg .success

	; r10d tine cate aparitii are valoarea k
	xor r10d, r10d
	;cu ecx parcurg vectorul
	xor ecx, ecx

; numar de cate ori apare k in vector
.count_loop:
	; daca am ajuns la finalul vectorului, verific numarul de aparitii
	cmp ecx, esi
	jge .after_count_loop

	; citesc elementul curent din vector
	mov edx, dword [rdi + rcx * 4]
	; daca nu este egal cu k, nu cresc numarul de aparitii
	cmp edx, r9d
	jne .not_equal

	; cresc numarul de aparitii pentru k
	inc r10d

.not_equal:
	; trec la urmatoarea pozitie din vector
	inc ecx
	jmp .count_loop

; am terminat de numarat aparitiile pentru k
.after_count_loop:
	; verific daca k apare exact de doua ori
	cmp r10d, 2
	jne .fail

	; trec la urmatoarea valoare k
	inc r9d
	jmp .count_for_each_k

.success:
	; returnez 1 pentru secventa valida
	mov eax, 1
	jmp .done

.fail:
	; returnez 0 pentru secventa invalida
	xor eax, eax

.done:
	leave
	ret


; verific daca o valoare exista deja in secventa
already_used:
	push rbp
	mov rbp, rsp

	; pun 0 in eax ca rezultat initial
	xor eax, eax
	;index =0
	xor ecx, ecx

; parcurg vectorul ca sa caut valoarea
.loop:
	; daca am ajuns la final, valoarea nu a fost gasita
	cmp ecx, esi
	jge .not_found

	; compar elementul curent cu valoarea cautata
	mov r8d, dword [rdi + rcx * 4]
	cmp r8d, edx
	je .found

	inc ecx
	jmp .loop

.found:
	; returnez 1 pentru ca valoarea exista deja
	mov eax, 1
	jmp .done

.not_found:
	; returnez 0 pentru ca valoarea nu exista in vector
	xor eax, eax

.done:
	leave
	ret

; salvez o secventa completa in lista de rezultate
save_seq:
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13
	push r14
	push r15

	;aliniez stiva
	sub rsp, 8

	; salvez secventa curenta in r12
	mov r12, rdi
	; salvez lungimea secventei in r13d
	mov r13d, esi
	; salvez adresa vectorului de rezultate in r14
	mov r14, rdx
	; salvez adresa numarului de solutii in r15
	mov r15, rcx
	; salvez adresa capacitatii in rbx
	mov rbx, r8

	; verific daca numarul de solutii este diferit de capacitate
	mov eax, dword [r15]
	cmp eax, dword [rbx]
	jne .capacity_ok

	; citesc capacitatea curenta
	mov esi, dword [rbx]
	;o dublez
	shl esi, 1

	; citesc pointerul actual al vectorului de rezultate
	mov rdi, qword [r14]
	; calculez dimensiunea noua in bytes pentru vectorul de pointeri, un pointer are 8 bytes
	imul rsi, rsi, 8
	; redimensionez vectorul de rezultate
	call realloc

	; daca realloc a esuat, ies fara sa salvez secventa
	test rax, rax
	jz .done

	; actualizez pointerul vectorului de rezultate
	mov qword [r14], rax
	; dublez capacitatea
	shl dword [rbx], 1

; am capacitate suficienta pentru o secventa noua
.capacity_ok:
	; pun lungimea secventei in edi
	mov edi, r13d
	; calculez cati bytes ocupa secventa, adica lungime * 4 (int ocupa 4 bytes)
	imul rdi, rdi, 4

	call malloc

	; daca malloc a esuat, ies fara sa salvez secventa
	test rax, rax
	jz .done

	; r10 tine adresa copiei nou alocate
	mov r10, rax

	; citesc vectorul de rezultate
	mov r11, qword [r14]
	; citesc numarul curent de solutii
	mov eax, dword [r15]
	; pun adresa copiei in vectorul de rezultate
	mov qword [r11 + rax* 8], r10

	; initializez indexul de copiere cu 0
	xor ecx, ecx

.copy_loop:
	; daca am copiat toate elementele, termin copierea
	cmp ecx, r13d
	jge .copy_done

	; citesc elementul curent din secventa initiala
	mov eax, dword [r12 + rcx * 4]
	; scriu elementul curent in copia secventei
	mov dword [r10 + rcx * 4], eax

	; trec la urmatorul element
	inc ecx
	jmp .copy_loop

.copy_done:
	; cresc numarul de solutii salvate
	inc dword [r15]

.done:
	;refac cei 8 bytes
	add rsp, 8

	pop r15
	pop r14
	pop r13
	pop r12
	pop rbx

	leave 
	ret

; construiesc recursiv toate secventele langford
build_sequence:
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13
	push r14
	push r15

	; rezerv 40 bytes pentru variabile locale
	sub rsp, 40

	; salvez n in r12d
	mov r12d, edi
	; salvez pozitia de pornire in r13d
	mov r13d, esi
	; salvez adresa secventei curente in r14
	mov r14, rdx
	; salvez adresa vectorului de rezultate in r15
	mov r15, rcx
	; salvez adresa numarului de solutii in rbx
	mov rbx, r8

	; salvez adresa capacitatii pe stiva locala
	mov qword [rbp - 64], r9

	mov eax, r12d
	; calculez lungimea secventei ca 2 * n
	shl eax, 1
	; salvez lungimea secventei pe stiva
	mov dword [rbp - 48], eax

; caut prima pozitie libera din secventa
.find_free:
	; citesc lungimea secventei
	mov eax, dword [rbp - 48]

	; daca am trecut de final, secventa este completa
	cmp r13d, eax
	jge .full_seq

	; citesc valoarea de pe pozitia curenta
	mov eax, dword [r14 + r13 * 4]
	; daca pozitia este libera, incerc sa pun valori pe ea
	cmp eax, 0
	je .found_pos

	inc r13d
	jmp .find_free

; cazul in care secventa este completa
.full_seq:
	; pun secventa curenta in rdi pentru save_seq
	mov rdi, r14
	; pun lungimea secventei in esi
	mov esi, dword [rbp - 48]
	; pun adresa vectorului de rezultate in rdx
	mov rdx, r15
	; pun adresa numarului de solutii in rcx
	mov rcx, rbx
	; pun adresa capacitatii in r8
	mov r8, qword [rbp - 64]
	call save_seq
	jmp .done

; am gasit o pozitie libera unde incerc sa pun valori
.found_pos:
	; pornesc k de la 1
	mov dword [rbp - 52], 1

; incerc fiecare valoare k de la 1 la n
.for_k:
	; citesc valoarea curenta k
	mov eax, dword [rbp - 52]

	; daca k este mai mare decat n, nu mai am ce incerca
	cmp eax, r12d
	jg .done

	; pun pozitia curenta in eax
	mov eax, r13d
	; calculez a doua pozitie pentru k
	add eax, dword [rbp - 52]
	; mai adaug 1 pentru regula langford
	add eax, 1
	; salvez a doua pozitie pe stiva
	mov dword [rbp -56], eax

	; verific daca a doua pozitie depaseste lungimea secventei
	cmp eax, dword [rbp - 48]
	jge .next_k

	; daca a doua pozitie nu este libera, incerc urmatorul k
	mov eax, dword [rbp - 56]
	cmp dword [r14 + rax * 4], 0
	jne .next_k

	; pun secventa curenta in rdi pentru already_used
	mov rdi, r14
	; pun lungimea secventei in esi
	mov esi, dword [rbp - 48]
	; pun k in edx
	mov edx, dword [rbp - 52]
	
	; verific daca k a fost deja folosit in secventa
	call already_used

	; verific rezultatul intors de already_used
	cmp eax, 0
	; daca k exista deja, incerc urmatorul k
	jne .next_k

	; citesc k in eax
	mov eax, dword [rbp - 52]
	; pun k pe prima pozitie libera
	mov dword [r14 + r13 * 4], eax

	; citesc a doua pozitie pentru k
	mov edx, dword [rbp - 56]
	; pun k pe a doua pozitie calculata
	mov dword [r14 + rdx * 4], eax

	; pun n in edi pentru apelul recursiv
	mov edi, r12d
	; pun pozitia curenta in esi
	mov esi, r13d
	; incep cautarea de la pozitia urmatoare
	inc esi
	; pun secventa curenta in rdx
	mov rdx, r14
	; pun adresa vectorului de rezultate in rcx
	mov rcx, r15
	; pun adresa numarului de solutii in r8
	mov r8, rbx
	; pun adresa capacitatii in r9
	mov r9, qword [rbp - 64]
	; continui constructia secventei prin apel recursiv
	call build_sequence

	; golesc prima pozitie pe care am pus k ca sa pot incerca alte variante
	mov dword [r14 + r13 * 4], 0

	; citesc a doua pozitie pe care am pus k
	mov eax, dword [rbp -56]
	; golesc si a doua pozitie ca sa revin la starea anterioara
	mov dword [r14 + rax * 4], 0

.next_k:
	; cresc k cu 1
	inc dword [rbp - 52]
	jmp .for_k

.done:
; eliberez cei 40 bytes rezervati pentru variabile locale
	add rsp, 40
	pop r15
	pop r14
	pop r13
	pop r12
	pop rbx

	leave
	ret

generate_langford_sequences:
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13
	push r14
	push r15

	; rezerv 40 bytes pentru variabile locale
	sub rsp, 40

	; salvez n in r12d
	mov r12d, edi
	; salvez adresa numarului de solutii in r13
	mov r13, rsi

	; verific daca adresa pentru numarul de solutii este null
	test r13, r13
	jz .return_null

	; initializez numarul de solutii cu 0
	mov dword [r13], 0

	; daca n nu este pozitiv, returnez null
	cmp r12d, 0
	jle .return_null

	mov eax, r12d
	; pastrez restul impartirii lui n la 4
	and eax, 3

	; verific daca n % 4 este 0
	cmp eax, 0
	je .valid_n

	; verific daca n % 4 este 3
	cmp eax, 3
	je .valid_n
	
	; daca n nu respecta regula, returnez null
	jmp .return_null

.valid_n:
	mov eax, r12d
	; calculez lungimea secventei ca 2 * n
	shl eax, 1
	; salvez lungimea secventei pe stiva
	mov dword [rbp -44], eax

	; pun lungimea secventei in edi pentru calloc
	mov edi, dword [rbp - 44]
	; pun 4 in esi deoarece fiecare element int are 4 bytes
	mov esi, 4
	call calloc

	test rax, rax
	jz .return_null

	mov r14, rax
	; initializez capacitatea vectorului de rezultate cu 16
	mov dword [rbp -52], 16

	; pun 128 bytes in edi pentru malloc
	; 128 inseamna 16 pointeri * 8 bytes fiecare
	mov edi, 128
	call malloc

	test rax, rax
	jz .free_seq_return_null

	; salvez pointerul vectorului de rezultate pe stiva
	mov qword [rbp - 64], rax

	; pun n in edi pentru build_sequence
	mov edi, r12d
	; pun pozitia initiala 0 in esi
	xor esi, esi
	; pun secventa de lucru in rdx
	mov rdx, r14
	; pun adresa vectorului de rezultate in rcx
	lea rcx, [rbp - 64]
	; pun adresa numarului de solutii in r8
	mov r8, r13
	; pun adresa capacitatii in r9
	lea r9, [rbp - 52]
	; generez toate secventele
	call build_sequence

	mov rdi, r14
	call free

	; daca exista solutii, returnez vectorul de rezultate
	cmp dword [r13], 0
	jne .return_ans

	; eliberez vectorul de rezultate pentru ca nu contine solutii
	mov rdi, qword [rbp - 64]
	call free

	jmp .return_null

.return_ans:
	; pun vectorul de rezultate in rax ca valoare de return
	mov rax, qword [rbp - 64]
	jmp .done

.free_seq_return_null:
	; pun secventa de lucru in rdi pentru free
	mov rdi, r14
	call free

.return_null:
	; pun 0 in rax
	xor rax, rax

.done:
	; eliberez cei 40 bytes rezervati pentru variabile locale
	add rsp, 40

	pop r15
	pop r14
	pop r13
	pop r12
	pop rbx

	leave
	ret
