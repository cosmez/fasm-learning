format ELF64 executable 3

; fasm nos permite declarar constantes
; de esta manera podemos hacer el codigo mas entendible
; usar el nombre del syscall y del puerto por ejemplo
; Syscalls
SYS_READ = 0
SYS_WRITE = 1
SYS_EXIT = 60

; File descriptors
STDIN = 0
STDOUT = 1
STDERR = 2


; fasm tambien nos permite crear macros
; esto lo que hace es repetir las instrucciones donde se llama
; en este ejemplo los parametros son remplazadas por lo que se especifica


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
  PRINTC '@'
  ; pasamos el control
  call print_newline

  ; vamos a ver si 5 es par
  mov rdi, 6
  call is_even
  cmp rax, 1 ;si es par entonces
  jz .par ;brincamos a par
  PRINTC 'I' ; si no imprimimos I
  jmp .endpar 
  .par:
  PRINTC 'P'
  .endpar:
  call print_newline

  mov rdi, 0
  mov rsi, 9
  call print_range
  call print_newline

  ; calculamos factorial aqui
  ; aun no podemos imprimir valores de multiples caracteres. eso es hasta el siguiente ejercicio
  ; lo tenemos que analizar usando gdb
  mov rdi, 6
  call factorial
  
  EXIT 0


; ejemplo de declaracion de funciones
; a lo que tengo entendido para recibir parametros depende de la plataforma
; en el caso especifico de linux se usan los registros
; rdi, rsi, rdx, rcx, r8, r9 (en ese orden)
; y para regresar algo se usa el registro rax
; en este caso no regresamos ni aceptamos nada
print_newline:
  PRINT msg_newline, 1
  ret ;regresamos a la instruccion que nos llamo


;en este caso recibimos el char en rdi ?
;pero char es un byte, y rdi es double word?
print_char:
  mov  [char_buffer], dil
  PRINT char_buffer, 1
  ret

;para imprimir un numero primero necesitamos convertirlo a char
;aqui almacenamos el valor de al y luego lo restauramos
print_number:
  push rax
  mov al, dil ;vamos a convertir 'al' a char
  add al, '0' ;le sumamos el char '0' (48) a i
  xor rdi, rdi ; limpiamos rdi
  mov dil, al ; copiamos el char a rdi
  call print_char
  pop rax
  ret


;Crea is_even que reciba un número en rdi y retorne 1 en rax si es par, 0 si es impar. 
is_even:
  mov rax, rdi
  and rax, 1
  xor rax, 1 ;convierte 1, de lo contrario regresa es impar
  ret


;Crea print_range que reciba inicio en rdi y fin en rsi, e imprima todos los números entre ellos. Ejemplo: print_range(3, 7) imprime 3,4,5,6,7.
print_range:
  ;desde rdi y rsi, o sea dil  y sil
  cmp rdi, rsi ;checamos que rdi no sea mayor a rsi
  jg .end
  .loop:
    ;aqui se modifica rdi, necesitamos guardarlo
    push rdi
    push rsi
    PRINTN rdi ;print rdi
    ;aqui necesitamos restaurarlo
    pop rsi
    pop rdi
    inc rdi;incrementa
    cmp rdi, rsi
    jle .loop ;solo itera si no son iguales
  .end:
    ret
  
      

;Ejercicio 5: Función recursiva (avanzado)
;Crea factorial que calcule el factorial de un número en rdi recursivamente. Retorna resultado en rax.
factorial:
  ;factorial de rdi
  ;resultado se guarda en rax
  push rbx ;guardamos variable temporal
  mov rax, 1 ;retorno result = 1
  mov rbx, 1 ;contador i = 1

  test rbx, 0
  je .out ;el factorial de 0 es 1

  .loop:
    imul rax, rbx ;result = result * i
    inc rbx ;i++
    cmp rbx, rdi ; i == n
    jbe .loop ; while (i < n)

  .out:
  pop rbx ;restauramos variable temporal
  ret
  


segment readable writeable
msg_newline db 0ah
char_buffer db 0
