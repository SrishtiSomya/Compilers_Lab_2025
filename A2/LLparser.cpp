/*
Name: Srishti Somya
Roll No: 23CS30055
Assignment: 3
C++ File
*/
#include <bits/stdc++.h>
using namespace std;
#include "lex.yy.c"

//function declarations (forward)
string tokenName(int token);
void advance();
void error(const string &msg);
void jump();
void LINE();
string EXPR();
string ARG();
string REST();
string XPNT();
string BASE();

// return name for token id as mentioned
string tokenName(int token) {
    switch (token) {
        case ID:  return "ID";
        case NUM: return "NUM";
        case STR: return "STR";
        case REF: return "REF";
        case LPN: return "LPN";
        case RPN: return "RPN";
        case CRT: return "CRT";
        case DOT: return "DOT";
        case ASG: return "ASG";
        case EOL: return "EOL";
        case ERR: return "LEX ERROR";
        default:  return "UNKNOWN";
    }
}

int nextToken;                  // current token number
string nextText;                 // current token text (yytext)
string lvalue = "";              // left-hand side variable 
string rvalue = "";              // right-hand side value
map<string, string> symbolTable; // store string valus

//we check the nnext token
void advance() {
    nextToken = yylex();
    nextText = tokenText;  
    return;
}

// skip all tokens until end of line : we got  an error
void jump() {
    while (nextToken != EOL && nextToken != 0) {
        advance();
    }
    if (nextToken == EOL) advance();
}

//print parse error and skip to next line
void error(const string &msg) {
    cout << "Parse error: " << msg << "\n";
    jump();
}

//parse a single line
void LINE(){
    lvalue = ""; rvalue = "";
    //empty line
    if (nextToken == EOL) { advance(); return; }
    //lexical error in line
    if (nextToken == ERR) { 
        cout << "Lexical error found, skipping line\n";
        jump();
        return;
    }
    //first token must be an ID
    if (nextToken != ID) { error("LINE: expected ID"); return; }
    lvalue = nextText;
    advance();
    //lexical error after ID
    if (nextToken == ERR) { 
        cout << "Lexical error found, skipping line\n";
        jump();
        return;
    }
    //= should must be present
    if (nextToken != ASG) { error("LINE: expected '='"); return; }
    advance();
    //parse expression
    rvalue = EXPR();
    //must end with EOL
    if (nextToken != EOL) { error("LINE: expected EOL"); return; }
    advance();
    //store variable in symbol table
    symbolTable[lvalue] = rvalue;
    cout << "+++ Storing " << lvalue << " = " << rvalue << "\n";
    return; 
}

//expression to be parsed
string EXPR() {
    //we handle lexical error
    if(nextToken == ERR) { 
        cout << "Lexical error found, skipping line\n";
        jump();
        return "";
    }
    //expression must start with STR, REF, or '('
    if(nextToken != STR && nextToken != REF && nextToken != LPN){
        if(nextToken == EOL) return "";
        error("EXPR: unexpected token");
        return "";
    }
    string a = ARG();
    string b = REST();
    return a + b;
}

//we check for optional exponent
string ARG(){
    if(nextToken == ERR) { 
        cout << "Lexical error found, skipping line\n";
        jump();
        return "";
    }
    string a = BASE();
    string b = XPNT();
    int num = 1;
    if(b != "") num = stoi(b);
    string c = "";
    //add b num times
    for(int i=0;i<num;i++) c += a;
    return c; 
}

// parse . REST of expression to concatenate later
string REST(){
   if(nextToken == ERR) { 
       cout << "Lexical error found, skipping line\n";
       jump();
       return "";
   }
   if(nextToken == DOT){
      advance();
      string a = EXPR();
      return a;
   }
   else if (nextToken == RPN || nextToken == EOL){
      return "";
   }
   else {
      error("REST: Invalid Token\n");
   }
   return "";
}

//exponent if present check
string XPNT(){
    if(nextToken == ERR) { 
        cout << "Lexical error found, skipping line\n";
        jump();
        return "";
    }
    if(nextToken == CRT){
        advance();
        if(nextToken != NUM) { error("XPNT: expected NUM"); return ""; }
        string numStr = nextText;
        advance();
        return numStr;
    }
    else{
        return "";
    }
    return "";
}

//BASE gives string, reference, or (expression)
string BASE() {
    if(nextToken == ERR) { 
        cout << "Lexical error found, skipping line\n";
        jump();
        return "";
    }
    if(nextToken == STR){
        string a = nextText;
        advance();
        return a;
    }
    else if(nextToken == REF){
        string a = nextText;
        advance();
        if(symbolTable.find(a) != symbolTable.end()){
           return symbolTable[a];
        }
        return "";
    }
    else if(nextToken == LPN){
        advance();
        string a = EXPR();
        if(nextToken != RPN) { error("Base: expected ) "); return ""; }
        advance();
        return a;
    }
    else{
        error("BASE: expected STR, REF, or '('");
        return "";
    }
    return "";
}

// main funct open file  run ll(1) parser
int main(int argc, char **argv) {
    if(argc > 1) yyin = (FILE *)fopen(argv[1], "r");
    advance(); 
    while (nextToken != 0) {  
        LINE();
    }
    fclose(yyin);
    exit(0);
}
