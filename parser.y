%{
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>
    //new
    #include "symbol_table.h"

    int yylex();
    void yyerror(const char* s);
%}

%token HASH INCLUDE DEFINE DOT HEADER_TYPE STRING
%token INT VOID IF ELSE MAIN RETURN
%token PLUS MINUS MULTIPLY DIVIDE MODULO ASSIGN
%token EQUAL GTEQ GT LTEQ LT
%token LPAREN RPAREN LBRACE RBRACE SEMICOLON COMMA
%token IDENTIFIER NUMBER

%left MINUS PLUS
%left MULTIPLY DIVIDE MODULO

%nonassoc LOW_ELSE
%nonassoc ELSE

%start source_code

%%

source_code : preprocess_blocks code_units main_block code_units
            | 
            ;

preprocess_blocks : preprocess_blocks include_block
                  | preprocess_blocks define_block
                  |
                  ;

include_block : HASH INCLUDE LT lib_header GT
              | HASH INCLUDE STRING
              ;

lib_header : IDENTIFIER DOT HEADER_TYPE
           ;

define_block : HASH DEFINE IDENTIFIER NUMBER
             ;

code_units : code_units function_unit
           |
           ;

function_unit : function_decl
             ;

main_block : return_type MAIN LPAREN RPAREN LBRACE statement_group RBRACE
           ;

function_decl : return_type IDENTIFIER LPAREN param_list RPAREN function_body
              ;

function_body : LBRACE statement_group RBRACE
              ;

return_type : INT
            | VOID
            ;

statement_group : statement_group single_statement
                |
                ;

single_statement : assign_statement
                 | declaration_statement
                 | call_statement
                 | return_statement
                 | conditional_block
                 ;

param_list : param_elements
           |
           ;

param_elements : param_elements COMMA param
               | param
               ;

param : INT IDENTIFIER
      ;

declaration_statement : INT variable_group SEMICOLON
                      ;

variable_group : IDENTIFIER
               | IDENTIFIER ASSIGN expression
               | variable_group COMMA IDENTIFIER
               | variable_group COMMA IDENTIFIER ASSIGN expression
               ;

assign_statement : IDENTIFIER ASSIGN expression SEMICOLON
                 ;

return_statement : RETURN expression SEMICOLON
                 | RETURN SEMICOLON
                 ;

call_statement : IDENTIFIER LPAREN argument_list RPAREN SEMICOLON
               | IDENTIFIER LPAREN RPAREN SEMICOLON
               ;

argument_list : argument_list COMMA IDENTIFIER
              | argument_list COMMA NUMBER
              | IDENTIFIER
              | NUMBER
              ;
    
conditional_block : IF LPAREN condition_expr RPAREN LBRACE statement_group RBRACE %prec LOW_ELSE
                  | IF LPAREN condition_expr RPAREN single_statement %prec LOW_ELSE
                  | IF LPAREN condition_expr RPAREN LBRACE statement_group RBRACE ELSE LBRACE statement_group RBRACE
                  | IF LPAREN condition_expr RPAREN single_statement ELSE single_statement
                  | IF LPAREN condition_expr RPAREN LBRACE statement_group RBRACE ELSE single_statement
                  | IF LPAREN condition_expr RPAREN single_statement ELSE LBRACE statement_group RBRACE
                  ;

expression : expression PLUS term_unit
           | expression MINUS term_unit
           | term_unit
           ;

term_unit : term_unit MULTIPLY factor_unit
          | term_unit DIVIDE factor_unit
          | term_unit MODULO factor_unit
          | factor_unit
          ;

factor_unit : LPAREN expression RPAREN
            | IDENTIFIER
            | NUMBER
            ;

condition_expr : expression comparator expression
               | expression
               ;

comparator : EQUAL
           | LT
           | GT
           | GTEQ
           | LTEQ
           ;

%%

void yyerror(const char* msg) {
    extern char *yytext;
    fprintf(stderr, "SyntaxError: %s\n", msg);

    if (strcmp(yytext, ";") == 0) {
        fprintf(stderr, "Unexpected token '%s' encountered. A semicolon may be misplaced or unexpected here.\n", yytext);
    } else if (strcmp(yytext, "{") == 0) {
        fprintf(stderr, "Unmatched '{' encountered. A corresponding '}' is required to properly close the block.\n", yytext);
    } else if (strcmp(yytext, "(") == 0) {
        fprintf(stderr, "Unmatched '(' encountered. A corresponding ')' is required to complete the expression.\n", yytext);
    } else if (strcmp(yytext, "}") == 0) {
        fprintf(stderr, "Unexpected '}' encountered. No matching '{' exists for this token.\n", yytext);
    } else if (strcmp(yytext, ")") == 0) {
        fprintf(stderr, "Unexpected ')' encountered. No matching '(' exists for this token.\n", yytext);
    } else if (strcmp(yytext, "#") == 0) {
        fprintf(stderr, "Invalid preprocessor directive syntax. Verify the format for directives such as #include or #define.\n");
    } else {
        fprintf(stderr, "Unexpected token '%s' encountered. Review the surrounding syntax for potential errors.\n", yytext);
    }
}