%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include "ctype.h"

typedef struct {
    int type;
    int size;
} att;

// externs implemented in main.cpp
extern int yylex();
extern void yyerror(const char *s);
extern FILE *yyin;

extern int lookupST(const char *name);
extern void insertST(const char *name, int type);
extern int addPointerType(int base_idx);
extern int addArrayType(int base_idx, int len);

%}

%debug

%union {
    int num;
    char *str;
    att info;
}

/* Terminals */
%token <num> NUM
%token <info> VOID
%token <info> UCHR
%token <info> CHR 
%token <info> SRT 
%token <info> USRT 
%token <info> LNG 
%token <info> ULNG 
%token <info> UINT 
%token <info> INT 
%token <info> FLT 
%token <info> DBL 
%token <str>  ID

/* Non-terminals */
%type <num> PROG DECLIST DECL VARLIST VAR
%type <info> BASIC DIM M1 M2 M3 M4 M5

%start PROG

%%

PROG
    : DECLIST { $$ = $1; }
    ;

DECLIST
    : DECLIST DECL { $$ = $1 + $2; }
    | DECL         { $$ = $1; }
    ;

DECL
    : BASIC M1 VARLIST ';' { $$ = $3;}
    ;

M1  
    : { $$ = $<info>0; }
    ;

BASIC
    : VOID  { $$.type = _VOID; $$.size = 0; }
    | CHR   { $$.type = _CHR; $$.size = 1;}
    | UCHR  { $$.type = _UCHR; $$.size = 1; }
    | SRT   { $$.type = _SRT; $$.size = 2; }
    | USRT  { $$.type = _USRT; $$.size = 2; }
    | INT   { $$.type = _INT; $$.size = 4; }
    | UINT  { $$.type = _UINT; $$.size = 4; }
    | LNG   { $$.type = _LNG; $$.size = 8; }
    | ULNG  { $$.type = _ULNG; $$.size = 8; }
    | FLT   { $$.type = _FLT; $$.size = 4; }
    | DBL   { $$.type = _DBL; $$.size = 8; }
    ;

VARLIST
    : VARLIST ',' M2 VAR  { $$ = $1 + $4;}
    | VAR { $$ = $1; }
    ;

M2 
    : {$$ = $<info>-2;}
    ;

VAR
    : '*' M3 VAR  {$$ = 8;}
    | ID  M4 DIM  {$$ = $2.size; insertST($1, $3.type);}
    ;

M3 
    : {$$.type = addPointerType($<info>-1.type); $$.size = 8;}
    ;

M4 
    : {$$ = $<info>-1;}
    ;

DIM
    : '[' NUM ']' M5 DIM { $$.type = addArrayType($5.type, $2); $$.size = $5.size * $2;}
    |  {$$ = $<info>0;}
    ;

M5  
    : {$$ = $<info>-3;}
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}
