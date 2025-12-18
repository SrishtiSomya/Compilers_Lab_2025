all: tokens.l SLRparser.cpp
	lex tokens.l
	g++ SLRparser.cpp -o a.out

run: all
	./a.out input.txt

clean:
	-rm -f a.out lex.yy.c y.tab.c y.tab.h