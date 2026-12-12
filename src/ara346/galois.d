// galois.d — conexão de Galois via análise formal de conceitos.
//
// Objetos e atributos com uma relação de incidência. Os operadores
// de derivação A' = {atributos comuns a todos os objetos de A} e
// B' = {objetos que têm todos os atributos de B} formam uma conexão
// de Galois: A ⊆ B' ⟺ B ⊆ A'. Um conceito formal é um par (A, B)
// com A' = B e B' = A; os fechos A'' são as extensões dos conceitos.
module ara346.galois;

import std.algorithm : canFind;

struct Contexto
{
    string[] objetos;
    string[] atributos;
    bool[][] tem; // tem[o][a]

    /// Atributos comuns a todos os objetos do conjunto (máscara).
    uint derivaObjetos(uint mascaraObjetos) const
    {
        uint r = (1u << atributos.length) - 1;
        foreach (o; 0 .. objetos.length)
            if (mascaraObjetos & (1u << o))
                foreach (a; 0 .. atributos.length)
                    if (!tem[o][a])
                        r &= ~(1u << a);
        return r;
    }

    /// Objetos que têm todos os atributos do conjunto (máscara).
    uint derivaAtributos(uint mascaraAtributos) const
    {
        uint r = 0;
        foreach (o; 0 .. objetos.length)
        {
            bool ok = true;
            foreach (a; 0 .. atributos.length)
                if ((mascaraAtributos & (1u << a)) && !tem[o][a])
                    ok = false;
            if (ok) r |= (1u << o);
        }
        return r;
    }

    /// Fecho de Galois A'' (extensivo, monótono, idempotente).
    uint fecho(uint mascaraObjetos) const
    {
        return derivaAtributos(derivaObjetos(mascaraObjetos));
    }

    /// Todos os conceitos formais (extensão, intensão).
    uint[2][] conceitos() const
    {
        uint[2][] r;
        foreach (mascara; 0 .. (1u << objetos.length))
            if (fecho(mascara) == mascara)
                r ~= [mascara, derivaObjetos(mascara)];
        return r;
    }
}

/// Exemplo: números de 2 a 6 e suas propriedades.
Contexto contextoNumeros()
{
    Contexto c;
    c.objetos = ["2", "3", "4", "5", "6"];
    c.atributos = ["par", "múltiplo de 3", "primo", "composto"];
    //                par  m3   primo composto
    c.tem = [
        [true,  false, true,  false], // 2
        [false, true,  true,  false], // 3
        [true,  false, false, true ], // 4
        [false, false, true,  false], // 5
        [true,  true,  false, true ], // 6
    ];
    return c;
}

string mascaraTexto(string[] nomes, uint mascara)
{
    string s = "{";
    bool primeiro = true;
    foreach (i, nome; nomes)
        if (mascara & (1u << i))
        {
            if (!primeiro) s ~= ", ";
            s ~= nome;
            primeiro = false;
        }
    return s ~ "}";
}
