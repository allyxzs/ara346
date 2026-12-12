// demo.d — demonstração determinística do ARA 346.
module ara346.demo;

import std.array : join;
import std.conv : to;

import ara346.birkhoff;
import ara346.galois;
import ara346.mobius;
import ara346.ordem;

private string nomes(Poset p, size_t[] indices)
{
    string[] partes;
    foreach (i; indices) partes ~= p.elementos[i];
    return partes.join(", ");
}

string demoTexto()
{
    auto div12 = divisores(12);
    auto b3 = booleano(3);
    auto m3 = diamanteM3();
    auto n5 = pentagonoN5();
    auto ctx = contextoNumeros();
    auto birk = verificarBirkhoff(div12);

    string[] cadeias;
    foreach (cadeia; div12.decomposicaoDilworth())
        cadeias ~= nomes(div12, cadeia).splitJoin(" < ");

    string[] linhas;
    linhas ~= "ARA 346 — Teoria dos Reticulados e Ordens em D";
    linhas ~= `"A ordem, desenhada."`;
    linhas ~= "";
    linhas ~= "== Posets e diagramas de Hasse ==";
    linhas ~= "  divisores de 12: " ~ div12.elementos.join(", ")
        ~ " (" ~ to!string(div12.coberturas().length) ~ " coberturas)";
    linhas ~= "  altura = " ~ to!string(div12.altura())
        ~ ", largura = " ~ to!string(div12.largura())
        ~ " (anticadeia máxima: 2, 3)";
    linhas ~= "  Dilworth: " ~ to!string(cadeias.length)
        ~ " cadeias bastam: " ~ cadeias.join("  |  ");
    linhas ~= "  B3: 8 subconjuntos, altura " ~ to!string(b3.altura())
        ~ ", largura " ~ to!string(b3.largura())
        ~ " (Sperner: C(3,1) = 3)";
    linhas ~= "";
    linhas ~= "== Reticulados ==";
    linhas ~= "  divisores de 12: distributivo = "
        ~ (div12.ehDistributivo() ? "sim" : "não")
        ~ " (meet = mdc, join = mmc)";
    linhas ~= "  M3 (diamante): modular = " ~ (m3.ehModular() ? "sim" : "não")
        ~ ", distributivo = " ~ (m3.ehDistributivo() ? "sim" : "não");
    linhas ~= "  N5 (pentágono): modular = " ~ (n5.ehModular() ? "sim" : "não")
        ~ ", distributivo = " ~ (n5.ehDistributivo() ? "sim" : "não");
    linhas ~= "  partições Π4: " ~ to!string(particoes(4).n)
        ~ " elementos (Bell B4 = " ~ to!string(bell(4)) ~ ")";
    linhas ~= "  Dedekind M(3) = " ~ to!string(dedekind(3))
        ~ ", M(4) = " ~ to!string(dedekind(4)) ~ " anticadeias";
    linhas ~= "";
    linhas ~= "== Möbius e inversão ==";
    linhas ~= "  μ(30) = " ~ to!string(muClassica(30))
        ~ ", μ(12) = " ~ to!string(muClassica(12))
        ~ ", μ(6) = " ~ to!string(muClassica(6));
    linhas ~= "  φ(36) = " ~ to!string(phiEuler(36))
        ~ " por inversão de Möbius de n = Σ φ(d)";
    linhas ~= "  μ em B3: μ({}, {a,b,c}) = "
        ~ to!string(matrizMobius(b3)[0][7]) ~ " = (-1)^3";
    linhas ~= "";
    linhas ~= "== Galois e Birkhoff ==";
    linhas ~= "  conceitos formais (números 2..6): "
        ~ to!string(ctx.conceitos().length);
    linhas ~= "  fecho de {2, 3} = "
        ~ mascaraTexto(ctx.objetos, ctx.fecho(0b00011))
        ~ " (atributo comum: primo)";
    linhas ~= "  Birkhoff: divisores de 12 ≅ ideais de {"
        ~ nomes(div12, birk.joinIrredutiveis)
        ~ "}: " ~ to!string(birk.ideais.length) ~ " ideais, bijeção = "
        ~ (birk.bijecao ? "sim" : "não");
    return linhas.join("\n") ~ "\n";
}

private string splitJoin(string s, string sep)
{
    import std.array : split;
    return s.split(", ").join(sep);
}
