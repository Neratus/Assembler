hello:
	rm -f *.o *.exe
	as -arch arm64 -o main.o main.s
	clang -o app.exe main.o `pkg-config --cflags --libs gtk+-3.0 gobject-2.0`

	./app.exe