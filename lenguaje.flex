import java_cup.runtime.Symbol;

%%

%class Lexer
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
     * Objetivo: crear un Symbol sin lexema (palabras reservadas, operadores y símbolos).
     * Entradas: tipo (constante de sym).
     * Salidas: Symbol (left = línea, right = columna, ambas desde 1; value = null).
     * Restricciones: el lexema se puede consultar con yytext() justo después del token.
     */
    private Symbol token(int tipo) {
        return new Symbol(tipo, yyline + 1, yycolumn + 1);
    }

    /*
     * Objetivo: reportar un error léxico.
     * Entradas: tipo de error y texto que lo provocó.
     * Salidas: agrega el mensaje a la lista errores y lo imprime en System.err.
     * Restricciones: no tiene.
     */
    private void reportarError(String tipo, String lexema) {
        String mensaje = "Error léxico en línea " + (yyline + 1)
            + ", columna " + (yycolumn + 1)
            + ": " + tipo + " '" + lexema + "'";
        errores.add(mensaje);
        System.err.println(mensaje);
    }
%}

/*
 * Macros
 * Objetivo: definir los patrones de identificadores, literales, comentarios y espacios.
 * Entradas: caracteres del archivo fuente.  Salidas: patrones usados por las reglas.
 * Restricciones: cadenas y caracteres no pueden ocupar varias líneas.
 */
ID            = [a-zA-Z_][a-zA-Z0-9_]*
ENTERO        = [0-9]+
FLOTANTE      = [0-9]+ "." [0-9]+
CHAR_LIT      = \' [^\'\r\n] \'
STRING_LIT    = \" [^\"\r\n]* \"
COMENT_LINEA  = "|" [^\r\n]*
COMENT_MULTI  = "¡" [^!]* "!"
ESPACIO       = [ \t\r\n]+
/* Formas erróneas */
ID_DIGITO     = [0-9]+ ("." [0-9]+)? [a-zA-Z_] [a-zA-Z0-9_]*
NUM_MAL       = [0-9]+ "." | "." [0-9]+ | [0-9]+ "." [0-9]* ("." [0-9]*)+
CHAR_MAL      = \' [^\'\r\n]* \'?
STRING_MAL    = \" [^\"\r\n]*

%%

/*
 * 1.
 * Objetivo: ignorar comentarios y espacios (inciso s).
 * Entradas: texto del fuente.
 * Salidas: ningún token.
 * Restricciones: el comentario múltiple termina en el primer "!".
 */
{COMENT_LINEA}  { /* ignorar */ }
{COMENT_MULTI}  { /* ignorar */ }
{ESPACIO}       { /* ignorar */ }

/*
 * 2.
 * Objetivo: reconocer palabras reservadas, tipos y booleanos.
 * Entradas: lexema.
 * Salidas: Symbol con el tipo correspondiente.
 * Restricciones: van antes de ID; las no definidas en el Anexo son las estándar de C/Java.
 */
"glob"      { return token(sym.GLOB); }
"loc"       { return token(sym.LOC); }
"gift"      { return token(sym.GIFT); }
"navidad"   { return token(sym.NAVIDAD); }
"coal"      { return token(sym.COAL); }
"if"        { return token(sym.IF); }
"elif"      { return token(sym.ELIF); }
"else"      { return token(sym.ELSE); }
"loop"      { return token(sym.LOOP); }
"exit"      { return token(sym.EXIT); }
"when"      { return token(sym.WHEN); }
"end"       { return token(sym.END); }
"switch"    { return token(sym.SWITCH); }
"return"    { return token(sym.RETURN); }
"break"     { return token(sym.BREAK); }
"case"      { return token(sym.CASE); }
"default"   { return token(sym.DEFAULT); }
"show"      { return token(sym.SHOW); }
"get"       { return token(sym.GET); }
"pot"       { return token(sym.POT); }
"mod"       { return token(sym.MOD); }
/* Tipos y booleanos: boolean y string se escriben así en el Anexo; el resto sigue C/Java */
"int"       { return token(sym.INT); }
"float"     { return token(sym.FLOAT_TIPO); }
"boolean"   { return token(sym.BOOLEAN); }
"char"      { return token(sym.CHAR_TIPO); }
"string"    { return token(sym.STRING_TIPO); }
"true"      { return token(sym.TRUE); }
"false"     { return token(sym.FALSE); }

