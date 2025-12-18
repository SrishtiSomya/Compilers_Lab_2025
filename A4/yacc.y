%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>

// forward declare struct
struct range {
    int from;
    int to;
    int type; /* 0 = exact range, 1 = prefix < num, 2 = suffix > num */
};

// externs implemented in main.cpp
extern int yylex();
extern void yyerror(const char *s);
extern FILE *yyin;

extern void set_symbol(const char *name, const char *value);
extern char *str_concat(char *s1, char *s2);
extern char *str_subtract(char *s1, char *s2);
extern char *str_range(char *s, struct range *r);
extern char *str_power(char *s, int n);
extern char *str_id_ref(char *id);
extern char *str_str(char *s);
%}

%debug

%union {
    int num;
    char *str;
    struct range *range;
}

/* Terminals */
%token <num> NUM
%token <str> STR
%token <str> VAL
%token <str> SRF

/* Non-terminals */
%type <str> PROG LINE EXPR TERM BASE
%type <range> RANGE
%type <num> XPNT

%start PROG

%%

PROG
    : LINE '\n'
    | PROG LINE '\n'
    ;

LINE
    : VAL '=' EXPR   { set_symbol($1, $3); printf("Stored %s = %s\n", $1, $3); free($1); free($3); }
    ;

EXPR
    : EXPR '+' TERM   { $$ = str_concat($1, $3); free($1); free($3); }
    | EXPR '-' TERM   { $$ = str_subtract($1, $3); free($1); free($3); }
    | TERM            { $$ = $1; }
    ;

TERM
    : TERM '[' RANGE ']' { $$ = str_range($1, $3); free($1); free($3); }
    | TERM '^' XPNT      { $$ = str_power($1, $3); free($1); }
    | BASE               { $$ = $1; }
    ;

BASE
    : STR          { $$ = str_str($1); free($1); }
    | SRF          { $$ = str_id_ref($1); free($1); }
    | '(' EXPR ')' { $$ = $2; }
    ;

RANGE
    : NUM          { $$ = (struct range*)malloc(sizeof(struct range)); $$->from = $1; $$->to = $1; $$->type = 0; }
    | NUM ',' NUM  { $$ = (struct range*)malloc(sizeof(struct range)); $$->from = $1; $$->to = $3; $$->type = 0; }
    | '<' NUM      { $$ = (struct range*)malloc(sizeof(struct range)); $$->from = 0; $$->to = $2; $$->type = 1; }
    | '>' NUM      { $$ = (struct range*)malloc(sizeof(struct range)); $$->from = $2; $$->to = -1; $$->type = 2; }
    ;

XPNT
    : NUM { $$ = $1; }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}
