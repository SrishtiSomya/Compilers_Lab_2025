all: basiccodegen.y basiccodegen.l basiccodegen.cpp 
	yacc -d basiccodegen.y
	lex basiccodegen.l
	g++ basiccodegen.cpp -o a.out

run: all
	./a.out input.txt

clean:
	-rm -f a.out lex.yy.c y.tab.c y.tab.h
