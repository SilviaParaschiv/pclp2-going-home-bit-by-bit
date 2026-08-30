section .note.GNU-stack

section .rodata
;format pentru afisare
; 10 este codul ASCII pentru newline, iar 0 este terminatorul de string C.
fmt_err:   		db "Error: len <= %d", 10, 0
fmt_empty: 		db "The vector is empty", 10, 0
fmt_start: 		db "v -> {(", 0
fmt_elem:  		db "[%d]", 0
fmt_empty_slot: db "[]", 0
fmt_end: 		db "), %d, %d}", 10, 0


section .text

extern malloc
extern realloc
extern free
extern printf


global new_vector
global set_element
global get_element
global push_element
global pop_element
global print_vector
global free_vector

;	struct vector {
;		int *arr;
;		int len;
;		int cap;
;	}

;functie helper care afiseaza eroarea pentru index invalid.
print_len_error:
	push rbp
	mov rbp, rsp

	;mut indexul primit in esi, al doilea arg pt printf
	mov esi, edi
	;pun adresa formatului de eroare in rdi, primul arg pt printf
	lea rdi, [rel fmt_err]

	xor eax, eax
	call printf

	leave
	ret

;functie helper care verifica daca un index este valid.
valid_index:
	push rbp
	mov rbp, rsp

	;dc imndexul e < 0 atunci e invalid 
	cmp esi, 0
	jl .bad

	;dc indexul e >= cu len, atunci e invalid
	;8 e offsetul campului len
	cmp esi, dword [rdi + 8]
	jge .bad

	;altfel indexul e valid
	mov eax, 1
	jmp .done

;dc indexul e invalid 
.bad:
	xor eax, eax

.done:
	leave
	ret

resize_vector:
	push rbp
	mov rbp, rsp

	push rbx
	push r12

	;aliniez stiva
	sub rsp, 8

	;pointerul la vector in rbx
	mov rbx, rdi
	;noua capacitate in r12d
	mov r12d, esi

	; pun vector->arr in rdi, primul argument pentru realloc
	; 0 este offsetul campului arr din structura vector
	mov rdi, qword [rbx + 0]
	mov esi, r12d

	;inmultim cu 4 pt ca int are 4 bytes
	shl esi, 2
	call realloc

	;verific dc realloc a returnat null
	test rax, rax
	jz .fail

	; actualizez vector->arr cu pointerul nou intors de realloc
	; 0 este offsetul campului arr din structura vector
	mov qword [rbx + 0], rax
	; actualizez vector->cap cu noua capacitate
	; 12 este offsetul campului cap din structura vector
	mov dword [rbx + 12], r12d

	;returnez 1, redimensionat cu succes
	mov eax, 1
	jmp .done

.fail:
	xor eax, eax

.done:
	;refac cei 8 bytes scazuti pt alinierea stivei
	add rsp, 8
	pop r12
	pop rbx
	leave
	ret

; functie helper care se asigura ca exista loc pentru un element nou
ensure_capacity:
	push rbp
	mov rbp, rsp

	push rbx

	; 8 bytes sunt scazuti pentru alinierea stivei inainte de call
	sub rsp, 8

	mov rbx, rdi

	; citesc vector->len in eax
	; 8 este offsetul campului len din structura vector
	mov eax, dword [rbx + 8]

	; compar len cu vector->cap
	; 12 este offsetul campului cap din structura vector
	cmp eax, dword [rbx + 12]

	;dc len < cap nu redimensionam
	jl .done

	; citesc vector->cap in esi ca sa calculez noua capacitate
	; 12 este offsetul campului cap din structura vector
	mov esi, dword [rbx + 12]
	;dublez capacitatea
	shl esi, 1

	;1 e capacitatea minima accepata
	cmp esi, 1
	jge .cap_ok

	;1 e capacitatea minima accepata
	mov esi, 1

;capacitatea noua este valida
.cap_ok:
	mov rdi, rbx
	call resize_vector

.done:
	;refac cei 8 bytes scazuti la aliniere
	add rsp, 8
	pop rbx
	leave
	ret

;functie helper care micsoreaza vectorul daca este nevoie
shrink_if_needed:
	push rbp
	mov rbp, rsp

	push rbx
	; 8 bytes sunt scazuti pentru alinierea stivei inainte de call
	sub rsp, 8
	mov rbx, rdi

	; 12 este offsetul campului cap din structura vector
	mov eax, dword [rbx + 12]
	;1 e capacitatea minima 
	cmp eax, 1
	jle .done

	mov ecx, eax
	;fac cap/2
	sar ecx, 1

	; compar vector->len cu cap / 2
	; 8 este offsetul campului len din structura vector
	cmp dword [rbx + 8], ecx
	;dc len>cap/2 nu redimensionez
	jg .done

	mov esi, eax
	;fac cap/2
	sar esi, 1

	;dc noua cap e >1 redimensionez
	cmp esi, 1
	jge .resize

	;1 e cap minima admisa
	mov esi, 1

