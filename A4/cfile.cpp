#include "y.tab.c"
#include "lex.yy.c"

#include <bits/stdc++.h>
using namespace std;

// ---------------- Symbol Table using map ----------------
map<string, string> symbol_table;

char* lookup_symbol(const char *name) {
    auto it = symbol_table.find(name);
    if (it != symbol_table.end())
        return strdup(it->second.c_str());
    return nullptr;
}

void set_symbol(const char *name, const char *value) {
    symbol_table[name] = value;
}

// ---------------- String Functions ----------------
char *str_concat(char *s1, char *s2) {
    string res = string(s1) + string(s2);
    return strdup(res.c_str());
}

char *str_subtract(char *s1, char *s2) {
    string a(s1), b(s2), res;
    size_t j = 0;
    for (char c : a) {
        if (j < b.size() && c == b[j]) j++;
        else res.push_back(c);
    }
    return strdup(res.c_str());
}

char *str_power(char *s, int n) {
    if (n <= 0) return strdup("");
    string res;
    for (int i = 0; i < n; i++) res += s;
    return strdup(res.c_str());
}

char *str_range(char *s, struct range *r) {
    string str(s);
    int len = str.size();
    int from = r->from, to = r->to;

    if (r->type == 1) { // prefix
        if (to >= len) to = len - 1;
        return strdup(str.substr(0, to).c_str());
    } 
    else if (r->type == 2) { // last-n
        from = (from < len) ? len - from : 0;
        to = len - 1;
    }

    if (from > to) return strdup("");
    if (to >= len) to = len - 1;
    return strdup(str.substr(from, to - from + 1).c_str());
}

char *str_id_ref(char *id) {
    char *value = lookup_symbol(id);
    if (value) return value;
    cerr << "***Undefined symbol: " << id << endl;
    return strdup("");
}

char *str_str(char *s) {
    return strdup(s);
}

// ---------------- Main ----------------
int main(int argc, char *argv[]) {
    yydebug = 0;
    if (argc > 1) yyin = fopen(argv[1], "r");
    else yyin = stdin;


    yyparse();

    if (yyin != stdin) fclose(yyin);
    return 0;
}