/*
 * 3.
 * Objetivo: reconocer los delimitadores.
 * Entradas: lexema.
 * Salidas: Symbol con el tipo correspondiente.
 * Restricciones: símbolos del Anexo I.
 */
"»"         { return token(sym.FIN_EXPR); }
"є"         { return token(sym.PAREN_IZQ); }
"э"         { return token(sym.PAREN_DER); }
"¿"         { return token(sym.BLOQUE_IZQ); }
"?"         { return token(sym.BLOQUE_DER); }
"ʃ"         { return token(sym.CORCHETE_IZQ); }
"ʅ"         { return token(sym.CORCHETE_DER); }
","         { return token(sym.COMA); }

/*
 * 4.
 * Objetivo: reconocer la asignación.
 * Entradas: lexema.
 * Salidas: Symbol con el tipo correspondiente.
 * Restricciones: solo el símbolo del inciso e.ii.
 */
"Ͱ"         { return token(sym.ASIG); }

/*
 * 5.
 * Objetivo: reconocer operadores aritméticos.
 * Entradas: lexema.
 * Salidas: Symbol con el tipo correspondiente.
 * Restricciones: gana la coincidencia más larga.
 */
"++"        { return token(sym.INC); }
"--"        { return token(sym.DEC); }
"//"        { return token(sym.DIV_ENTERA); }
"+"         { return token(sym.SUMA); }
"-"         { return token(sym.RESTA); }
"*"         { return token(sym.MULT); }
"/"         { return token(sym.DIV); }

/*
 * 6.
 * Objetivo: reconocer operadores relacionales.
 * Entradas: lexema.
 * Salidas: Symbol con el tipo correspondiente.
 * Restricciones: el Anexo no define los símbolos; se usan los estándar de C/Java.
 */
"<="        { return token(sym.MENOR_IGUAL); }
">="        { return token(sym.MAYOR_IGUAL); }
"=="        { return token(sym.IGUAL); }
"!="        { return token(sym.DIFERENTE); }
"<"         { return token(sym.MENOR); }
">"         { return token(sym.MAYOR); }

/*
 * 7.
 * Objetivo: reconocer operadores lógicos.
 * Entradas: lexema.
 * Salidas: Symbol con el tipo correspondiente.
 * Restricciones: símbolos del inciso k.
 */
"λ"         { return token(sym.AND); }
"θ"         { return token(sym.OR); }
"Σ"         { return token(sym.NOT); }

/*
 * 8.
 * Objetivo: reconocer literales.
 * Entradas: lexema.
 * Salidas: Symbol con el lexema original.
 * Restricciones: el signo negativo es un token aparte.
 */
{FLOTANTE}   { return token(sym.FLOTANTE, yytext()); }
{ENTERO}     { return token(sym.ENTERO, yytext()); }
{CHAR_LIT}   { return token(sym.CHAR_LIT, yytext()); }
{STRING_LIT} { return token(sym.STRING_LIT, yytext()); }

/*
 * 9.
 * Objetivo: reconocer identificadores.
 * Entradas: lexema.
 * Salidas: Symbol con el tipo correspondiente.
 * Restricciones: no puede iniciar con dígito.
 */
{ID}        { return token(sym.ID, yytext()); }

/*
 * 10. Errores léxicos
 * Objetivo: manejar, reportar y continuar (modo pánico).
 * Entradas: lexema mal formado o carácter no reconocido.
 * Salidas: error registrado y resto de la línea descartado.
 * Restricciones: van al final; [^] debe ser la última.
 */
{ID_DIGITO}   { reportarError("identificador que empieza con dígito", yytext()); yybegin(PANICO); }
{NUM_MAL}     { reportarError("número mal formado", yytext()); yybegin(PANICO); }
{CHAR_MAL}    { reportarError("carácter mal formado o sin cerrar", yytext()); yybegin(PANICO); }
{STRING_MAL}  { reportarError("cadena sin cerrar", yytext()); yybegin(PANICO); }
"¡"           { reportarError("comentario sin cerrar", yytext()); yybegin(PANICO); }
[^]           { reportarError("carácter inválido", yytext()); yybegin(PANICO); }

<PANICO> {
  [^\r\n]+      { /* descartar el resto de la línea */ }
  \r\n|\r|\n    { yybegin(YYINITIAL); }
}
