CC = gcc
CFLAGS = -Wall -msse -o0
LDFLAGS = -lm

all : matrix bright reverse

matrix.exe: matrix.c
	$(CC) -std=c99 $(CFLAGS) -o $@ $< $(LDFLAGS)

bright.exe: bright.c
	$(CC) $(CFLAGS) -o $@ $< $(LDFLAGS)

reverse.exe: reverse.c
	$(CC) $(CFLAGS) -o $@ $< $(LDFLAGS)

matrix : matrix.exe
	./$<

bright : bright.exe
	./$<

reverse : reverse.exe
	./$<

clean :
	rm -f *.exe *.o

.PHONY : clean all matrix bright bass
