/*
Name : Srishti Somya
ROll No: 23CS30055
*/
#include <bits/stdc++.h>
using namespace std;

map<string, string> mp;

string rmSpace(string s){
    string t;
    t = "";
    for(auto x: s){
       if(x == ' ' || x == '\t') continue;
       t += x;
    }
    return t;
}

int chkForm(string s){
    for(auto x: s){
        if(x == '='){
            return 1;
        }
    }
    return 0;
}

string lvalue(string s){
    string t = "";
    for(auto x: s){
        if(x == '=') break;
        else if(x >= 'a' && x <= 'z') t += x;
        else if(x >= 'A' && x <= 'Z') t += x;
        else if(x >= '0' && x <= '9') t += x;
        else return "";
    } 
    return t;
}

vector<string> split(string r){
    string t = "";
    int find = 0;
    for(auto x: r){
        if(x == '='){
            find = 1;
            continue;
        }
        if(find) t += x;
    }
    vector<string> ans;
    string a;
    for(auto x: t){
        if (x == '.'){
            ans.push_back(a);
            a.clear();
            continue;
        }
        else{
            a += x;
        }
    }
    ans.push_back(a);
    return ans;
}


string process(vector<string> &agm){
    string pr = "";
    //process $
    for(int i = 0; i < agm.size(); i++){
       string x = agm[i];
       if(x[0] == '$'){
           string t = "";
           for(int i = 1; i < x.size(); i++){
            if(x[i] == '^') break;
            t += x[i];
           }
           if(mp.find(t)== mp.end()) {
            pr = t;
            agm[i] = "";
            continue;
           }
           else{
          string v = mp[t];
          int ch = 0;
           for(int i = 1; i < x.size(); i++){
            if(x[i] == '^'||ch == 1){
                ch = 1;
                v += x[i];
            }
           }
            agm[i] = v;
           }
          
       }

    }

    //process ^
    for(int i = 0; i < agm.size(); i++){
        string x = agm[i];
        int p = 0;
        int time = 0;
        string q = "";
        for(auto y: x){
            if(y == '^'){
                p = 1;
            }
            else if(p == 1 && y >= '0' && y <= '9'){
                time *= 10;
                time += (y - '0');
            }
            else if(p == 0){
                q += y;
            }
        }
        string r = q;
        if(time == 0) time = 1;
        for(int i = 0; i < time - 1; i++){
            r += q;
        }
        agm[i] = r;
    }
    return pr;
}

string add(vector<string> &agm){
    string str = "";
    for(auto a: agm){
        str += a;
    }
    return str;
}

void lookup(string l, string r){
    mp[l] = r;
    cout << l << " is set to \"" << r << "\"\n";
    return;
}

int main(){
    string s;
    cout << "line> ";
    getline(cin, s);
 
    while(s != "exit"){
    string t = rmSpace(s);
    if(chkForm(t) == 0){
        cout << "Invalid String\n";
        cout << "line> ";
        s.clear();
        getline(cin, s);
        continue;
    }
    string l = lvalue(t);
    if(l == ""){
        cout << "Invalid Lvalue\n";
        cout << "line> ";
        s.clear();
        getline(cin, s);
        continue;
    }
    
    vector<string> agm = split(t);
    string er = process(agm);
    if(er != ""){
        cout << "Undefined Variable \"" << er << "\"\n";
    }
    string ans = add(agm);
    lookup(l, ans);
    cout << "line> ";
    s.clear();
    getline(cin, s);
    }
    return 0;
}