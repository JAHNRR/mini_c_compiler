#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define TABLE_SIZE 100

// Symbol Table Entry
typedef struct Symbol {
    char name[50];
    int value;
    int initialized; // Flag (1 if initialized, 0 if not)
    struct Symbol* next; // pointer for handling collisions
} Symbol;

// Symbol Table (Hash Map)
Symbol* symbol_table[TABLE_SIZE];

// Hash Function
unsigned int hash(char *name) {
    unsigned int hash = 0;
    while (*name) {
        hash = (hash * 31) + *name;
        name++;
    }
    return hash % TABLE_SIZE;
}

// Insert into Symbol Table
void insert_symbol(char *name, int value, int initialized) {
    unsigned int index = hash(name);
    Symbol* new_symbol = (Symbol*)malloc(sizeof(Symbol));
    strcpy(new_symbol->name, name);
    new_symbol->value = value;
    new_symbol->initialized = initialized;
    new_symbol->next = symbol_table[index];
    symbol_table[index] = new_symbol;
}

// Lookup Symbol
Symbol* lookup_symbol(char *name) {
    unsigned int index = hash(name);
    Symbol* temp = symbol_table[index];
    while (temp) {
        if (strcmp(temp->name, name) == 0) return temp;
        temp = temp->next;
    }
    return NULL;
}

// Print Symbol Table
void print_symbol_table() {
    printf("\nSymbol Table:\n");
    for (int i = 0; i < TABLE_SIZE; i++) {
        Symbol* temp = symbol_table[i];
        while (temp) {
            printf("Name: %s, Value: %d, Initialized: %d\n", temp->name, temp->value, temp->initialized);
            temp = temp->next;
        }
    }
}

#endif
