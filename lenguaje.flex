import java_cup.runtime.Symbol;

%%

%class Lexer
%public
%cup
%unicode
%line
%column

/* Estado exclusivo para la recuperación en modo pánico */
%xstate PANICO

%{
    /*
     * Objetivo: guardar los errores léxicos para escribirlos en el archivo de salida.
     * Entradas: ninguna (la llena reportarError).
     * Salidas: lista de mensajes, en el orden en que ocurrieron.
     * Restricciones: la lee Main después de cada llamada a next_token().
     */
    public java.util.ArrayList<String> errores = new java.util.ArrayList<>();

    /*
     * Objetivo: crear un Symbol con tipo, lexema, línea y columna.
     * Entradas: tipo (constante de sym), valor del lexema.
     * Salidas: Symbol (left = línea, right = columna, ambas desde 1).
     * Restricciones: debe existir en sym.
     */
    private Symbol token(int tipo, Object lexema) {
        return new Symbol(tipo, yyline + 1, yycolumn + 1, lexema);
    }

    /*
     * Objetivo: reportar un error léxico.
     * Entradas: el texto que provocó el error.
     * Salidas: agrega el mensaje a la lista errores y lo imprime en System.err.
     * Restricciones: no tiene.
     */
    private void reportarError(String lexema) {
        String mensaje = "Error léxico en línea " + (yyline + 1)
            + ", columna " + (yycolumn + 1)
            + ": secuencia inválida '" + lexema + "'";
        errores.add(mensaje);
        System.err.println(mensaje);
    }
%}

/* --- Macros --- */
ID            = [a-zA-Z_][a-zA-Z0-9_]*
ENTERO        = [0-9]+
FLOTANTE      = ([0-9]+ "." [0-9]* | "." [0-9]+)
CHAR_LIT      = \' ([^\'\\\r\n] | \\[^\r\n]) \'
STRING_LIT    = \" ([^\"\\\r\n] | \\[^\r\n])* \"
COMENT_LINEA  = "|" [^\r\n]*
COMENT_MULTI  = "¡" [^!]* "!"
ESPACIO       = [ \t\f\r\n]+

%%

/* 1. Comentarios y espacios (inciso s) */
{COMENT_LINEA}  { /* ignorar */ }
{COMENT_MULTI}  { /* ignorar */ }
{ESPACIO}       { /* ignorar */ }

/* 2. Palabras reservadas (antes de {ID}) */
"glob"      { return token(sym.GLOB, yytext()); }
"loc"       { return token(sym.LOC, yytext()); }
"gift"      { return token(sym.GIFT, yytext()); }
"navidad"   { return token(sym.NAVIDAD, yytext()); }
"coal"      { return token(sym.COAL, yytext()); }
"if"        { return token(sym.IF, yytext()); }
"elif"      { return token(sym.ELIF, yytext()); }
"else"      { return token(sym.ELSE, yytext()); }
"loop"      { return token(sym.LOOP, yytext()); }
"exit"      { return token(sym.EXIT, yytext()); }
"when"      { return token(sym.WHEN, yytext()); }
"end"       { return token(sym.END, yytext()); }
"switch"    { return token(sym.SWITCH, yytext()); }
"return"    { return token(sym.RETURN, yytext()); }
"break"     { return token(sym.BREAK, yytext()); }
"show"      { return token(sym.SHOW, yytext()); }
"get"       { return token(sym.GET, yytext()); }
"pot"       { return token(sym.POT, yytext()); }
"mod"       { return token(sym.MOD, yytext()); }
/* Tipos y booleanos (símbolos supuestos: el Anexo no define estas palabras) */
"int"       { return token(sym.INT, yytext()); }
"float"     { return token(sym.FLOAT_TIPO, yytext()); }
"bool"      { return token(sym.BOOL, yytext()); }
"char"      { return token(sym.CHAR_TIPO, yytext()); }
"string"    { return token(sym.STRING_TIPO, yytext()); }
"true"      { return token(sym.TRUE, yytext()); }
"false"     { return token(sym.FALSE, yytext()); }

/* 3. Delimitadores */
"»"         { return token(sym.FIN_EXPR, yytext()); }
"є"         { return token(sym.PAREN_IZQ, yytext()); }
"э"         { return token(sym.PAREN_DER, yytext()); }
"¿"         { return token(sym.BLOQUE_IZQ, yytext()); }
"?"         { return token(sym.BLOQUE_DER, yytext()); }
"ʃ"         { return token(sym.CORCHETE_IZQ, yytext()); }
"ʅ"         { return token(sym.CORCHETE_DER, yytext()); }
","         { return token(sym.COMA, yytext()); }

/* 4. Asignación */
"Ͱ"         { return token(sym.ASIG, yytext()); }

/* 5. Aritméticos */
"++"        { return token(sym.INC, yytext()); }
"--"        { return token(sym.DEC, yytext()); }
"//"        { return token(sym.DIV_ENTERA, yytext()); }
"+"         { return token(sym.SUMA, yytext()); }
"-"         { return token(sym.RESTA, yytext()); }
"*"         { return token(sym.MULT, yytext()); }
"/"         { return token(sym.DIV, yytext()); }

/* 6. Relacionales (símbolos supuestos: el Anexo no los define) */
"<="        { return token(sym.MENOR_IGUAL, yytext()); }
">="        { return token(sym.MAYOR_IGUAL, yytext()); }
"=="        { return token(sym.IGUAL, yytext()); }
"!="        { return token(sym.DIFERENTE, yytext()); }
"<"         { return token(sym.MENOR, yytext()); }
">"         { return token(sym.MAYOR, yytext()); }

/* 7. Lógicos */
"λ"         { return token(sym.AND, yytext()); }
"θ"         { return token(sym.OR, yytext()); }
"Σ"         { return token(sym.NOT, yytext()); }

/* 8. Literales */
/* El valor del token es el lexema original; la conversión a número queda para la fase sintáctica. */
{FLOTANTE}  { return token(sym.FLOTANTE, yytext()); }
{ENTERO}    {
              try {
                  Integer.parseInt(yytext());   /* solo valida que quepa en un int */
                  return token(sym.ENTERO, yytext());
              } catch (NumberFormatException e) {
                  reportarError(yytext());
                  yybegin(PANICO);
              }
            }
{CHAR_LIT}   { return token(sym.CHAR_LIT, yytext()); }
{STRING_LIT} { return token(sym.STRING_LIT, yytext()); }

/* 9. Identificadores */
{ID}        { return token(sym.ID, yytext()); }

/* 10. Cualquier otro carácter: error y modo pánico */
[^]         { reportarError(yytext()); yybegin(PANICO); }

<PANICO> {
  [^\r\n]+      { /* descartar el resto de la línea */ }
  \r\n|\r|\n    { yybegin(YYINITIAL); }
}
