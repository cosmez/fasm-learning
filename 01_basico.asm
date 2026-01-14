; la cabecera format especifica el tipo de ejecutable que vamos a crear
; en este caso vamos a crear un ejecutable ELF de 64 bits para linux.
; en caso de windows sera PE.
; el numero despues de exutable representa la version del formato ELF a usarse 
format ELF64 executable 3

; esto nos indica que lo siguiente despues de aqui es codigo ejecutable
segment readable executable

; entry apunta a nuestro label de entrada
entry _start

_start:
    ; 01 - IMPRIMIR HELLO WORLD
    ; write(1, message, msg_len)
    mov rax, 1          ; syscall para write (1)
    mov rdi, 1          ; file descriptor al que escribimos: stdout
    mov rsi, message    ; puntero a mensaje
    mov rdx, message_len    ; longitud del mensaje
    syscall ; finalmente lo llamamos

    ; 02 - LOOP BASICO
    ; ejemplo basico de iteracion + print
    ; for (int i = 0; i < 9; i++)
    mov rbx, 0 ;int i = 0
    .loop:
     ;al es la parte de 8 bits de rax
      mov al, bl ;vamos a convertir 'i' a char
      add al, '0' ;le sumamos el char '0' (48) a i
      mov [i_msg], al

      mov rax, 1 ;syscall write
      mov rdi, 1 ;stdout
      mov rsi, i_msg ;numero a imprimir
      mov rdx, 2 ;longitud 1 (0-9)
      syscall

      ; i++
      inc rbx
      cmp rbx, 10 ; i == 10
      jl .loop
      

    ; observacion importante:
    ; al parecer imprimir un numero un poco mas grande tiene mas complejidad
    ; ya que tenemos que de alguna manera convertir el numero a su represetacion en ascii
    ; completamente, osea tenemos que convertir digito a digito a una cadena que contenga
    ; todos los valores. tambien tenemos que saber la longitud final de la cadena
    ; para poder pasarla a syscall write


    ; 03 imprime si un numero es par o impar
    mov rbx, 13 ;12 es el numero a comparar aqui
    test rbx, 1; hacemos un and con 1, primer bit
    jnz .impar
    ;numero es par
    mov rax, 1 ;syscall write
    mov rdi, 1 ;stdout
    mov rsi, msg_par 
    mov rdx, msg_par_len 
    syscall
    jmp .end

    .impar:
    mov rax, 1 ;syscall write
    mov rdi, 1 ;stdout
    mov rsi, msg_impar 
    mov rdx, msg_impar_len 
    syscall
        
    .end:


    ; exit(0)
    mov rax, 60         ; syscall para exit (60)
    mov rdi, 0          ; salimos con exit code 0
    syscall
    
    

; esto define un segmento de datos el que se puede escribir
segment readable writeable

; esto define una serie de bytes bajo un label al que podemos hacer referencia
; 
message db 'Hello, World!', 0ah    ; message contiene la cadena mas salto de linea (0ah)
message_len = $ - message              ; calcula la longitud de la variable anterior restandole a la posicion actual con la posicion inicial de "message"
i_msg db 0, 0ah
msg_par db 'es numero par', 0ah
msg_par_len = $ - msg_par
msg_impar db 'es numero impar', 0ah
msg_impar_len = $ - msg_impar