.resize:
	mov rdi, rbx
	call resize_vector

.done:
	;refac cei 8 bytes scazuti pt alinierea stivei
	add rsp, 8
	pop rbx
	leave
	ret


; functie helper care afiseaza un slot din vector
print_slot:
	push rbp
	mov rbp, rsp

	push rbx
	push r12

	; 8 bytes sunt scazuti pentru alinierea stivei 
	sub rsp, 8
	mov rbx, rdi
	;salvez indexul slotului in r12d
	mov r12d, esi

	; compar indexul slotului cu vector->len
	; 8 este offsetul campului len din structura vector
	cmp r12d, dword [rbx + 8]
	;dc index >=len, slotul e gol
	jge .emply_slot

	; citesc vector->arr in rax
	;0 e offsetul campului arr
	mov rax, qword [rbx + 0]
	; citesc arr[index] in esi pentru printf
	;4 e dimensiunea unui int
	mov esi, dword [rax + r12 * 4]

	lea rdi, [rel fmt_elem]
	xor eax, eax
	call printf

	jmp .done

.emply_slot:
	lea rdi, [rel fmt_empty_slot]
	xor eax, eax
	call printf

.done:
	;refac cei 8 bytes scazuti pt alinierea stivei
	add rsp, 8
	pop r12
	pop rbx
	leave 
	ret	

new_vector:
	push rbp
	mov rbp, rsp

	push rbx
	push r12

	;8 bytes scazuti pt alinierea stivei
	sub rsp, 8

	;dc cap >= 1 il pastrez
	cmp edi, 1
	jge .cap_ok

	;1 e cap minima acceptata
	mov edi, 1

.cap_ok:
	;salvez cap initiala in r12d
	mov r12d, edi

	; 16 este dimensiunea structurii vector: 8 bytes pointer + 4 bytes len + 4 bytes cap
	mov edi, 16
	;aloc memorie pt structura vector
	call malloc

	;dc malloc a esuat returnez null
	test rax, rax
	jz .return_null

	;pointer la structura vector
	mov rbx, rax

	;cap initiala
	mov edi, r12d
	;inmultesc cu 4 pt int
	shl edi, 2
	call malloc

	test rax, rax
	;dc alocarea a esuat, eliberez structura
	jz .free_vec_return_null

	; setez vector->arr cu pointerul returnat de malloc
	;0 e offsetul cp arr
	mov qword [rbx + 0], rax
	; setez vector->arr cu pointerul returnat de malloc
	; 8 e offsetul cp len
	mov dword [rbx + 8], 0
	;12 e offsetul cp cap
	mov dword [rbx + 12], r12d

	;returnez pointerul la vector in rax
	mov rax, rbx
	jmp .done

.free_vec_return_null:
	mov rdi, rbx
	call free

.return_null:
	xor rax, rax

.done:
	;refac cei 8 bytes scazuti la alinierea stivei
	add rsp, 8
	pop r12
	pop rbx
	leave
	ret

set_element:
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13

	;aliniez stiva
	sub rsp, 8

	;pointer la vector in rbx
	mov rbx, rdi
	;val care trebuie scrisa in r12d
	mov r12d, esi
	;indexul unde trebuie sa scriem in r13d
	mov r13d, edx

	mov esi, r13d
	call valid_index

	;dc indexul nu e valid -> eroare
	cmp eax, 1
	jne .error

	; citesc vector->arr in rax
	;0 e offset pt arr
	mov rax, qword [rbx + 0]
	; scriu valoarea in arr[index]
	;4 e din unui int in bytes
	mov dword [rax + r13 *4], r12d

	;returnez indexul nemodificat
	mov eax, r13d
	jmp .done

.error:
	mov edi, r13d
	;afisez mesajul de eroare
	call print_len_error
	;returnez -1 la eroare
	mov eax, -1

.done:
	;refac cei 8 bytes
	add rsp, 8
	pop r13
	pop r12
	pop rbx
	leave
	ret

get_element:
	push rbp
	mov rbp, rsp

	push rbx
	push r12

	;aliniez stiva
	sub rsp, 8

	;pointer la vector in rbx
	mov rbx, rdi
	;indexul citit in r12d
	mov r12d, esi

	call valid_index

	;dc indexul nu e valid->eroare
	cmp eax, 1
	jne .error

	;0 e offset pt arr
	mov rax, qword [rbx + 0]
	; citesc arr[index] si pun valoarea in eax pentru return
	;4 e dim unui int in bytes
	mov eax, dword [rax +r12*4]
	jmp .done

