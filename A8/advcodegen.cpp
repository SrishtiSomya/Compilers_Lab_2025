#include "y.tab.c"
#include "lex.yy.c"
#include "advcodegen.h"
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

int temp = 1;

int leader[500];
// --------------- BackPatching Constructs ------------------

int inst_no = 0;
char ins[500][500];
 
// ----------  List ----------

static List newList() {
    List l;
    l.size = 0;
    l.capacity = 4;
    l.items = (int*)malloc(sizeof(int) * l.capacity);

    if (!l.items) { 
        fprintf(stderr, "Memory allocation failed in newList\n");
        exit(1);
    }

    return l;
}

static void push(List *l, int v) {
    if (!l || !l->items) return;   

    if (l->size == l->capacity) {
        l->capacity *= 2;
        int *newItems = (int*)realloc(l->items, sizeof(int) * l->capacity);

        if (!newItems) {
            fprintf(stderr, "realloc failed in push()\n");
            free(l->items);
            exit(1);
        }

        l->items = newItems;
    }

    l->items[l->size++] = v;
}

// ----------------------- Makelist -------------------------

List makelist(int i) {
    List l = newList();
    if(i == 0) return l;
    push(&l, i);
    
    return l;
}

// ------------------ Merge --------------------------------

List merge(List a, List b) {
    List result = newList();

    for (int i = 0; i < a.size; i++)
        push(&result, a.items[i]);

    for (int i = 0; i < b.size; i++)
        push(&result, b.items[i]);

    return result;
}

// ------------------ Backpatch -----------------------------

void backpatch(List list, int target) {
    char temp[LEN];
    snprintf(temp, LEN, " %d", target);
    for (int i = 0; i < list.size; i++) {
        int index = list.items[i];
        strcat(ins[index], temp);
        leader[target] = 1;
    }
}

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
   TT[_LNG].category = "LNG";  TT[_LNG].width = 8;
   TT[_INT].category = "INT";  TT[_INT].width = 4;
   TT[_FLT].category = "FLT";  TT[_FLT].width = 4;
   TT[_DBL].category = "DBL"; TT[_DBL].width = 8;
   TT_count = 4;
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

// ----------------- ICG functions ---------------------------------

int newtemp(){
    return temp++;
}

int promote(int type1, int type2){
    return max(type1, type2);
}

char* gettype(int type) {
    if (type == _INT) return (char*)"int";
    if (type == _LNG) return (char*)"lng";
    if (type == _FLT) return (char*)"flt";
    if (type == _DBL) return (char*)"dbl";

    return (char*)"unknown";   
}

char * print(att2 addr){
    string s;
    if (addr.category == 0){
        s =  to_string(addr.val.ival);   
    }
    else if (addr.category == 1){
        double d = static_cast<double>(addr.val.fval);
        ostringstream oss;
        oss << fixed << setprecision(16) << d;   
        s = oss.str();
    }
    else if (addr.category == 2){
        s = "t" + to_string(addr.val.ival);
    }
    else if (addr.category == 3){
        s = "MEM(" + to_string(addr.offset) + "," + to_string(getWidth(addr.type)) + ")";
    }
    else if (addr.category == 4){
        s =  "MEM(t" + to_string(addr.val.ival) + "," + to_string(getWidth(addr.type)) + ")";       
    }
    return strdup(s.c_str());
}

int getOffset(char* id, int nST){
   int i = nST;
   if(ST[i].empty()) return -1;
   if(ST[i].find(id) == ST[i].end()) return -1;
   return ST[i][id].second;
}

int getType(char* id, int nST){
   int i = nST;
   if(ST[i].empty()) return -1;
   if(ST[i].find(id) == ST[i].end()) return -1;
   return ST[i][id].first;
}

int getReference(int type){
    return TT[type].reference;
}

int getWidth(int type){
    return TT[type].width;
}

int getDimension(int type){
    return TT[type].dimension;
}

int getSTNo(int type){
    return TT[type].reference;
}

att2 eval(att2 R1, att2 R4, char op) {
    att2 R;
    if(R1.type > 3 || R4.type > 3){
        sprintf(ins[inst_no++], "Error: Operands of Wrong Type!!");
    }

    char *a1 = print(R1);
    char *a2 = print(R4);
    att2 A = R1, B = R4;

    if(R1.category == 4 || R1.category == 3){
        int t = newtemp();
        sprintf(ins[inst_no++], "[%s] t%d = %s", gettype(R1.type), t, a1);
        A.category = 2; A.val.ival = t; A.dtype = _INT;
    }

    if(R4.category == 4 || R4.category == 3){
        int t = newtemp();
        sprintf(ins[inst_no++], "[%s] t%d = %s", gettype(R4.type), t, a2);
        B.category = 2; B.val.ival = t; B.dtype = _INT;
    }

    if((A.type == 1 && B.type == 2) || (A.type == 2 && B.type == 1)){
        att2 C = A;
        int t = newtemp();
        sprintf(ins[inst_no++],
                "[%s] t%d = (%s2%s)%s",
                gettype(3), t, gettype(C.type), gettype(3), print(A));
        C.type = 3; C.category = 2; C.val.ival = t;
        A = C;

        C = B;
        t = newtemp();
        sprintf(ins[inst_no++],
                "[%s] t%d = (%s2%s)%s",
                gettype(3), t, gettype(C.type), gettype(3), print(B));
        C.type = 3; C.category = 2; C.val.ival = t;
        B = C;
    }

    if(A.type > B.type){
        att2 C = B;
        int t = newtemp();
        sprintf(ins[inst_no++],
                "[%s] t%d = (%s2%s)%s",
                gettype(A.type), t, gettype(C.type), gettype(A.type), print(B));
        C.type = A.type; C.category = 2; C.val.ival = t;
        B = C;
    }
    else if(A.type < B.type){
        att2 C = A;
        int t = newtemp();
        sprintf(ins[inst_no++],
                "[%s] t%d = (%s2%s)%s",
                gettype(B.type), t, gettype(C.type), gettype(B.type), print(A));
        C.type = B.type; C.category = 2; C.val.ival = t;
        A = C;
    }

    int t = newtemp();
    R.category = 2; R.dtype = A.type; R.val.ival = t; R.offset = -1; R.type = A.type;

    sprintf(ins[inst_no++],
            "[%s] %s = %s %c %s",
            gettype(R.dtype), print(R), print(A), op, print(B));

    return R;
}

// ---------------- Generate Type Name -----------------------------
string getTypeName(int idx) {
    string cat = TT[idx].category;
    if (cat == "LNG")  return "lng";
    if (cat == "INT")  return "int";
    if (cat == "FLT")  return "flt";
    if (cat == "DBL")  return "dbl";
 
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
        return "structure " +  name + " [st = " + to_string(TT[idx].reference) + "] ";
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
    cout << "\n";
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

        cout << "    Total width = " << offset[tbl] << "\n\n";
    }
}

void TT_ST(){
    printf("+++ All declarations read\n");

    printTypeTable();
    printSymbolTable();
    
    return;
}

void printInstructions() {
    leader[inst_no++] = 1;
    for(int i = 0; i < inst_no; i++) {
        if(leader[i] == 1) printf("\n");
        printf("%3d :  %s\n", i, ins[i]);
    }
    printf("\n");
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

    printInstructions();

    if (yyin != stdin) fclose(yyin);
    return 0;
}
