%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string.h>
#include "basiccodegen.h"
 
int n_ST = 0;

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

extern int getSTNo(int type);
extern int getOffset(char* id, int nST); //offset is found from Symbol Table 
extern int getWidth(int type);  //width is found from Type Table
extern int getType(char *id, int nST);  //type is found from Symbol Table
extern int getReference(int type);
extern int getDimension(int type);
extern int newtemp();
extern att2 eval(att2 A, att2 B, char op); 
extern int promote(int type1, int type2);
extern char* gettype(int type);
extern char* print(att2 addr);
extern void TT_ST();

%}
%debug

%union {
    long num; 
    double fnum;
    char *str;
    att1 info;
    att2 addr;
    int inL;
}

/* Terminals */
%token <num> NUM
%token <info> LNG 
%token <info> INT 
%token <info> FLT 
%token <info> DBL 
%token <str>  ID
%token <str>  STR
%token <fnum> FLTCONST

/* Non-terminals */
%type <num> PROG DECLIST DECL VARLIST VAR N25 
%type <info> BASIC DIM M1 M2 /* M1-M2 added to skip shift-reduce conflict.*/
%type <info> N1 N2 N3 N4 N5 N6 N7 N9 N10 N11 
%type <addr> EXPR TERM FACTOR ITEM SMPLITEM AREF 
%type <inL>  N12 N13 N14 N15 N17 N18 N19 N21 N22 N23 N24

%start PROG

%%

PROG
    : N1 DECLIST N8 STMTLIST{ }
    ;

N8
    : { TT_ST(); }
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
    : INT   { $$.type = _INT;   }
    | LNG   { $$.type = _LNG;   }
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
    : ID  N9 DIM  {insertST($1, ($3).type, ($3).scope); }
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

STMTLIST 
    : STMTLIST STMT  {}
    |  {}
    ;

STMT 
    : ASSGN {}
    ;

ASSGN 
    : N12 ITEM '=' N13 EXPR ';' {   
        if($2.category == 0 || $2.category == 1) {
            printf("Error: Invalide L-Value!! \n");
            YYERROR;
        }
        if($2.type > 3 || $5.type > 3){
            printf("Error: Invalide L/R value!!");
            YYERROR;
        }
        if($5.category == 3 || $5.category == 4){
            int t = newtemp();
            printf("[%s] t%d = %s\n", gettype($5.type), t, print($5));
            $5.category = 2;
            $5.val.ival = t;
        }
        
        if($2.type != $5.type){
             int t = newtemp();
             printf("[%s] t%d = (%s2%s)%s\n", gettype($2.type), t, gettype($5.type), gettype($2.type), print($5));
             printf("[%s] %s = t%d\n", gettype($2.type), print($2), t);
        }
        else{
            printf("[%s] %s = %s\n", gettype($2.type), print($2), print($5));
        }
        printf("\n");
    }
    ;

N12 
   : {$$ = 1;}
   ;

N13 
   : {$$ = 0;}
   ;

EXPR
    : EXPR '+' N14 TERM {
         $$ = eval($1, $4, '+');
    }
    | EXPR '-' N15 TERM {
         $$ = eval($1, $4, '-');
    }
    |  TERM { $$ = $1;  }
    ;

N14 
    :  {$$ = $<inL>-2;}
    ;

N15 
    :  {$$ = $<inL>-2;}
    ;
 
TERM 
    : TERM '*' N17 FACTOR {
       $$ = eval($1, $4, '*'); 
    }
    | TERM '/' N18 FACTOR {
        $$ = eval($1, $4, '/');
    }
    | TERM '%' N19 FACTOR {
        $$ = eval($1, $4, '%');
    }
    | FACTOR {
        $$ = $1;
    }
    ;

N17 
    :  {$$ = $<inL>-2;}
    ;

N18
    :  {$$ = $<inL>-2;}
    ;

N19 
    :  {$$ = $<inL>-2;}
    ;

FACTOR 
    : NUM { $$.category = 0; $$.dtype = _INT; $$.val.ival = $1; $$.type = _INT; $$.offset = -1; }
    | FLTCONST {  $$.category = 1; $$.dtype = _DBL; $$.val.fval = $1; $$.type = _DBL; $$.offset = -1; }
    | ITEM { $$ = $1; }
    | '(' N21 EXPR ')' { $$ = $3;}
    ; 

N21 
    :  {$$ = $<inL>-1;}
    ;

