all: yacc.y lex.l cfile.cpp
	yacc -d yacc.y
	lex lex.l
	g++ cfile.cpp

run: all
	./a.exe input.txt

clean:
	-rm -f a.exe lex.yy.c y.tab.c y.tab.h
