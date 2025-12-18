%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string.h>
#include "advcodegen.h"
 
int n_ST = 0;

%}
%debug

%union {
    int num; 
    double fnum;
    char *str;
    att1 info;
    att2 addr;
    int inL;
    att3 next;
    att4 lists;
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
%token <str> EQ 
%token <str> LEQ
%token <str> GEQ
%token <str> NEQ
%token <str> L
%token <str> G
%token <str> AND
%token <str> OR
%token IF 
%token WHILE  
%token ELSE

/* Non-terminals */
%type <num> PROG DECLIST DECL VARLIST VAR N25 M 
%type <info> BASIC DIM M1 M2 /* M1-M2 added to skip shift-reduce conflict.*/
%type <info> N1 N2 N3 N4 N5 N6 N7 N9 N10 N11 
%type <addr> EXPR TERM FACTOR ITEM SMPLITEM AREF 
%type <inL>  N12 N13 N14 N15 N17 N18 N19 N21 N22 N23 N24
%type <next>  STMT STMTLIST N
%type <lists> BOOL
%type <str>   RELOP


%left OR
%left AND
%right '!'
%left EQ NEQ L G LEQ GEQ
%left '+' '-'
%left '*' '/' '%'
%right UMINUS   // Add this for unary minus

%start PROG

%%

PROG
    : N1 DECLIST N8 STMTLIST{ backpatch($4.nextlist, inst_no); }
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
    ;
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
    : STMTLIST M STMT  
    {
        backpatch($1.nextlist, $2);
        $$.nextlist = $3.nextlist;
    }
    | 
    {
        $$.nextlist = makelist();
    }
    ;

STMT 
    : ASSGN { $$.nextlist = makelist(); }
    | IF '(' BOOL ')' '{' M STMTLIST '}'{
        backpatch($3.truelist, $6);
        $$.nextlist = merge($3.falselist, $7.nextlist);
    }
    | IF '(' BOOL ')' '{' M STMTLIST '}' N ELSE '{' M STMTLIST '}' {
        backpatch($3.truelist, $6);
        backpatch($3.falselist, $12);
        //backpatch($9.nextlist, inst_no);
        $$.nextlist = merge(merge($7.nextlist, $9.nextlist), $13.nextlist);
    }
    | WHILE '(' M BOOL ')' '{' M STMTLIST '}'{
        backpatch($8.nextlist, $3);
        backpatch($4.truelist, $7);
        $$.nextlist = $4.falselist;
        sprintf(ins[inst_no++], "      goto  %d", $3);
        leader[$3] = 1;
    }
    ;

ASSGN 
    : N12 ITEM '=' N13 EXPR ';' {   
        if($2.category == 0 || $2.category == 1) {
            sprintf(ins[inst_no++], "Error: Invalide L-Value!!");
            YYERROR;
        }
        if($2.type > 3 || $5.type > 3){
            sprintf(ins[inst_no++], "Error: Invalide L/R value!!");
            YYERROR;
        }
        if($5.category == 3 || $5.category == 4){
            int t = newtemp();
            sprintf(ins[inst_no++], "[%s] t%d = %s", gettype($5.type), t, print($5));
            $5.category = 2;
            $5.val.ival = t;
        }
        
        if($2.type != $5.type){
             int t = newtemp();
             sprintf(ins[inst_no++], "[%s] t%d = (%s2%s)%s", gettype($2.type), t, gettype($5.type), gettype($2.type), print($5));
             sprintf(ins[inst_no++], "[%s] %s = t%d", gettype($2.type), print($2), t);
        }
        else{
            sprintf(ins[inst_no++], "[%s] %s = %s", gettype($2.type), print($2), print($5));
        }
        //printf("\n");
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
    | '-' FACTOR %prec UMINUS {   
        if ($2.category == 0) {
            $$ = $2;
            $$.val.ival = -$2.val.ival;
        } else if ($2.category == 1) {
            $$ = $2;
            $$.val.fval = -$2.val.fval;
        } else {
            $$ = $2;
            int t = newtemp();
            sprintf(ins[inst_no++], "[%s] t%d = -%s", gettype($2.type), t, print($2));
            $$.category = 2;
            $$.val.ival = t;
        }
    }
    | '+' FACTOR %prec UMINUS { $$ = $2; }   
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

    if(a == 3 && b == 4){  // M.A[i][j] where M is simple, A[i][j] is computed
        sprintf(ins[inst_no++], "[%s] t%d = %d + t%d", gettype($$.dtype), t, $1.offset, $5.val.ival); 
    }
    else if(a == 3 && b == 3){  // M.row where both are simple
        sprintf(ins[inst_no++], "[%s] t%d = %d + %d", gettype($$.dtype), t, $1.offset, $5.offset); 
    }
    else if(a == 4 && b == 4){  // Both are computed addresses
        sprintf(ins[inst_no++], "[%s] t%d = t%d + t%d", gettype($$.dtype), t, $1.val.ival, $5.val.ival); 
    }
    else if(a == 4 && b == 3){  // ITEM is computed, SMPLITEM is simple
        sprintf(ins[inst_no++], "[%s] t%d = t%d + %d", gettype($$.dtype), t, $1.val.ival, $5.offset); 
    }
    else {
        sprintf(ins[inst_no++], "[%s] t%d = %d + %d", gettype($$.dtype), t, $1.offset, $5.offset); 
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
         int nST = ($<num>0 < 0) ? -($<num>0) : 0;
         $$.category = 3; 
         $$.dtype = _INT; 
         $$.type = getType($1, nST); 
         $$.offset = getOffset($1, nST);
         
         //try global scope
         if($$.type == -1 && nST != 0) {
             $$.type = getType($1, 0);
             $$.offset = getOffset($1, 0);
         }
    }
    | AREF {$$ = $1;}
    ;
  
AREF : 
     AREF '[' N23 EXPR ']' {
    att2 a2;
    a2 = $4; 
    if($4.type > 3){
        sprintf(ins[inst_no++], "Error: Invalid Reference Type!");
        YYERROR;
    }

    if($4.type != _INT){
       int t = newtemp();
       sprintf(ins[inst_no++], "[%s] t%d = (%s2%s)%s", gettype(_INT), t, gettype($4.type), gettype(_INT), print($4));
       a2.category = 2;
       a2.val.ival = t;
    }
    if(a2.category == 3 || a2.category == 4){
       int t = newtemp();
       sprintf(ins[inst_no++], "[%s] t%d = %s", gettype(_INT), t, print(a2));
       a2.category = 2;
       a2.val.ival = t;
    }
    
    $$.category = 4; 
    $$.dtype = _INT; 
    $$.type = getReference($1.type); 
    
    int t1 = newtemp(); 
    int t2 = newtemp();
    int size = getWidth($$.type);
    sprintf(ins[inst_no++], "[%s] t%d = %d * %s", gettype($$.dtype), t1, size, print(a2));
    sprintf(ins[inst_no++], "[%s] t%d = t%d + t%d", gettype($$.dtype), t2, $1.val.ival, t1);
    $$.offset = $1.offset + size * $4.val.ival;
    $$.val.ival = t2;
    }
    | ID '[' N24 EXPR']' {
    att2 a1, a2;
    a2 = $4; 
    if($4.type > 3){
        sprintf(ins[inst_no++], "Error: Invalid Reference Type!");
        YYERROR;
    }

    if($4.type != _INT){
       int t = newtemp();
       sprintf(ins[inst_no++], "[%s] t%d = (%s2%s)%s", gettype(_INT), t, gettype($4.type), gettype(_INT), print($4));
       a2.category = 2;
       a2.val.ival = t;
    }
    if(a2.category == 3 || a2.category == 4){
       int t = newtemp();
       sprintf(ins[inst_no++], "[%s] t%d = %s", gettype(_INT), t, print(a2));
       a2.category = 2;
       a2.val.ival = t;
    }
    
    // Try current context first, fall back to global scope (0) if not found
    int nST = ($<num>0 < 0) ? -($<num>0) : 0;
    a1.category = 3; 
    a1.dtype = _INT; 
    a1.type = getType($1, nST);
    a1.offset = getOffset($1, nST);
    
    // If not found in current context and we're in a struct, try global scope
    if(a1.type == -1 && nST != 0) {
        a1.type = getType($1, 0);
        a1.offset = getOffset($1, 0);
    }
    
    $$.category = 4; 
    $$.dtype = _INT; 
    $$.type = getReference(a1.type); 
    
    int t1 = newtemp(); 
    int t2 = newtemp();
    $$.val.ival = t2;
    int size = getWidth($$.type);
    sprintf(ins[inst_no++], "[%s] t%d = %d * %s", gettype($$.dtype), t1, size, print(a2));
    sprintf(ins[inst_no++], "[%s] t%d = %d + t%d", gettype($$.dtype), t2, a1.offset, t1);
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

BOOL
    : EXPR RELOP EXPR
      {
        char *a1 = print($1);
        char *a2 = print($3);
        att2 A = $1, B = $3;

        if($1.category == 4 || $1.category == 3){
            int t = newtemp();
            sprintf(ins[inst_no++], "[%s] t%d = %s", gettype($1.type), t, a1);
            A.category = 2; A.val.ival = t; A.dtype = _INT;
        }

        if($3.category == 4 || $3.category == 3){
            int t = newtemp();
            sprintf(ins[inst_no++], "[%s] t%d = %s", gettype($3.type), t, a2);
            B.category = 2; B.val.ival = t; B.dtype = _INT;
        }

        if((A.type == 1 && B.type == 2) || (A.type == 2 && B.type == 1)){
            att2 C = A;
            int t = newtemp();
            sprintf(ins[inst_no++],
                    "[%s] t%d = (%s2%s)%s",
                    gettype(3), t, gettype(C.type), gettype(3), print(A));
            C.type = 3; C.category = 2; C.val.ival = t;
            A = C;

            C = B;
            t = newtemp();
            sprintf(ins[inst_no++],
                    "[%s] t%d = (%s2%s)%s",
                    gettype(3), t, gettype(C.type), gettype(3), print(B));
            C.type = 3; C.category = 2; C.val.ival = t;
            B = C;
        }

        if(A.type > B.type){
            att2 C = B;
            int t = newtemp();
            sprintf(ins[inst_no++],
                    "[%s] t%d = (%s2%s)%s",
                    gettype(A.type), t, gettype(C.type), gettype(A.type), print(B));
            C.type = A.type; C.category = 2; C.val.ival = t;
            B = C;
        }
        else if(A.type < B.type){
            att2 C = A;
            int t = newtemp();
            sprintf(ins[inst_no++],
                    "[%s] t%d = (%s2%s)%s",
                    gettype(B.type), t, gettype(C.type), gettype(B.type), print(A));
            C.type = B.type; C.category = 2; C.val.ival = t;
            A = C;
        }
          $$.truelist = makelist(inst_no);  
          $$.falselist = makelist(inst_no + 1); 
          sprintf(ins[inst_no++], "      if %s %s %s goto ", print(A), $2, print(B));
          leader[inst_no] = 1;
          sprintf(ins[inst_no++], "      goto ");
      }
    | BOOL OR M BOOL
      {
          backpatch($1.falselist, $3);
          $$.truelist = merge($1.truelist, $4.truelist);
          $$.falselist = $4.falselist;
      }
    | BOOL AND M BOOL
      {
          backpatch($1.truelist, $3);
          $$.truelist = $4.truelist;
          $$.falselist = merge($1.falselist, $4.falselist);
      }
    | '!' BOOL
      {
          $$.truelist = $2.falselist;
          $$.falselist = $2.truelist;
      }
    | '(' BOOL ')'
    { 
          $$.truelist = $2.truelist;
          $$.falselist = $2.falselist;
    }
    ;

RELOP 
    : EQ  {  $$ = $1; }
    | NEQ {  $$ = $1; }
    | LEQ {  $$ = $1; }
    | GEQ {  $$ = $1; }
    | G {  $$ = $1; }
    | L {  $$ = $1; }
    ;        

M
    : { $$ = inst_no; }
    ;

N 
    :  {
        $$.nextlist = makelist(inst_no);
        sprintf(ins[inst_no++], "      goto");
        printf("8\n");
    }
    ;
%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}
