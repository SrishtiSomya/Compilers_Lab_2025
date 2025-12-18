/*
Name: Srishti Somya
Roll No: 23CS30055
Assignment: 3
Lex File*/
%{
#include <bits/stdc++.h>
using namespace std;

//keeps track of the line number
int lineno = 1;
//token type of terminals and non terminals 
#define ID 257
#define NUM 258
#define STR 259
#define REF 260
#define LPN 261
#define RPN 262
#define CRT 263 
#define PLUS 264
#define ASG 265
#define EOL 266
#define ERR 267 // error state for lexical error to jump line 
#define END 268

string tokenText;
%}

%x RVALUE
%x ERROR

validLvalue     [a-zA-Z_][a-zA-Z0-9_]*
validString     [a-zA-Z]+
optwhitespace   [ \t\b\r]* 
caret           {optwhitespace}\^{optwhitespace}
plus             {optwhitespace}\+{optwhitespace}
assign          {optwhitespace}={optwhitespace}
openBracket     {optwhitespace}\({optwhitespace}
closeBracket    {optwhitespace}\){optwhitespace}
num             [0-9]+
stringReference \$({validLvalue})
emptyline       ^{optwhitespace}\n
nl              \n
skipline        .*\n

%%

<INITIAL>{emptyline} {
    ++lineno;
    return EOL;
}
<INITIAL>{optwhitespace}  {}
<INITIAL>{validLvalue} {
    tokenText = yytext;
    return ID;
}
<INITIAL>{assign} {
    BEGIN(RVALUE);
    tokenText = "=";
    return ASG;
} 
<RVALUE>{validString} {
    tokenText = yytext;
    return STR;
}
<RVALUE>{stringReference} {
    tokenText = yytext + 1;
    return REF;
}
<RVALUE>{num} {
    tokenText = yytext;
    return NUM;
}
<RVALUE>{plus}          {tokenText = "+"; return PLUS; }
<RVALUE>{caret}        {tokenText = "^"; return CRT; }
<RVALUE>{openBracket}  {tokenText = "("; return LPN; }
<RVALUE>{closeBracket} {tokenText = ")"; return RPN; }
<RVALUE>{emptyline} {
    ++lineno;
    BEGIN(INITIAL);
    tokenText = yytext;
    return EOL;
}
<RVALUE>{nl} {
    ++lineno;
    BEGIN(INITIAL);
    tokenText = yytext;
    return EOL;
}
<RVALUE>{optwhitespace}  {}
<INITIAL>. {
    cout << "   *** Invalid character '" << yytext << "' found. Line " << lineno << " cannot be processed\n";
    BEGIN(ERROR);
}
<RVALUE>. {
    cout << "   *** Invalid character '" << yytext << "' found. Line " << lineno << " cannot be processed\n";
    BEGIN(ERROR);
    return ERR;
}
<ERROR>{skipline} {
    ++lineno;
    BEGIN(INITIAL);
    return ERR;
}
<<EOF>> {
    return END;
}

%%

int yywrap() {
    return 1;
}
