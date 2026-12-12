// main.d — CLI do ARA 346.
// Linguagem principal: D.
module ara346.main;

import std.array : join;
import std.conv : to;
import std.stdio : stderr, write, writeln;

import ara346.birkhoff;
import ara346.demo;
import ara346.galois;
import ara346.mobius;
import ara346.ordem;
import ara346.web;

int executar(string[] args)
{
    if (args.length < 2) return ajuda();
    switch (args[1])
    {
        case "--version":
            writeln("ARA 346 1.0.0");
            return 0;
        case "demo":
            write(demoTexto());
            return 0;
        case "hasse":
            return comandoHasse(args[2 .. $]);
        case "reticulado":
            return comandoReticulado(args[2 .. $]);
        case "mobius":
            return comandoMobius(args[2 .. $]);
        case "galois":
            return comandoGalois();
        case "birkhoff":
            return comandoBirkhoff();
        case "serve":
            return comandoServe(args[2 .. $]);
        default:
            return ajuda();
    }
}

private bool exemploPoset(string nome, out Poset p)
{
    switch (nome)
    {
        case "divisores12": p = divisores(12); return true;
        case "divisores30": p = divisores(30); return true;
        case "booleano3": p = booleano(3); return true;
        case "m3": p = diamanteM3(); return true;
        case "n5": p = pentagonoN5(); return true;
        case "particoes4": p = particoes(4); return true;
        default: return false;
    }
}

private int comandoHasse(string[] resto)
{
    Poset p;
    if (resto.length != 1 || !exemploPoset(resto[0], p)) return ajuda();
    writeln("Diagrama de Hasse: ", p.nome);
    writeln("  elementos: ", p.elementos.join(", "));
    foreach (par; p.coberturas())
        writeln("  ", p.elementos[par[0]], " ⋖ ", p.elementos[par[1]]);
    writeln("  altura = ", p.altura(), ", largura = ", p.largura());
    string[] maximais, minimais;
    foreach (i; p.maximais()) maximais ~= p.elementos[i];
    foreach (i; p.minimais()) minimais ~= p.elementos[i];
    writeln("  minimais: ", minimais.join(", "),
            " · maximais: ", maximais.join(", "));
    writeln("  Dilworth: decomposição mínima em ",
            p.decomposicaoDilworth().length, " cadeias");
    return 0;
}

private int comandoReticulado(string[] resto)
{
    Poset p;
    if (resto.length != 1 || !exemploPoset(resto[0], p)) return ajuda();
    writeln("Reticulado: ", p.nome);
    writeln("  é reticulado: ", p.ehReticulado() ? "sim" : "não");
    if (p.ehReticulado())
    {
        writeln("  distributivo: ", p.ehDistributivo() ? "sim" : "não");
        writeln("  modular: ", p.ehModular() ? "sim" : "não");
        string[] jis;
        foreach (i; p.joinIrredutiveis()) jis ~= p.elementos[i];
        writeln("  join-irredutíveis: ", jis.join(", "));
    }
    return 0;
}

private int comandoMobius(string[] resto)
{
    if (resto.length != 1) return ajuda();
    int n;
    try n = to!int(resto[0]);
    catch (Exception) return ajuda();
    if (n < 1 || n > 10_000) return ajuda();
    writeln("Möbius e Euler para n = ", n);
    writeln("  μ(", n, ") = ", muClassica(n));
    writeln("  φ(", n, ") = ", phiEuler(n), " (inversão de Möbius)");
    string[] divisoresTexto;
    foreach (d; 1 .. n + 1)
        if (n % d == 0)
            divisoresTexto ~= "φ(" ~ to!string(d) ~ ")="
                ~ to!string(phiEuler(d));
    writeln("  ", divisoresTexto.join(" + "), " = ", n);
    return 0;
}

private int comandoGalois()
{
    auto ctx = contextoNumeros();
    writeln("Conexão de Galois: números 2..6 × propriedades");
    foreach (conceito; ctx.conceitos())
        writeln("  ", mascaraTexto(ctx.objetos, conceito[0]),
                "  ↔  ", mascaraTexto(ctx.atributos, conceito[1]));
    writeln("  total: ", ctx.conceitos().length, " conceitos formais");
    writeln("  fecho de {2, 3} = ",
            mascaraTexto(ctx.objetos, ctx.fecho(0b00011)));
    return 0;
}

private int comandoBirkhoff()
{
    auto p = divisores(12);
    auto r = verificarBirkhoff(p);
    writeln("Representação de Birkhoff: divisores de 12");
    string[] jis;
    foreach (i; r.joinIrredutiveis) jis ~= p.elementos[i];
    writeln("  join-irredutíveis: ", jis.join(", "));
    foreach (idx, mascara; r.ideais)
    {
        string[] membros;
        foreach (a; 0 .. r.joinIrredutiveis.length)
            if (mascara & (1u << a))
                membros ~= p.elementos[r.joinIrredutiveis[a]];
        writeln("  ideal {", membros.join(", "), "} ↦ ",
                p.elementos[r.imagem[idx]]);
    }
    writeln("  bijeção com os ", p.n, " elementos: ",
            r.bijecao ? "sim" : "não");
    return 0;
}

private int comandoServe(string[] resto)
{
    ushort porta = 3460;
    if (resto.length == 2 && resto[0] == "--port")
    {
        try
        {
            auto v = to!int(resto[1]);
            if (v < 1 || v > 65_535) return ajuda();
            porta = cast(ushort) v;
        }
        catch (Exception) return ajuda();
    }
    else if (resto.length != 0)
        return ajuda();
    servir(porta);
    return 0;
}

private int ajuda()
{
    stderr.writeln("ARA 346 — Teoria dos Reticulados e Ordens em D");
    stderr.writeln("Uso: ./bin/ara346 <comando> [argumentos]");
    stderr.writeln("Comandos:");
    stderr.writeln("  --version              mostra a versão");
    stderr.writeln("  demo                   demonstração determinística");
    stderr.writeln("  hasse <exemplo>        diagrama de Hasse (divisores12, divisores30, booleano3, m3, n5, particoes4)");
    stderr.writeln("  reticulado <exemplo>   meet/join, distributivo, modular");
    stderr.writeln("  mobius <n>             μ(n) e φ(n) por inversão");
    stderr.writeln("  galois                 conceitos formais (conexão de Galois)");
    stderr.writeln("  birkhoff               representação de Birkhoff");
    stderr.writeln("  serve [--port 3460]    interface web em 127.0.0.1");
    return 1;
}
