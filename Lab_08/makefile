build:
	clear
	# Компиляция объектных файлов для 64-битной архитектуры macOS
	nasm -f macho64 -o main.o main.asm
	nasm -f macho64 -o calc.o calc.asm

	# Линкуем с флагом -arch arm64 для правильной архитектуры
	gcc -arch arm64 `pkg-config --cflags gtk+-3.0` main.o calc.o -o main -lc `pkg-config --libs gtk+-3.0`
	
run: build
	./main

clean:
	rm main ./*.o
