ASM = fasm

# Targets
TARGETS = 01_basico 02_funciones 03_strings

# Archivos de símbolo
SYMBOL_FILES = 02_funciones.fas 03_strings.fas

# Target por defecto
.PHONY: all
all: $(TARGETS)

# Regla para 01_basico (sin archivo de símbolos)
01_basico: 01_basico.asm
	$(ASM) $< $@
	chmod +x $@

# Regla para 02_funciones (con archivo de símbolos)
02_funciones: 02_funciones.asm
	$(ASM) -s 02_funciones.fas $< $@
	chmod +x $@

# Regla para 03_strings (con archivo de símbolos)
03_strings: 03_strings.asm
	$(ASM) -s 03_strings.fas $< $@
	chmod +x $@

# Limpiar archivos generados
.PHONY: clean
clean:
	rm -f $(TARGETS) $(SYMBOL_FILES)

# Targets individuales como phony para forzar recompilación
.PHONY: basico funciones strings
basico: 01_basico
funciones: 02_funciones
strings: 03_strings
