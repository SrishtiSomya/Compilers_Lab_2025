%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include "ctype.h"

int n_ST = 0;

typedef struct {
    int type;
    int scope; // tells the scope of variable declared
} att;


// externs implemented in main.cpp
extern int yylex();
extern void yyerror(const char *s);
extern FILE *yyin;
 
extern void insertST(const char *name, int type, int nT);
extern int addPointerType(int base_idx);
extern int addArrayType(int base_idx, int len);
extern int addStructType(int n_ST, const char * id);
extern int findStruct( const char * id);
extern void setStructWidth(int n_ST, const char* id);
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
%token <str>  STR

/* Non-terminals */
%type <num> PROG DECLIST DECL VARLIST VAR
%type <info> BASIC DIM M1 M2 /* M1-M2 added to skip shift-reduce conflict.*/
%type <info> N1 N2 N3 N4 N5 N6 N7 N8 N9 N10 N11 

/*
N1 – Starts the program by setting up the global scope before any declarations.

N2 – Simply carries information from one declaration list entry to the next.

N3 – Takes the base type (like int, float) and sets its scope for the variables that follow.

N4 – When a struct starts, it opens a new scope for its fields and registers the struct name.

N5 – Closes the struct definition and updates its total width (size).

N6 – Handles struct name used as a type by finding that struct in the symbol table.

N7 – When variables are separated by commas, it just passes the base type to the next one.

N8 – Handles pointers by creating a pointer type from the current base type.

N9 – Passes the base type to check if the variable has array dimensions.

N10 – Used inside arrays to keep track when there are multiple [] dimensions.

N11 – After finishing a struct { ... }, it passes the resulting struct type to the next variable list.

*/

%start PROG

%%

PROG
    : N1 DECLIST { }
    ;

N1 
    :   { $$.scope = 0;}
    ;

DECLIST
    : DECLIST N2 DECL { }
    | DECL         { }
    ;


N2 
    :   { $$ = $<info>-1;}
    ;

DECL
    : BASIC N3 VARLIST ';' { $$ = $3; }
    | STR ID '{' N4 DECLIST N5 '}' M1 {}
    | STR ID '{' N4 DECLIST N5 '}' M2 {}
    | STR ID N6 VARLIST ';' {}
    ;

M1 
    : ';' {}
    ;

M2 
    :  N11 VARLIST ';'  {}
    ;   
    
N11 
    :   {$$ = $<info>-7; $$.type = findStruct($<str>-5);}

N3 
    :   { $$ = $<info>0; $$.scope = $<info>-1.scope; }
    ;


N4 
    :   { $$ = $<info>-3; $$.scope = ++n_ST; addStructType( $$.scope , $<str>-1); }
    ;


N5 
    :   { setStructWidth($<info>-1.scope, $<str>-3); }
    ;


N6 
    :   { $$ = $<info>-2; $$.scope = $<info>-2.scope; $$.type = findStruct($<str>0);}
    ;
 
BASIC
    : VOID  { $$.type = _VOID;  }
    | CHR   { $$.type = _CHR;   }
    | UCHR  { $$.type = _UCHR;  }
    | SRT   { $$.type = _SRT;   }
    | USRT  { $$.type = _USRT;  }
    | INT   { $$.type = _INT;   }
    | UINT  { $$.type = _UINT;  }
    | LNG   { $$.type = _LNG;   }
    | ULNG  { $$.type = _ULNG;  }
    | FLT   { $$.type = _FLT;   }
    | DBL   { $$.type = _DBL;   }
    ;

VARLIST
    : VARLIST ',' N7 VAR  { }
    | VAR { }
    ;

N7 
    : {$$ = $<info>-2; }
    ;

VAR
    : '*' N8 VAR  { }
    | ID  N9 DIM  {insertST($1, ($3).type, ($3).scope); }
    ;

N8 
    : {$$.type = addPointerType(($<info>-1).type); $$.scope = $<info>-1.scope; }
    ;

N9 
    : {$$ = $<info>-1; }
    ;

DIM
    : '[' NUM ']' N10 DIM { $$ = $5; $$.type = addArrayType($5.type, $2); }
    |  {$$ = $<info>0; }
    ;

N10  
    : {$$ = $<info>-3;}
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}