ITEM 
    : SMPLITEM { 
        $$ = $1;
        // if ($1.category == 3 && $<inL>0 == 0){
        //     $$ = $1;
        //     $$.category = 2; $$.dtype = 3; 
        //     int t = newtemp();
        //     $$.val.ival = t;
        //     printf("[%s] t%d = %s\n", gettype($$.type), t, print($1));
        // }
    }
    | ITEM '.' N22 N25 SMPLITEM {
        int t = newtemp(); 
        $$.category = 4; $$.dtype = _INT; $$.val.ival = t; $$.type = $5.type; 
        $$.offset = $1.offset + $5.offset;
        int a = $1.category; int b = $5.category;
        if( a == 3 && $5.category == b){
            printf("[%s] t%d = t%d + %d\n", gettype($$.dtype), t, $5.val.ival, $1.offset); 
        }
        else if(a == 4 && b == 4){
            printf("[%s] t%d = t%d + t%d\n", gettype($$.dtype), t, $1.val.ival, $5.val.ival); 
        }
        else if(a == 4 && b == 3){
            printf("[%s] t%d = t%d + %d\n", gettype($$.dtype), t, $1.val.ival, $5.offset); 
        }
        else {
            printf("[%s] t%d = t%d + %d\n", gettype($$.dtype), t, $1.val.ival, $5.offset); 
        }
     }
    ;

N22 
    :  { $$ = $<inL>-2; }
    ;

N25  
    :  { $$ = -getSTNo($<addr>-2.type);}
    ;
 
SMPLITEM 
    :  ID {    
         $$.category = 3; $$.dtype = _INT; $$.type = getType($1, ($<num>0 < 0) ? -($<num>0) : 0 ); $$.offset = getOffset($1,  ($<num>0 < 0) ? -($<num>0) : 0) ; 
    }

    | AREF {$$ = $1;}
    ;

 

   
AREF 
    : AREF '[' N23 EXPR ']' {
        att2 a2;
        a2 = $4; 
        if($4.type > 3){
            printf("Error: Invalid Reference Type!\n");
            YYERROR;
        }

        if($4.type != _INT){
           a2.category = 2;
           int t = newtemp();
           a2.val.ival = t;
           printf("[%s] t%d = (%s2%s)%s\n", gettype(_INT), t, gettype($4.type), gettype(_INT), print($4));

        }
        if(a2.category == 3 || a2.category == 4){
           a2.category = 2;
           int t = newtemp();
           a2.val.ival = t;
           printf("[%s] t%d = %s\n", gettype(_INT), t, print(a2));
        }
        $$.category = 4; $$.dtype = _INT; $$.type = getReference($1.type); 
        int t1 = newtemp(); int t2 = newtemp();  
        int size = getWidth($$.type);
        printf("[%s] t%d = %d * %s\n", gettype($$.dtype), t1, size, print(a2));
        printf("[%s] t%d = t%d + t%d\n", gettype($$.dtype), t2, $1.val.ival, t1);
        $$.offset = $1.offset + size * $4.val.ival;
        $$.val.ival = t2;
    }
    | ID '[' N24 EXPR']' {
        att2 a1, a2;
        a2 = $4; 
        if($4.type > 3){
            printf("Error: Invalid Reference Type!\n");
            YYERROR;
        }

        if($4.type != _INT){
           a2.category = 2;
           int t = newtemp();
           a2.val.ival = t;
           printf("[%s] t%d = (%s2%s)%s\n", gettype(_INT), t, gettype($4.type), gettype(_INT), print($4));
        }
        if(a2.category == 3 || a2.category == 4){
           a2.category = 2;
           int t = newtemp();
           a2.val.ival = t;
           printf("[%s] t%d = %s\n", gettype(_INT), t, print(a2));
        }
        a1.category = 3; $$.dtype = _INT; a1.type = getType($1, ($<num>0 < 0) ? - ($<num>0) : 0); a1.offset =  getOffset($1,  ($<num>0 < 0) ? -($<num>0) : 0); 
        $$.category = 4; $$.dtype = _INT; $$.type = getReference(a1.type); $$.offset  = a1.offset + getDimension($$.type)*getWidth($$.type)*$4.val.ival;
        int t1 = newtemp(); int t2 = newtemp();
        $$.val.ival = t2;int size = getWidth($$.type);
        printf("[%s] t%d = %d * %s\n", gettype($$.dtype), t1, size, print(a2));
        printf("[%s] t%d = %d + t%d\n", gettype($$.dtype), t2, a1.offset, t1);
        $$.offset = a1.offset + size * $4.val.ival;
        $$.val.ival = t2;
    }
    ; 

N23
   :  { $$ = $<inL>-2;}
   ;

N24
   :  { $$ = $<inL>-2;}
   ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}
