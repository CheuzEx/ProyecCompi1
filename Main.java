import java.io.*;
import java.lang.reflect.Field;
import java.util.HashSet;
import java.util.Set;
import java_cup.runtime.Symbol;

/*
 * Objetivo: programa principal. Lee un archivo fuente, escribe en un archivo de
 *           salida cada token (tipo, lexema, línea, columna) y los errores léxicos.
 * Entradas: args[0] = archivo fuente, args[1] = archivo de salida.
 * Salidas: archivo de salida con una línea por token o error; por consola,
 *          los tipos de token definidos en sym que no aparecieron en la prueba.
 * Restricciones: el fuente y la salida se leen y escriben en UTF-8.
 */
public class Main {

    public static void main(String[] args) throws Exception {
        if (args.length < 2) {
            System.out.println("Uso: java Main <fuente> <salida>");
            return;
        }
        Set<String> vistos = new HashSet<>();
        try (Reader in = new InputStreamReader(new FileInputStream(args[0]), "UTF-8");
             PrintWriter out = new PrintWriter(new OutputStreamWriter(
                     new FileOutputStream(args[1]), "UTF-8"))) {
            Lexer lexer = new Lexer(in);
            int escritos = 0;
            Symbol s;
            do {
                s = lexer.next_token();
                // Los errores que ocurrieron antes de este token se escriben primero
                while (escritos < lexer.errores.size()) {
                    out.println(lexer.errores.get(escritos++));
                }
                if (s.sym != sym.EOF) {
                    String tipo = nombre(s.sym);
                    vistos.add(tipo);
                    out.printf("%s\t%s\t%d\t%d%n", tipo, s.value, s.left, s.right);
                }
            } while (s.sym != sym.EOF);
        }
        // Comprobación para la prueba: tipos de token que el ejemplo no cubrió
        for (Field f : sym.class.getFields()) {
            String n = f.getName();
            if (f.getType() == int.class && !vistos.contains(n)
                    && !n.equals("EOF") && !n.equals("error")) {
                System.out.println("Tipo sin probar: " + n);
            }
        }
    }

    /*
     * Objetivo: obtener el nombre de un tipo de token a partir de su número.
     * Entradas: tipo (constante de sym).
     * Salidas: nombre de la constante, o "DESCONOCIDO".
     * Restricciones: busca por reflexión en la clase sym generada por CUP.
     */
    static String nombre(int tipo) throws Exception {
        for (Field f : sym.class.getFields()) {
            if (f.getType() == int.class && f.getInt(null) == tipo) {
                return f.getName();
            }
        }
        return "DESCONOCIDO";
    }
}
