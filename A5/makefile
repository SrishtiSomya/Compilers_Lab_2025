all: ctype.y ctype.l ctype.cpp 
	yacc -d ctype.y
	lex ctype.l
	g++ ctype.cpp -o a.out

run: all
	./a.out input.txt

clean:
	-rm -f a.out lex.yy.c y.tab.c y.tab.h
