#ifndef ADVCODEGEN_H
#define ADVCODEGEN_H

#define _INT   0
#define _LNG   1
#define _FLT   2
#define _DBL   3

#define POINTER     10
#define ARRAY       11
#define STRUCTURE   12

#define _EQ      0
#define _NEQ     1
#define _LEQ     2
#define _GEQ     3

#define LEN 256

// -------- Generic list for backpatching --------
typedef struct {
    int *items;
    int size;
    int capacity;
} List;

// ---------- Attributes ----------
typedef struct {
    int type;
    int scope;
} att1;

typedef struct {
    int category;
    int dtype;
    union {
        int ival;
        double fval;
    } val;
    int type;
    int offset;
} att2;

typedef struct {
    List nextlist;
} att3;

typedef struct {
    List truelist;
    List falselist;
} att4;

// Global IR instructions
extern int inst_no;
extern char ins[500][500];
extern int leader[500];
// Generic functions
List makelist(int i = 0);
List merge(List a, List b);
void backpatch(List list, int target);

// externs implemented in main.cpp
extern int yylex();
extern void yyerror(const char *s);
extern FILE *yyin;
 
extern void insertST(const char *name, int type, int nT);
extern int addPointerType(int base_idx);
extern int addArrayType(int base_idx, int len);
extern int addStructType(int n_ST, const char * id);
extern int findStruct( const char * id);
extern void setStructWidth(int n_ST, const char* id);

extern int getSTNo(int type);
extern int getOffset(char* id, int nST); //offset is found from Symbol Table 
extern int getWidth(int type);  //width is found from Type Table
extern int getType(char *id, int nST);  //type is found from Symbol Table
extern int getReference(int type);
extern int getDimension(int type);
extern int newtemp();
extern att2 eval(att2 A, att2 B, char op); 
extern int promote(int type1, int type2);
extern char* gettype(int type);
extern char* print(att2 addr);
extern void TT_ST();

#endif
