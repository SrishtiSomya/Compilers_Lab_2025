#include "y.tab.c"
#include "lex.yy.c"
#include "ctype.h"
#include <bits/stdc++.h>
using namespace std;

// -------------- All Declarations --------------------------

int offset = 0;

map<string, pair<int, int>> ST;

struct types{
    string category;
    int dimension;
    int reference;
    int width;
};

struct types TT[100];
int TT_count = 0;

// ---------------- Symbol Table using map -------------------

int lookupST(const char *name) {
    auto it = ST.find(name);
    if (it != ST.end())
        return 1;
    return 0;
}

void insertST(const char *name, int type) {
    ST[name].first = type;
    ST[name].second = offset;
    int size = TT[type].width;
    offset = offset + ((size + 3)/4)*4;
}

// ---------------- Type Table using Array of Structures ------ 

void addBasicTypes(){
   TT[0].category = "VOID";  TT[0].width = 0;
   TT[1].category = "UCHR";  TT[1].width = 1;
   TT[2].category = "CHR";   TT[2].width = 1;
   TT[3].category = "SRT";  TT[3].width = 2;
   TT[4].category = "USRT";  TT[4].width = 2;
   TT[5].category = "LNG";  TT[5].width = 8;
   TT[6].category = "ULNG";  TT[6].width = 8;
   TT[7].category = "UINT";  TT[7].width = 4;
   TT[8].category = "INT";  TT[8].width = 4;
   TT[9].category = "FLT";  TT[9].width = 4;
   TT[10].category = "DBL"; TT[10].width = 8;
   TT_count = 11;
}

// ---------------- Find Index ----------------
int findIndex(int category, int base_idx, int len = 0) {
    for (int i = 0; i < TT_count; i++) {
        if (category == ARRAY && TT[i].category == "ARRAY" &&
            TT[i].dimension == len && TT[i].reference == base_idx) {
            return i;
        } 
        else if (category == POINTER && TT[i].category == "POINTER" &&
                 TT[i].dimension == 0 && TT[i].reference == base_idx) {
            return i;
        }
    }
    return -1; // not found
}

// ---------------- Add POINTER type ----------------
int addPointerType(int base_idx) {
    int idx = findIndex(POINTER, base_idx);
    if (idx != -1) return idx;

    types t;
    t.category = "POINTER";
    t.dimension = 0;
    t.reference = base_idx;
    t.width = 8;

    TT[TT_count] = t;
    return TT_count++;
}

// ---------------- Add ARRAY type ----------------
int addArrayType(int base_idx, int len) {
    int idx = findIndex(ARRAY, base_idx, len);
    if (idx != -1) return idx;

    types t;
    t.category = "ARRAY";
    t.dimension = len;
    t.reference = base_idx;
    t.width = TT[base_idx].width * len;

    TT[TT_count] = t;
    return TT_count++;
}
 
// ---------------- Generate Type Name -----------------------------
string getTypeName(int idx) {
    string cat = TT[idx].category;

    if (cat == "VOID") return "void";
    if (cat == "UCHR") return "unsigned char";
    if (cat == "CHR")  return "char";
    if (cat == "SRT")  return "short";
    if (cat == "USRT") return "unsigned short";
    if (cat == "LNG")  return "long";
    if (cat == "ULNG") return "unsigned long";
    if (cat == "UINT") return "unsigned int";
    if (cat == "INT")  return "int";
    if (cat == "FLT")  return "float";
    if (cat == "DBL")  return "double";
 
    if (cat == "ARRAY") {
        int base = TT[idx].reference;
        int len = TT[idx].dimension;
        return "array(" + to_string(len) + "," + getTypeName(base) + ")";
    }

    if (cat == "POINTER") {
        int base = TT[idx].reference;
        return "pointer(" + getTypeName(base) + ")";
    }

    return cat;
}

// ---------------- Print Type Table ----------------
void printTypeTable() {
    cout << "+++ " << TT_count << " types\n";
    for (int i = 0; i < TT_count; i++) {
        cout << "    Type " << setw(3) << i << ":  " 
             << setw(8) << TT[i].width << "    " << getTypeName(i)  << "\n";;
    }
}


// ---------------- Print Symbol Table ----------------
void printSymbolTable() {
    cout << "+++ Symbol table\n";

    for (auto &it : ST) {
        string name = it.first;
        int type = it.second.first;
        int start = it.second.second;
        int width = TT[type].width;

        cout << "    " << left << setw(15) << name << " "
             << setw(5) << start << " - " << setw(5) << (start + width - 1)
             << "   type = " << setw(4) << type <<  getTypeName(type) << "\n";
    }

    cout << "    Total width = " << offset << "\n";
}

// ---------------- Main ----------------
int main(int argc, char *argv[]) {
    addBasicTypes();
    yydebug = 0;
    if (argc > 1) yyin = fopen(argv[1], "r");
    else yyin = stdin;


    yyparse();

    if (yyin != stdin) fclose(yyin);

    printf("+++ All declarations read\n");

    printTypeTable();
    printSymbolTable();

    return 0;
}
