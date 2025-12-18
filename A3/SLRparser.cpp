/*
Name: Srishti Somya
Roll No: 23CS30055
Assignment: 3
C++ File
*/

/*
   Non-Terminals
LINE: L
EXPR: E
ARG: A
REST: R
BASE: B
XPNT: X
   Terminals
ID = 
^ NUM
STR
+
$ID
()
*/

#include <bits/stdc++.h>
using namespace std;
#include "lex.yy.c"

int nextToken;
string nextText;

void advance() {
    nextToken = yylex();
    nextText = tokenText;  
    return;
}

string tokenName(int token) {
    switch (token) {
        case ID:  return "ID"; /*returns a string*/
        case NUM: return "NUM"; /*returns an integer*/
        case STR: return "STR"; /*returns an string*/
        case REF: return "REF"; /*returns an string $ID */
        case LPN: return "LPN"; 
        case RPN: return "RPN";
        case CRT: return "CRT";
        case PLUS: return "PLUS";
        case ASG: return "ASG";
        case EOL: return "EOL";
        case ERR: return "LEX ERROR";
        case END: return "EOF";
        default:  return "UNKNOWN";
    }
}

string lvalue = "";              // left-hand side variable 
string rvalue = "";              // right-hand side value
map<string, string> SymbolTable;  //map to store string varibles

struct Production {
    string lhs;       
    int rhs_length;  // # of symbols in RHS
};

vector<Production> productions = {
    {"L'", 1},  // 0: L′ → L
    {"L", 3},   // 1: L → ID = E
    {"E", 2},   // 2: E → A R
    {"R", 0},   // 3: R → ε
    {"R", 2},   // 4: R → + E
    {"A", 2},   // 5: A → B X
    {"X", 0},   // 6: X → ε
    {"X", 2},   // 7: X → ^ NUM
    {"B", 1},   // 8: B → STR
    {"B", 1},   // 9: B → $ID
    {"B", 3},   // 10: B → ( E )
};
  
struct Element {
    int state;
    enum Type { NONE, INT, SRG } type;
    int i;
    string s;

    // Default
    Element(int st = -1) : state(st), type(NONE), i(0) {}

    // For integers
    Element(int st, int val) : state(st), type(INT), i(val) {}

    // For strings
    Element(int st, const std::string &str) : state(st), type(SRG), s(str) {}

    void print() const {
        cout << "[State: " << state;
        if (type == INT) cout << ", INT: " << i;
        else if (type == SRG) cout << ", STR: " << s;
        else cout << ", NONE";
        cout << "]";
    }
};

stack<Element> parseStack;

enum ActionType { SHIFT, REDUCE, ACCEPT, PERROR };

struct Action {
    ActionType type;
    int number;
    Action(ActionType t = PERROR, int n = -1) : type(t), number(n) {}
};

const int NUM_STATES = 18;
const int NUM_TOKENS = 11;
const int NUM_NONTERMS = 6;
 
map<string,int> termIdx, nonTermIdx;

void fillIdx() {
    // Terminals
    termIdx["ID"] = 0;
    termIdx["STR"] = 1;
    termIdx["REF"] = 2;
    termIdx["NUM"] = 3;
    termIdx["ASG"] = 4;
    termIdx["PLUS"] = 5;
    termIdx["CRT"] = 6;
    termIdx["LPN"] = 7;
    termIdx["RPN"] = 8;
    termIdx["EOL"] = 9;

    // Non-terminals
    nonTermIdx["L"] = 0;
    nonTermIdx["E"] = 1;
    nonTermIdx["A"] = 2;
    nonTermIdx["R"] = 3;
    nonTermIdx["B"] = 4;
    nonTermIdx["X"] = 5;
}


