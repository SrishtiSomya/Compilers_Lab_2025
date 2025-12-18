%{
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "y.tab.h"
%}

%x RVALUE

ws	                [ \t\b]+
ows	             [ \t\b]*
validLvalue        [a-zA-Z_][a-zA-Z0-9_]*
validString        [a-zA-Z]+
stringReference    \${validLvalue}
num                [0-9]+
asg                [=]
op                 [\+-\^\[\],><\(\)]

%%

<INITIAL,RVALUE>{ws}		{ }
<RVALUE>{num}	 { yylval.num = atoi(yytext); return NUM; }
<INITIAL>{validLvalue}   { yylval.str = strdup(yytext); return VAL; }
<RVALUE>{validString}  { yylval.str = strdup(yytext); return STR; }
<RVALUE>{stringReference} {yylval.str = strdup(yytext + 1); return SRF; }
<INITIAL>{asg}	   { BEGIN(RVALUE); return yytext[0]; }
<RVALUE>{op}		{ return yytext[0]; }
<INITIAL,RVALUE>\\{ows}\n	{ }
<RVALUE>\n		{ BEGIN(INITIAL); return '\n'; }
<INITIAL>\n    { }
<INITIAL,RVALUE>.		{ fprintf(stderr, "    *** Lex Error: Invalid character '%c'\n", yytext[0]); }

%%

int yywrap ( )
{
   return 1;
}


 