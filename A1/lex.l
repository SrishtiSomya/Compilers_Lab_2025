/*
Name: Srishti Somya
Roll No: 23CS30055
*/
%{
#include <bits/stdc++.h>
using namespace std;
map<string, string> symbolTable;
string emty = "";
int lineno = 1;
string lvalue = "";
string rvalue = "";
string a = "";
string b = "";
int S = -1, E = -1;
int assigned = 0;
int exponented = 0;
int ranged = 0;
%}

%x RVALUE
%x RANGESELECTOR
%x EXPONENT
%x NEWLINE
%x RANGEND
%x PREFIX
%x SUFFIX
%x ERROR

validLvalue [a-zA-Z_][a-zA-Z0-9_]*
validString [a-zA-Z]*
optwhitespace [ \t\b]*
comma {optwhitespace}[,]{optwhitespace}
caret {optwhitespace}[\^]{optwhitespace}
dot {optwhitespace}[\.]{optwhitespace}
assign {optwhitespace}[=]{optwhitespace}
suffix {optwhitespace}[>]{optwhitespace}
prefix {optwhitespace}[<]{optwhitespace}
openRange {optwhitespace}[\[]{optwhitespace}
closeRange {optwhitespace}[\]]{optwhitespace}
num [0-9]+
stringReference ${validLvalue}
emtyline ^{optwhitespace}\n
nl [\n]
jump .*\n 

%%
<ERROR>{jump} {
    ++lineno;
    lvalue = emty; rvalue = emty;
    a = ""; b = "";
    S = -1; E = -1;
    assigned = 0;
    exponented = 0;
    ranged = 0;
    BEGIN INITIAL;
}
<INITIAL>{emtyline} {
    ++lineno;
}
<INITIAL>{nl} {
    if(lvalue != "" ){
        cout << "   *** Assignment operator missing: Line " << lineno << " cannot be processed\n";
        BEGIN ERROR;
    }
}
<INITIAL>{optwhitespace}|\r|\0|\e {}
<NEWLINE>{nl} {
    if(lvalue != emty) {
        symbolTable[lvalue] = rvalue;
        cout << "+++ Line " << lineno << " processeed: " << lvalue << " is set to \"" << rvalue << "\"\n";
    }
    lvalue = emty; rvalue = emty;
    a = ""; b = "";
    S = -1; E = -1;
    assigned = 0;
    exponented = 0;
    ranged = 0;
    ++lineno;
    BEGIN INITIAL;
}
<INITIAL>{validLvalue} {
         if(lvalue != ""){
             cout << "   *** Invalid lvalue. Line " <<     lineno << " cannot be processed\n";
             BEGIN ERROR;
         }
         lvalue = yytext;
         if(symbolTable.find(lvalue) != symbolTable.end()){
            a = symbolTable[lvalue];
            b = symbolTable[rvalue];
         }
         else{
            a = ""; b = "";
         }
}
<INITIAL>{assign} {
        if(lvalue == ""){
             cout << "   *** Invalid lvalue. Line " << lineno << " cannot be processed\n";
             BEGIN ERROR;
        }
        assigned = 1;
        BEGIN RVALUE;
}
<INITIAL>. {
    cout << "   *** Invalid character \'" << yytext << "\' found. Line " << lineno << " cannot be processed\n";
    BEGIN ERROR;
}
<RVALUE>{validString} {
        string str(yytext);
        if(b != ""){
            cout << "   *** Invalid string \"" << str << "\" in rvalue: Line " << lineno << " cannot be processed\n";
            BEGIN ERROR;
        }
        a = str; b = str;
}
<RVALUE>{stringReference} {
        string str(yytext + 1);
        if(b != ""){
            cout << "   *** Invalid string \"" << str << "\r in rvalue: Line " << lineno << " cannot be processed\n";
            BEGIN ERROR;
        }
        if(symbolTable.find(str) == symbolTable.end()){
            cout << "   *** Reference to undefined variable \"" << str << "\"\n";
            a = ""; b = "";
        }
        else { a = symbolTable[str]; b = symbolTable[str];}
}
<RVALUE>{optwhitespace}/{nl} {
        rvalue += b;
        if(rvalue != ""){
          BEGIN NEWLINE;
        }
        else{
            cout << "   *** No r-value: Line " << lineno << " cannot be processed\n";
            BEGIN ERROR;
        }
}
<RVALUE>{dot} {
        rvalue += b;
        ranged = 0;
        exponented = 0;
        a = ""; b = "";
}
<RVALUE>{openRange} {
        if(b == ""){
            cout << "   *** No string argument: Line " << lineno << " cannot be processed\n";
            BEGIN ERROR;
        }
        if(ranged == 1 || exponented == 1){
            cout << "   *** No range selector: Line " << lineno << " cannot be processed\n";
            BEGIN ERROR;
        }
        else{ 
        ranged = 1;
        BEGIN RANGESELECTOR;
        }
}
<RANGESELECTOR>{prefix} {
        BEGIN PREFIX;
}
<RANGESELECTOR>{suffix} {
        BEGIN SUFFIX;
}
<PREFIX>{num} {
        int x = stoi(yytext);
        if(x < b.size()){
            b = b.substr(0, x);
        }
        BEGIN RANGEND;
}
<SUFFIX>{num} {
        int x = stoi(yytext);
        if(x < b.size()){
            b = b.substr(b.size() - x);
        }
        BEGIN RANGEND;
}
<RANGESELECTOR>{comma} {}
<RANGESELECTOR>{num}/{comma} {
        int x = stoi(yytext);
        S = x;
}
<RANGESELECTOR>{num}/{closeRange} {
        int x = stoi(yytext);
        if(S != -1){
            E = x;
            if(S > E) b = "";
            else{
             E = x;
            if (S >= b.size() ) {  
            b = "";  
            } else {
            int len = min(E + 1, (int)b.size()) - S;
            b = b.substr(S, len);
            } 
            } 
        }
        else{
            S = x;
            if (S >= 0 && S < b.size()) {
                b = b.substr(S, 1);
            } else {
                b = "";  
            }
        }
        BEGIN RANGEND;
}
<RANGEND>{closeRange} {
        BEGIN RVALUE; 
}
<RVALUE>{caret} {
        BEGIN EXPONENT;
}
<EXPONENT>{num} {
        int x  = stoi(yytext);
        if(exponented == 1){
            cout << "   *** No exponent specifier: Line " << lineno << " cannot be processed\n";
            BEGIN ERROR;
        }
        else{
        exponented = 1;
        string str = "";
        while(x--){
            str += b;
        }
        b = str;
        BEGIN RVALUE;
        }
}
<RVALUE,RANGESELECTOR,PREFIX,SUFFIX,EXPONENT,RANGEND>{optwhitespace}|\r|\0|\e {}
<RVALUE,RANGESELECTOR,PREFIX,SUFFIX,EXPONENT,RANGEND>.|\n {
    cout << "   *** Invalid character \'" << yytext << "\' found. Line " << lineno << " cannot be processed\n";
    BEGIN ERROR;
}
%%

int yywrap(){
    return 1;
}

int main(int argc, char *argv[]){
    if(argc > 1) yyin = (FILE *)fopen(argv[1], "r");
    yylex();
    fclose(yyin);
    exit(0);
}