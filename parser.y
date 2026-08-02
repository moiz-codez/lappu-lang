%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <string>

void yyerror(const char* s);
int yylex();

static std::map<std::string, int> symbol_table;

%}

%union {
    int ival;
    char* sval;
}

%token <ival> NUMBER
%token <sval> ID
%token VAR IF WHILE PRINT TRUE FALSE
%token EQ NEQ GE LE GT LT

%left EQ NEQ
%left LT GT LE GE
%left '+' '-'
%left '*' '/'

%type <ival> expression

%%

program:
    statements
    ;

statements:
    statements statement
  | statement
  ;

statement:
    VAR ID '=' expression ';'     { symbol_table[$2] = $4; printf("Declared %s = %d\n", $2, $4); }
  | ID '=' expression ';'         { symbol_table[$1] = $3; printf("Updated %s = %d\n", $1, $3); }
  | PRINT expression ';'          { printf("Output: %d\n", $2); }
  | IF '(' expression ')' block   { if ($3) { /* handle block */ } }
  | WHILE '(' expression ')' block { while ($3) { /* handle block */ break; } }
  ;

block:
    '{' statements '}'
  ;

expression:
    expression '+' expression   { $$ = $1 + $3; }
  | expression '-' expression   { $$ = $1 - $3; }
  | expression '*' expression   { $$ = $1 * $3; }
  | expression '/' expression   { $$ = $1 / $3; }
  | expression EQ expression    { $$ = $1 == $3; }
  | expression NEQ expression   { $$ = $1 != $3; }
  | expression GT expression    { $$ = $1 > $3; }
  | expression LT expression    { $$ = $1 < $3; }
  | expression GE expression    { $$ = $1 >= $3; }
  | expression LE expression    { $$ = $1 <= $3; }
  | NUMBER                      { $$ = $1; }
  | ID { $$ = symbol_table[$1]; }
  ;

%%

void yyerror(const char* s) {
    fprintf(stderr, "Error: %s\n", s);
}
