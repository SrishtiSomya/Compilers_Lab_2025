%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "y.tab.h"
%}

ows     [ \t\b\n]*
id      [a-zA-Z_][a-zA-Z0-9_]*
str     struct
void    void
uchr    unsigned[ ]+char
chr     char
srt     short([ ]+int)?
usrt    unsigned[ ]+short([ ]+int)?
lng     long([ ]+int)?
ulng    unsigned[ ]+long([ ]+int)?
uint    (unsigned|unsigned[ ]+int)
int     int
flt     float
dbl     double
num     [0-9]+
op      [\[\],;\*\{\}]

%%

{str}   {yylval.str = strdup(yytext); return STR;}
{void}  {yylval.str = strdup(yytext); return VOID;}
{uchr}  {yylval.str = strdup(yytext); return UCHR;}
{chr}   {yylval.str = strdup(yytext); return CHR;}
{srt}   {yylval.str = strdup(yytext); return SRT;}
{usrt}  {yylval.str = strdup(yytext); return USRT;}
{lng}   {yylval.str = strdup(yytext); return LNG;}
{ulng}  {yylval.str = strdup(yytext); return ULNG;}
{uint}  {yylval.str = strdup(yytext); return UINT;}
{int}   {yylval.str = strdup(yytext); return INT;}
{flt}   {yylval.str = strdup(yytext); return FLT;}
{dbl}   {yylval.str = strdup(yytext); return DBL;}
{num}	  {yylval.num = atoi(yytext); return NUM;}
{op}    {return yytext[0];}
{id}    {yylval.str = strdup(yytext); return ID;}
{ows}   {}

%%

int yywrap ( )
{
   return 1;
}


 