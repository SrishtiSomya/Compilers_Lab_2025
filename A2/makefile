all:
	lex tokens.l
	g++ LLparser.cpp -o a.out

run: all
	./a.out input.txt

clean:
	rm -f a.out lex.yy.c
