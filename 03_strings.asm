format ELF64 executable 3

; Syscalls
SYS_READ = 0
SYS_WRITE = 1
SYS_EXIT = 60

; File descriptors
STDIN = 0
STDOUT = 1
STDERR = 2


; macro para salir de la aplicacion
MACRO EXIT code {
    mov rax, SYS_EXIT         
    mov rdi, 0          
    syscall      
}

; macro para imprimir con syscall write
macro PRINT msg, len {
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov rsi, msg
    mov rdx, len
    syscall
}

; macro para imprimir solo un caracter
macro PRINTC char {
    mov rdi, char
    call print_char  
}

; macro para imprimir un numero
macro PRINTN number {
  mov rdi, number
  call print_number
}

segment readable executable

entry _start

_start:
  PRINTC '>'
  ; pasamos el control
  call print_newline
  
  ;
  mov rdi, cadena
  call str_length
  PRINTN rax ; resultado de str_lenth

  call print_newline

  ; comparamos si cadena1 == cadena2
  mov rdi, cadena1
  mov rsi, cadena2
  call str_equal


  ; checamos contenido de origen antes de copiar
  mov rsi, cadena_origen
  call str_print

  call print_newline

  ; ahora copiamos la cadena
  mov rdi, cadena_origen
  mov rsi, cadena_destino
  call str_copy

  ; checamos contenido en destino despues de copiar
  mov rsi, cadena_destino
  call str_print
  call print_newline

  ; ahora vamos a reversar la cadena rdi
  mov rdi, cadena_origen
  mov rsi, cadena_destino
  call str_reverse

  ; imprimimos contenido reverso
  mov rsi, cadena_destino
  call str_print
  call print_newline

  ; checamos si esta cadena contiene una p desde la posicion 0
  mov rdi, cadena_origen
  mov rsi, 'p'
  mov rdx, 0
  call str_indexof_char
  PRINTN rax

  call print_newline

  ; to uppercase
  mov rdi, cadena_lowercase
  call str_toupper

  ; print con soporte de nulos
  mov rsi, cadena_lowercase
  call str_print
  call print_newline

  ; busqueda numero de aparicion de cadenas
  mov rdi, haystack
  mov rsi, needle
  call str_find_times
  PRINTN rax
  call print_newline

  ; copiar 2 cadenas en 1 buffer destino
  mov rdi, destino
  mov rsi, copiar1
  mov rdx, copiar2
  call str_concat

  mov rsi, destino
  call str_print
  call print_newline



  EXIT 0


; imprime una cadena que termina en null
; Input: rsi = puntero al string
str_print:
  xor rdx, rdx
  .loop:
    cmp byte [rsi + rdx], 0
    je .end
    inc rdx
    jmp .loop
  .end:
  ;mov rsi ; rsi ya apunta a la cadena
  ;mov rdx ; rdx ya apunt a la longitud
   mov rax, SYS_WRITE
  mov rdi, STDOUT
  syscall
  ret
  

; ejercicio 01 
; longitud de la cadena a la que apunta rdi
str_length:
  xor rax, rax ; i = 0
  .loop:
    cmp byte [rdi + rax], 0 ;  *(rdi + rbx) == 0
    je .end
    inc rax ; i++
    jmp .loop
  .end:
  ret

; esta funcion no la escribi yo
; es como referencia para ver como usar funciones
; mas avanzadas de cadena
str_fast:
  ; Input: rdi = puntero al string
  ; Output: rcx = longitud
  mov rax, -1               ; contador máximo
  xor al, al                ; buscar byte 0
  cld                       ; dirección forward
  repne scasb               ; busca AL en [RDI], decrementa RCX
  not rax                   ; invierte para obtener longitud
  dec rax
  ret  

; ejercicio 02
; Comparar strings - Función que compare dos strings byte a byte, retorna 0 si iguales, -1 si str1 < str2, 1 si str1 > str2
str_equal:
  ; Input rdi = puntero a cadena 1
  ; Input rsi = puntero a cadena 2
  ; Output rax
  push rbx ; guardamos rbx
  push rcx ; guardamos rcx
  xor rax, rax ; result = o
  xor rbx, rbx ; i = 0
  .loop:
    mov cl, byte [rdi + rbx] ;almacenamos el *char actual de rdi en cl (rcx)
    cmp cl, byte [rsi + rbx] ; *(rsi + rbx) == *(rdi + rbx)
    jl .menor
    jg .mayor
    ; si no es mayor ni menor, entonces checamos si es 0
    cmp cl, 0
    je .end ;si es \0 nos salimos de la funcion
    inc rbx ;i++
    jmp .loop

  .menor: ; cuando es menor regresamos -1
    mov rax, -1
    jmp .end
  .mayor: ; cuando es mayor regresmos 
    mov rax, 1
  .end:
  pop rcx
  pop rbx ;restauramos rbx
  ret
  
  