Action ACTION[NUM_STATES][NUM_TOKENS];
int GOTO[NUM_STATES][NUM_NONTERMS];

 
void initTables() {
    for(int i = 0; i < NUM_STATES; i++) {
        for(int j = 0; j < NUM_TOKENS; j++) {
            ACTION[i][j] = Action(PERROR, -1);
        }
        for(int j = 0; j < NUM_NONTERMS; j++) {
            GOTO[i][j] = -1;
        }
    }

    // ----- ACTION -----
    // state 0
    ACTION[0][termIdx["ID"]]   = Action(SHIFT, 2);
    GOTO[0][nonTermIdx["L"]]   = 1;

    // state 1
    ACTION[1][termIdx["EOL"]]  = Action(ACCEPT, -1);

    // state 2
    ACTION[2][termIdx["ASG"]]  = Action(SHIFT, 5);

    // state 3
    ACTION[3][termIdx["RPN"]]  = Action(REDUCE, 2);
    ACTION[3][termIdx["EOL"]]  = Action(REDUCE, 2);

    // state 4
    ACTION[4][termIdx["EOL"]]  = Action(REDUCE, 1);

    // state 5
    ACTION[5][termIdx["STR"]]  = Action(SHIFT, 11);
    ACTION[5][termIdx["REF"]]  = Action(SHIFT, 12);
    ACTION[5][termIdx["LPN"]]  = Action(SHIFT, 10);
    GOTO[5][nonTermIdx["E"]]   = 4;
    GOTO[5][nonTermIdx["A"]]   = 6;
    GOTO[5][nonTermIdx["B"]]   = 15;

    // state 6
    ACTION[6][termIdx["PLUS"]] = Action(SHIFT, 7);
    ACTION[6][termIdx["RPN"]]  = Action(REDUCE, 3);
    ACTION[6][termIdx["EOL"]]  = Action(REDUCE, 3);
    GOTO[6][nonTermIdx["R"]]   = 3;

    // state 7
    ACTION[7][termIdx["STR"]]  = Action(SHIFT, 11);
    ACTION[7][termIdx["REF"]]  = Action(SHIFT, 12);
    ACTION[7][termIdx["LPN"]]  = Action(SHIFT, 10);
    GOTO[7][nonTermIdx["E"]]   = 13;
    GOTO[7][nonTermIdx["A"]]   = 6;
    GOTO[7][nonTermIdx["B"]]   = 15;

    // state 8
    ACTION[8][termIdx["RPN"]]  = Action(SHIFT, 9);

    // state 9
    ACTION[9][termIdx["PLUS"]] = Action(REDUCE, 10);
    ACTION[9][termIdx["CRT"]]  = Action(REDUCE, 10);
    ACTION[9][termIdx["RPN"]]  = Action(REDUCE, 10);
    ACTION[9][termIdx["EOL"]]  = Action(REDUCE, 10);

    // state 10
    ACTION[10][termIdx["STR"]] = Action(SHIFT, 11);
    ACTION[10][termIdx["REF"]] = Action(SHIFT, 12);
    ACTION[10][termIdx["LPN"]] = Action(SHIFT, 10);
    GOTO[10][nonTermIdx["E"]]  = 8;
    GOTO[10][nonTermIdx["A"]]  = 6;
    GOTO[10][nonTermIdx["B"]]  = 15;

    // state 11
    ACTION[11][termIdx["PLUS"]] = Action(REDUCE, 8);
    ACTION[11][termIdx["CRT"]]  = Action(REDUCE, 8);
    ACTION[11][termIdx["RPN"]]  = Action(REDUCE, 8);
    ACTION[11][termIdx["EOL"]]  = Action(REDUCE, 8);

    // state 12
    ACTION[12][termIdx["PLUS"]] = Action(REDUCE, 9);
    ACTION[12][termIdx["CRT"]]  = Action(REDUCE, 9);
    ACTION[12][termIdx["RPN"]]  = Action(REDUCE, 9);
    ACTION[12][termIdx["EOL"]]  = Action(REDUCE, 9);

    // state 13
    ACTION[13][termIdx["RPN"]]  = Action(REDUCE, 4);
    ACTION[13][termIdx["EOL"]]  = Action(REDUCE, 4);

    // state 14
    ACTION[14][termIdx["PLUS"]] = Action(REDUCE, 5);
    ACTION[14][termIdx["RPN"]]  = Action(REDUCE, 5);
    ACTION[14][termIdx["EOL"]]  = Action(REDUCE, 5);

    // state 15
    ACTION[15][termIdx["PLUS"]] = Action(REDUCE, 6);
    ACTION[15][termIdx["CRT"]]  = Action(SHIFT, 16);
    ACTION[15][termIdx["RPN"]]  = Action(REDUCE, 6);
    ACTION[15][termIdx["EOL"]]  = Action(REDUCE, 6);
    GOTO[15][nonTermIdx["X"]]   = 14;

    // state 16
    ACTION[16][termIdx["NUM"]]  = Action(SHIFT, 17);

    // state 17
    ACTION[17][termIdx["PLUS"]] = Action(REDUCE, 7);
    ACTION[17][termIdx["RPN"]]  = Action(REDUCE, 7);
    ACTION[17][termIdx["EOL"]]  = Action(REDUCE, 7);
}

void printStack(stack<Element> st) {   
    cout << "ParseStack: ";
    vector<Element> elems;

    while (!st.empty()) {
        const Element &topElm = st.top();   
        elems.emplace_back(topElm);         
        st.pop();                         
    }

    cout << elems.size() << " : \n";
    reverse(elems.begin(), elems.end());
    for (auto &e : elems) {
        e.print();
        cout << " ";
    }
    cout << "\n";
}


bool isInt(const string &s) {
    if (s.empty()) return false;      
    for (char c : s) {
        if (c < '0' || c > '9') return false;  
    }
    return true;
}

