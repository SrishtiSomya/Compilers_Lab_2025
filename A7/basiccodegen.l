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
op      [\[\],;\*\{\}\(\)\.=+\-/%]

%%

{str}     { yylval.str = strdup(yytext); return STR; }
{lng}     { yylval.str = strdup(yytext); return LNG; }
{intkw}   { yylval.str = strdup(yytext); return INT; }
{fltkw}   { yylval.str = strdup(yytext); return FLT; }
{dbl}     { yylval.str = strdup(yytext); return DBL; }

{fnum}    { yylval.fnum = atof(yytext); return FLTCONST; }
{num}     { yylval.num = atoi(yytext); return NUM; }

{op}      { return yytext[0]; }
{id}      { yylval.str = strdup(yytext); return ID; }
{ows}     { }

.         { }

%%

int yywrap(void)
{
   return 1;
}