.error:
	mov edi, r12d
	call print_len_error
	;returnez -1 in caz de eroare
	mov eax, -1

.done:
	;refac cei 8 bytes
	add rsp, 8

	pop r12
	pop rbx
	leave
	ret

push_element:
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13

	;aliniez stiva
	sub rsp, 8

	mov rbx, rdi
	;val de adugat in r12d
	mov r12d, esi

	mov rdi, rbx
	;verific si maresc capacitatea daca e nevoie
	call ensure_capacity

	;citesc vector->len care este indexul la care vom adauga elementul
	;8 e offsetul cp len
	mov r13d, dword [rbx + 8]

	;citesc vector->arr
	;0 e offsetul cp arr
	mov rax, qword [rbx + 0]

	;scriu valoarea noua in arr[len]
	;4 e dim unui int in bytes
	mov dword [rax +r13*4], r12d

	;incrementam len pt ca am adaugat element
	inc dword [rbx + 8]

	;retirnez indexul la care am adaugat element
	mov eax, r13d

	;refac cei 8 bytes scazuti pt aliniere
	add rsp, 8

	pop r13
	pop r12
	pop rbx

	leave 
	ret

pop_element:
	push rbp
	mov rbp, rsp

	push rbx
	push r12

	;aliniez stiva
	sub rsp, 8

	mov rbx, rdi

	; Verific daca vector->len este 0
	; 8 este offsetul campului len
	cmp dword [rbx + 8], 0

	;dc len = 0 nu avem ce scoate
	je .empty

	;vector->len --
	dec dword [rbx + 8]

	;citesc noul len, 8 e offsetul lui len
	mov eax, dword [rbx + 8]
	;citesc vector->arr, 0 e offsetul lui arr
	mov rdx, qword [rbx + 0]

	;citesc valoarea scoasa din arr[len], 4 e dim unui int
	mov r12d, dword [rdx + rax * 4]

	mov rdi, rbx
	;micsorez capacitatea daca vectorul a ramas prea gol
	call shrink_if_needed

	;returnez val scoasa
	mov eax, r12d
	jmp .done

.empty:
	lea rdi, [rel fmt_empty]
	xor eax, eax
	call printf
	;returnez -1
	mov eax, -1

.done:
	;refac cei 8 bytes
	add rsp, 8

	pop r12
	pop rbx

	leave 
	ret

print_vector:
	push rbp
	mov rbp, rsp
	push rbx
	push r12

	;aliniez stiva
	sub rsp, 8

	mov rbx, rdi

	lea rdi, [rel fmt_start]
	xor eax, eax
	call printf

	;initializez indexul de afisare cu 0
	xor r12d, r12d

.print_loop:
	;compar indexul curent cu vector->cap
	; 12 este offsetul campului cap
	cmp r12d, dword [rbx + 12]
	jge .print_end

	;afisez slotul curent
	mov rdi, rbx
	mov esi, r12d
	call print_slot

	;trec la urmatorul slot
	inc r12d
	jmp .print_loop

.print_end:
	lea rdi, [rel fmt_end]

	;pun vector->len in esi pentru primul %d din fmt_end
	; 8 este offsetul campului len
	mov esi, dword [rbx + 8]

	; pun vector->cap in edx pentru al doilea %d din fmt_end
	; 12 este offseul campului cap
	mov edx, dword [rbx + 12]

	xor eax, eax
	;afisez finalul inclusiv len si cap
	call printf

	;refac cei 8 bytes
	add rsp, 8

	pop r12
	pop rbx
	leave
	ret

free_vector:
	push rbp
	mov rbp, rsp
	push rbx

	;aliniez stiva
	sub rsp, 8

	mov rbx, rdi

	;citesc pointerul efectiv la vector din adresa primita
	mov rdi, qword [rbx]

	;verific daca e null
	test rdi, rdi
	je .free_done

	; citesc vector->arr in rax
	; 0 este offsetul campului arr
	mov rax, qword [rdi + 0]

	;dc arr e null eliberez structura vector
	test rax, rax
	jz .free_struct

	push rdi
	mov rdi, rax
	call free
	pop rdi

.free_struct:
	call free

	;setez pointerul la null dupa eliberare
	mov qword [rbx], 0

.free_done:
	;refac cei 8 bytes
	add rsp, 8
	pop rbx
	leave
	ret
