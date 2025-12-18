all: advcodegen.y advcodegen.l advcodegen.cpp 
	yacc -d advcodegen.y
	lex advcodegen.l
	g++ advcodegen.cpp -o a.out

run: all
	./a.out input.txt

clean:
	rm -f a.out lex.yy.c y.tab.c y.tab.h

submit:
	-rm -f a.out lex.yy.c y.tab.c y.tab.h input.txt 