; ejercicio 03
; Copiar string - Copia string de RSI a RDI hasta encontrar null terminator
str_copy:
  ; Input rdi = puntero a cadena origen
  ; Input rsi = puntero a cadena destino
  ; Output rax = ;longitud de lo copiado
  ;int3
  push rcx ;buffer donde almacenamos el char
  xor rax, rax ; i = 0
  xor rcx, rcx
  .loop:
    mov cl, byte [rdi + rax] ; (*byte)(rdi + rbx)
    mov [rsi + rax], cl ; *(rsi + rbx) = *cl;
    cmp cl, 0
    je .end
    inc rax
    jmp .loop
  .end:
  pop rcx
  ret

; ejercicio 03
; Invertir string - Invierte un string in-place ("hola" → "aloh")
str_reverse:
  ; Input rdi = puntero a cadena reversar
  ; Input rsi = puntero a cadena reversa
  ; Output rax = longitud de la cadena
  ;int3
  push rcx ; almacenamos rcx
  push r8 ; variable temporal para el incremento
  call str_length
  xor rcx, rcx ; limpiamo el registro
  ; en este punto rdi ya tiene la cadena
  ; y al salir str_length ya tiene la longitud

  ; 
  ; si str_length es 0, entonces nos salimos
  cmp rax, 0
  jz .end


  .loop:
    mov cl, byte [rdi + rax - 1] ; sacamos el char length - i - 1
    mov [rsi + r8], cl ; cadena2[i] = cadena1[length - i - 1]
    dec rax ; length - i
    inc r8 ;  i++
    cmp rax, 0 ; if (length - i == 0)
    jne .loop
  .end:
  pop r8
  pop rcx
  ret 



; ejercicio 04
; Buscar carácter - Encuentra primera ocurrencia de un carácter en string, retorna posición o -1
str_indexof_char:
  ; Input rdi = puntero a cadena donde se busca
  ; Input rsi = char el que se esta buscando
  ; Input rdx = posicion inicial de busqueda
  mov rax, rdx ; i = 0
  .loop:
    cmp byte [rdi + rax], 0 ;  *(rdi + rax) == 0
    je .noencontrado

    cmp byte [rdi + rax], sil ; (byte*)(rdi + rax) == (byte*)rsi
    je .end
    
    inc rax ; i++
    jmp .loop

  .noencontrado:
  mov rax, -1
  .end:
  ret  




; ejercicio 05
; Contar palabra - Cuenta cuántas veces aparece una palabra en un texto

; vamos a separarlo en partes

; compara dos cadenas pasando la longitud para comparar
; regresa 1 si son iguales, regresa 0 si no lo son
str_equal_length:
  ; Input rdi = puntero a cadena donde buscar
  ; Input rsi = puntero a cadena a buscar
  ; Input rdx = longitud de la cadena a buscar
  ; Output rax
  ; str_equal_length("texto de ejemplo", "de", 2)
  push rbx ; guardamos rbx
  push rcx ; guardamos rcx
  xor rax, rax ; result = o
  xor rbx, rbx ; i = 0
  .loop:
    mov cl, byte [rdi + rbx] ;character actual de la cadena a buscar
    cmp byte [rsi + rbx], cl ; lo comparamos con el char actual de busqueda
    jne .end ; si no son iguales nos salimos

    ;si cualquiera de los dos es nulo nos salimos
    cmp cl, 0
    jz .end
    cmp byte [rsi + rax], 0
    jz .end

    inc rbx ; i ++
    cmp rbx, rdx ; if (i == longitud)
    je .iguales ; break
    jmp .loop
  .iguales:
  mov rax, 1
  .end:
  pop rcx
  pop rbx
  ret

