%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "y.tab.h"
%}

ows     [ \t\n\r]+
id      [a-zA-Z_][a-zA-Z0-9_]*
str     struct
lng     long([ ]+int)?
intkw   int
fltkw   float
dbl     double
num     [0-9]+
fnum    [0-9]+\.[0-9]*([eE][+-]?[0-9]+)?
op      [\[\],;\*\{\}\(\)\.=+\-/%!]
l       "<"
g       ">"
eq      "=="
neq     "!="
leq     "<="
geq     ">="
or      "||"
and     "&&"
if      "if"
while   "while"
else    "else"

%%

{if}      {return IF;}
{while}   {return WHILE;}
{else}    {return ELSE;}

{str}     { yylval.str = strdup(yytext); return STR; }
{lng}     { yylval.str = strdup(yytext); return LNG; }
{intkw}   { yylval.str = strdup(yytext); return INT; }
{fltkw}   { yylval.str = strdup(yytext); return FLT; }
{dbl}     { yylval.str = strdup(yytext); return DBL; }

{fnum}    { yylval.fnum = atof(yytext); return FLTCONST; }
{num}     { yylval.num = atoi(yytext); return NUM; }

{id}      { yylval.str = strdup(yytext); return ID; }
{ows}     { }

{l}       {yylval.str = strdup(yytext); return L;}
{g}       {yylval.str = strdup(yytext); return G;}
{eq}      {yylval.str = strdup(yytext); return EQ;}
{neq}     {yylval.str = strdup(yytext); return NEQ;}
{leq}     {yylval.str = strdup(yytext); return LEQ;}
{geq}     {yylval.str = strdup(yytext); return GEQ;}
{or}      {yylval.str = strdup(yytext); return OR;}
{and}     {yylval.str = strdup(yytext); return AND;}
{op}      { return yytext[0]; }


.         {  }

%%

int yywrap(void)
{
   return 1;
}
