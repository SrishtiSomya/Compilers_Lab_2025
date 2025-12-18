#include "y.tab.c"
#include "lex.yy.c"
#include "ctype.h"
#include <bits/stdc++.h>
using namespace std;

// -------------- ST Declarations --------------------------

//stores offset of all symbol table
int offset[100] = {};

//array of symbol tables
map<string, pair<int, int>> ST[100];

//stores the name and size of current symbol table;
pair<string, int> nST[100];

// --------------- TT Declarations ---------------------------
struct types{
    string category;
    int dimension;
    int reference;
    int width;
    string name;
};

struct types TT[100];
int TT_count = 0;

// ---------------- Symbol Table using map -------------------

int lookupST(const char *name, int nT) {
    auto it = ST[nT].find(name);
    if (it != ST[nT].end())
        return 1;
    return 0;
}

void insertST(const char *name, int type, int nT) {
    if(lookupST(name, nT) == 1) {
        cout << "Error same \"" << name << "\" found in Symbol Table\n";
        return;
    }
    ST[nT][name].first = type;
    ST[nT][name].second = offset[nT];
    int size = TT[type].width;
    offset[nT] = offset[nT] + ((size + 3)/4)*4;
    nST[nT].second = offset[nT];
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

// ---------------- Find STRUCTURE index -----------------
int findStruct(const char * id){
    for(int i = 0; i < TT_count; i++){
        if(TT[i].category == "STRUCTURE" && TT[i].name == string(id)){
            return i;
        }
    }
    return -1;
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

// ---------------- Add ARRAY type ------------------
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
 
// ---------------- Add STRUCTURE type ---------------
int addStructType(int n_ST, const char * id){
    int idx = findStruct(id);
    nST[n_ST].first = "struct " + string(id);
    if(idx != -1) return idx;
    types t;
    t.category = "STRUCTURE";
    t.reference = n_ST;
    t.name = string(id);
    TT[TT_count] = t;
    return TT_count++;
}

// ---------------- Set STRUCTURE Width ----------------------------
void setStructWidth(int n_ST, const char* id){
    int idx = findStruct(id);
    TT[idx].width = offset[n_ST];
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

    if(cat == "STRUCTURE"){
        string name = string(TT[idx].name);
        return "structure " +  name + " with symbol table " + to_string(TT[idx].reference);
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
    for (int tbl = 0; tbl < 100; ++tbl) {
        if (ST[tbl].empty()) continue;

        string title = nST[tbl].first;
        cout << "+++ Symbol table " << tbl << " [" << title << "]\n";

        for (const auto &it : ST[tbl]) {
            const string &name = it.first;
            int type  = it.second.first;
            int start = it.second.second;
            int end   = start + TT[type].width - 1;

            cout << "    "
                 << left  << setw(20) << name
                 << right << setw(6)  << start << " - "
                 << left  << setw(12) << end
                 << "  type = " << setw(4) << type << " = "
                 << getTypeName(type) << "\n";
        }

        cout << "    Total width = " << offset[tbl] << "\n";
    }
}

// ---------------- Main ----------------
int main(int argc, char *argv[]) {
    nST[0].first = "main";
    nST[0].second = 0;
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
