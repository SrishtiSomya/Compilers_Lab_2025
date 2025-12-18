#ifndef BASICCODEGEN_H
#define BASICCODEGEN_H

#define _INT   0
#define _LNG   1
#define _FLT   2
#define _DBL   3

#define POINTER     10
#define ARRAY       11
#define STRUCTURE   12


typedef struct {
    int type;
    int scope; // tells the scope of variable declared
} att1;

typedef struct {
    int category;  // intconst, fltconst, temp, offset, toffset
    int dtype;
    union {
        int ival;   // intconst, temp number, offset number
        double fval; // fltconst only
    } val;
    int type;       // index into TT
    int offset;
} att2;


#endif