; con esta funcion arriba podemos iterar con la cadena a buscar
; solo sacamos la longitud, hacemos un bucle en la cadena donde buscamos
; y buscamos la cadena a buscar. no es eficiente pero funciona
str_find_times:
  ; Input rdi = puntero a cadena donde buscar
  ; Input rsi = puntero a cadena a buscar
  ; Output rax numero de veces que se encontro la cadena a buscar
  ; str_find_times("test es les des", "es") -> 4

  ; primero sacamos la longitud de la cadena a buscar
  push r10 ;almacenamos el valor final
  push rbx ;guardamos rbx
  push rcx ;rcx para almacena el char actual
  push rdi ;ahora rdi es [rsp+8]
  push rsi ;ahora rsi es [rsp]
  mov rdi, rsi
  call str_length
  mov rdx, rax ;almacenamos el valor la longitud en r10
  xor rbx, rbx ; i = 0
  xor r10, r10 ; times = 0
  .loop:
    
    mov rdi, [rsp+8] ;apuntamos al siguiente caracter para hacer la busqueda
    add rdi, rbx
    mov rsi, [rsp]
    ; rdx ya contiene la longitud
    call str_equal_length
    add r10, rax ; result += str_equal_length(...)
    
    inc rbx ; i ++

    ;iteramos hasta que el char actual de la cadena donde buscar sea nulo
    mov r8, [rsp+8] 
    mov cl, byte [r8+rbx]
    cmp cl, 0
    je .end
    jmp .loop

  .end:
  pop rsi
  pop rdi
  pop rcx
  pop rbx
  mov rax, r10 ; regresamos el numero de veces encontrado
  pop r10
  ret


; ejercicio 06
; Convertir mayúsculas - Convierte string a mayúsculas ('a'-'z' → 'A'-'Z')
str_toupper:
  push r8
  ;int3
  xor rax, rax ; i = 0
  .loop:
    cmp byte [rdi + rax], 0 ;  *(rdi + rax) == 0
    je .end

    ;primero checamos si esta en el rango correcto para convertir
    
    mov r8b, byte [rdi + rax] ; copiamos el byte actual a r8
    cmp r8b, byte 'a'
    jb .continue
    cmp r8b, byte 'z'
    jg .continue
    ; si r8b esta en el rango entre 'a' y 'z'
    sub r8b, 32 ; le restamos 32 para convertir el char actual en minuscula
    mov byte [rdi + rax], r8b ; copiamos el byte de vuelta
    .continue:
    inc rax ; i++
    jmp .loop
  .end:
  pop r8
  ret



; ejercicio 07
; Concatenar - Une dos strings en un buffer destino
str_concat:
  ; Input rdi = puntero a cadena final
  ; Input rsi = puntero a cadena1
  ; Input rdx = puntero a cadena2
  ; str_copy(&destino, "hola ", "mundo")
;  int3
  ; r8, r9 = temporales, r12 = contador
  xor r12, r12 ; i = 0 posicion de la a copiar actual
  xor r8, r8 ; ci = posicion de la cadena donde se copia
  ; copiamos la primera cadena
  .loop1:
    mov r9b, byte [rsi + r12]
    cmp r9b, 0 ; se acabo la primera cadena
    je .next ; copiamos la segunda

    mov byte [rdi + r8], r9b

    inc r8 ; ci++
    inc r12 ; i++
    jmp .loop1

  ; copiamos la segunda caena
  .next:
  xor r12, r12 ; i = 0
  .loop2:
    mov r9b, byte [rdx + r12]
    cmp r9b, 0 ; se acabo la segunda cadena
    je .end ; copiamos la segunda

    mov byte [rdi + r8], r9b

    inc r8 ; ci++
    inc r12 ; i++
    jmp .loop2
    
  .end:
  mov byte [rdi + r8], 0  ; null terminator  
  ret


; imprimir salto de linea
print_newline:
  PRINT msg_newline, 1
  ret ;regresamos a la instruccion que nos llamo




; imprimir char
print_char:
  mov  [char_buffer], dil
  PRINT char_buffer, 1
  ret

; imprimir numero sencillo
print_number:
  push rax
  mov al, dil ;vamos a convertir 'al' a char
  add al, '0' ;le sumamos el char '0' (48) a i
  xor rdi, rdi ; limpiamos rdi
  mov dil, al ; copiamos el char a rdi
  call print_char
  pop rax
  ret


segment readable writeable
msg_newline db 0ah
char_buffer db 0
cadena db "hola", 0
cadena1 db "prueba", 0
cadena2 db "prueba2", 0
cadena_origen db "copiar", 0
cadena_destino db "      ", 0
cadena_lowercase db "Cadena Con Mayusculas", 0
haystack db "test es les des", 0
needle db "es", 0
copiar1 db "Hola ", 0
copiar2 db "Mundo", 0
destino db "                ", 0