int main(int argc, char** argv) {

    fillIdx(); 
    initTables();

    parseStack.push(Element(0));  
    if (argc > 1) yyin = (FILE *)fopen(argv[1], "r");
    
    advance();
    while(nextToken != 0 ){
        parseStack = stack<Element>();   
        parseStack.push(Element(0));
         
        if (nextToken == 0) break;   
        cout << "++++++ Going to parse next statement!!\n";
        cout << "0 ";
        //if(nextToken == EOL) continue;
        while (true) {
        
        int currentState = parseStack.top().state;
        int tokIdx = termIdx[tokenName(nextToken)];

        Action action = ACTION[currentState][tokIdx];
       

        if (action.type == SHIFT) {
            if (tokenName(nextToken) == "NUM") {
                int num = stoi(nextText);
                parseStack.push(Element(action.number, num));  
            } else {
                parseStack.push(Element(action.number, tokenText));  
            }
            cout << "[s" << action.number << "] -> " << action.number << " ";
            advance();
        }
        else if (action.type == REDUCE) {
            Production prod = productions[action.number];

            cout << "[r" << action.number << "] ";

            vector<Element> rhsElements;
            for (int i = 0; i < prod.rhs_length; ++i) {
                Element e1 = parseStack.top();
                rhsElements.push_back(e1);
                parseStack.pop();
                cout << " <- " << parseStack.top().state << " ";
            }
            reverse(rhsElements.begin(), rhsElements.end());

            string lhsValue;
            switch (action.number) {
                case 0: lhsValue = (rhsElements[0].type == Element::SRG) ? (rhsElements[0].s) : ""; break;
                case 1: {
                    string varName = (rhsElements[0].type == Element::SRG) ? (rhsElements[0].s) : "";
                    string exprVal = (rhsElements[2].type == Element::SRG) ? (rhsElements[2].s) : "";
                    SymbolTable[varName] = exprVal;
                    lhsValue = varName;
                    lvalue = varName;
                    rvalue = exprVal;

                } break;
                case 2: {
                    string aVal = (rhsElements[0].type == Element::SRG) ? (rhsElements[0].s) : "";
                    string rVal = (rhsElements[1].type == Element::SRG) ? (rhsElements[1].s) : "";
                    if(aVal == "(" || aVal == ")" || aVal == "+" || aVal == "^") aVal = "";
                    if(rVal == "(" || rVal == ")" || rVal == "+" || rVal == "^") rVal = "";
                    lhsValue = aVal + rVal;
                } break;
                case 3: lhsValue = ""; break;
                case 4: {
                    string eVal = (rhsElements[1].type == Element::SRG) ? (rhsElements[1].s) : "";
                    lhsValue =  eVal;
                } break;
                case 5: {
                    string bVal = (rhsElements[0].type == Element::SRG) ? (rhsElements[0].s) : "";
                    string xVal = (rhsElements[1].type == Element::SRG) ? (rhsElements[1].s) : "";
                    lhsValue = bVal + xVal;
                } break;
                case 6: {
                    lhsValue = "";
                } break;
                case 7: {
                    cout << "here\n";
                    int numVal = (rhsElements[1].type == Element:: INT) ? (rhsElements[1].i) : 1;
                    Element e1 = parseStack.top();
                    parseStack.pop();
                    string s1 = e1.s;
                    string s2 = "";
                    for(int i = 0; i < numVal; i++){
                        s2 += s1;
                    }
                    e1.s = s2;
                    parseStack.push(e1);
                    lhsValue = to_string(numVal);

                } break;
                case 8: lhsValue = (rhsElements[0].type == Element::SRG) ? (rhsElements[0].s) : ""; break;
                case 9: {
                    lhsValue = (rhsElements[0].type == Element::SRG) ? (rhsElements[0].s) : "";
                    lhsValue = SymbolTable[lhsValue];
                } break;
                case 10: {
                    string eVal = (rhsElements[1].type == Element::SRG) ? (rhsElements[1].s) : "";
                    lhsValue = eVal;
                } break;
            }

            int stateAfterPop = parseStack.top().state;

            int gotoState = GOTO[stateAfterPop][nonTermIdx[prod.lhs]];

            cout << " -> " << gotoState << "\n";
            
            if(isInt(lhsValue)){
                 parseStack.push(Element(gotoState, stoi(lhsValue)));
            }
            else parseStack.push(Element(gotoState, lhsValue));
        }
        else if (action.type == ACCEPT) {
            cout << " -> ACCEPT \n";
            cout << "+++ Stored " << lvalue << " = " << rvalue << "\n\n";
            advance();
            if (nextToken == 0 || nextToken == END) {
              return 0;   
            }
            break;   
        }
        else {
            cout << "Syntax error: empty ACTION[" << currentState << "," << tokenName(nextToken) << "]\n";
            exit(0);
        }
    }

    }
    fclose(yyin);
    return 0;
}
