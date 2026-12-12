// json.d — JSON montado à mão (sem dependências).
module ara346.json;

import std.array : join;
import std.conv : to;

string escapar(string s)
{
    string r;
    foreach (char c; s)
    {
        if (c == '"') r ~= `\"`;
        else if (c == '\\') r ~= `\\`;
        else if (c == '\n') r ~= `\n`;
        else r ~= c;
    }
    return r;
}

string texto(string s) { return `"` ~ escapar(s) ~ `"`; }
string numero(long v) { return to!string(v); }
string logico(bool b) { return b ? "true" : "false"; }
string lista(string[] itens) { return "[" ~ itens.join(", ") ~ "]"; }

string objeto(string[2][] pares)
{
    string[] partes;
    foreach (par; pares)
        partes ~= texto(par[0]) ~ ": " ~ par[1];
    return "{" ~ partes.join(", ") ~ "}";
}
