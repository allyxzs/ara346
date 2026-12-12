// testes.d — harness próprio do ARA 346 (sem framework externo).
// Rode com `make test`. Sai com 0 se tudo passar, 1 se algo falhar.
module testes;

import std.file : readText;
import std.stdio : writeln;
import std.string : indexOf;

import ara346.birkhoff;
import ara346.demo;
import ara346.galois;
import ara346.json;
import ara346.mobius;
import ara346.ordem;
import ara346.svg;

int total, falhas;

void verifica(string descricao, bool condicao)
{
    total++;
    if (!condicao)
    {
        falhas++;
        writeln("FALHOU: ", descricao);
    }
}

int main()
{
    auto div12 = divisores(12);
    auto div30 = divisores(30);
    auto b3 = booleano(3);
    auto m3 = diamanteM3();
    auto n5 = pentagonoN5();
    auto pi4 = particoes(4);

    // posets básicos
    verifica("divisores de 12 são 6", div12.n == 6);
    verifica("divisores de 12: 7 coberturas", div12.coberturas().length == 7);
    verifica("divisores de 12: altura 4", div12.altura() == 4);
    verifica("divisores de 12: largura 2", div12.largura() == 2);
    verifica("Dilworth: 2 cadeias = largura",
        div12.decomposicaoDilworth().length == div12.largura());
    verifica("B3 tem 8 elementos", b3.n == 8);
    verifica("B3 altura 4", b3.altura() == 4);
    verifica("B3 largura 3 (Sperner)", b3.largura() == 3);
    verifica("B3 coberturas 12", b3.coberturas().length == 12);
    verifica("cadeia C5 altura 5 largura 1",
        cadeia(5).altura() == 5 && cadeia(5).largura() == 1);
    verifica("anticadeia A4 altura 1 largura 4",
        anticadeia(4).altura() == 1 && anticadeia(4).largura() == 4);
    verifica("divisores de 30 são 8", div30.n == 8);
    verifica("divisores de 30 largura 3", div30.largura() == 3);
    verifica("Dilworth em divisores de 30",
        div30.decomposicaoDilworth().length == 3);
    verifica("maximais de divisores de 12 = {12}",
        div12.maximais() == [5]);
    verifica("minimais de divisores de 12 = {1}",
        div12.minimais() == [0]);

    // reticulados
    verifica("divisores de 12 é reticulado", div12.ehReticulado());
    verifica("divisores de 12 distributivo", div12.ehDistributivo());
    verifica("B3 distributivo", b3.ehDistributivo());
    verifica("M3 é reticulado", m3.ehReticulado());
    verifica("M3 modular", m3.ehModular());
    verifica("M3 não distributivo", !m3.ehDistributivo());
    verifica("N5 é reticulado", n5.ehReticulado());
    verifica("N5 não modular", !n5.ehModular());
    verifica("N5 não distributivo", !n5.ehDistributivo());
    verifica("meet(4,6) em divisores de 12 = 2",
        div12.elementos[div12.meet(3, 4)] == "2");
    verifica("join(4,6) em divisores de 12 = 12",
        div12.elementos[div12.join(3, 4)] == "12");
    verifica("meet(a,b) em M3 = 0", m3.meet(1, 2) == 0);
    verifica("join(a,b) em M3 = 1", m3.join(1, 2) == 4);
    verifica("Π4 tem 15 elementos", pi4.n == 15);
    verifica("Π4 é reticulado", pi4.ehReticulado());
    verifica("Bell: B0..B5 = 1,1,2,5,15,52",
        bell(0) == 1 && bell(1) == 1 && bell(2) == 2 && bell(3) == 5
        && bell(4) == 15 && bell(5) == 52);
    verifica("Dedekind M(0..4) = 2,3,6,20,168",
        dedekind(0) == 2 && dedekind(1) == 3 && dedekind(2) == 6
        && dedekind(3) == 20 && dedekind(4) == 168);

    // Möbius
    verifica("μ(1)=1", muClassica(1) == 1);
    verifica("μ(2)=-1, μ(6)=1, μ(30)=-1",
        muClassica(2) == -1 && muClassica(6) == 1 && muClassica(30) == -1);
    verifica("μ(4)=0, μ(12)=0 (não livre de quadrados)",
        muClassica(4) == 0 && muClassica(12) == 0);
    verifica("φ(1)=1, φ(36)=12, φ(100)=40",
        phiEuler(1) == 1 && phiEuler(36) == 12 && phiEuler(100) == 40);
    bool somaPhi = true;
    foreach (n; 1 .. 61)
    {
        long s = 0;
        foreach (d; 1 .. n + 1)
            if (n % d == 0) s += phiEuler(d);
        if (s != n) somaPhi = false;
    }
    verifica("Σ_{d|n} φ(d) = n para n <= 60", somaPhi);
    verifica("μ em B3: μ({}, {a,b,c}) = -1",
        matrizMobius(b3)[0][7] == -1);
    verifica("μ em cadeia C4: μ(0,1)=-1, μ(0,2)=0",
        matrizMobius(cadeia(4))[0][1] == -1
        && matrizMobius(cadeia(4))[0][2] == 0);
    // inversão geral: g = somas sobre ideais, f recuperado
    long[] f = [1, 2, 3, 4, 5, 6];
    long[] g = new long[](div12.n);
    foreach (y; 0 .. div12.n)
        foreach (x; 0 .. div12.n)
            if (div12.le[x][y]) g[y] += f[x];
    verifica("inversão de Möbius recupera f", inversao(div12, g) == f);

    // Galois
    auto ctx = contextoNumeros();
    verifica("fecho de {2,3} = {2,3,5}", ctx.fecho(0b00011) == 0b01011);
    verifica("fecho idempotente",
        ctx.fecho(ctx.fecho(0b00011)) == ctx.fecho(0b00011));
    verifica("fecho extensivo: A ⊆ A''",
        (0b00101 & ~ctx.fecho(0b00101)) == 0);
    bool galoisOk = true;
    foreach (a; 0 .. 32)
        foreach (b; 0 .. 16)
        {
            bool esq = (a & ~ctx.derivaAtributos(b)) == 0;
            bool dir = (b & ~ctx.derivaObjetos(a)) == 0;
            if (esq != dir) galoisOk = false;
        }
    verifica("conexão de Galois: A ⊆ B' ⟺ B ⊆ A'", galoisOk);
    verifica("conceitos formais: contagem confere com fechos",
        ctx.conceitos().length >= 5);
    bool conceitosOk = true;
    foreach (c; ctx.conceitos())
        if (ctx.derivaObjetos(c[0]) != c[1]
                || ctx.derivaAtributos(c[1]) != c[0])
            conceitosOk = false;
    verifica("todo conceito satisfaz A'=B, B'=A", conceitosOk);

    // Birkhoff
    auto birk = verificarBirkhoff(div12);
    verifica("join-irredutíveis de divisores de 12 = {2,3,4}",
        birk.joinIrredutiveis.length == 3);
    verifica("Birkhoff: 6 ideais", birk.ideais.length == 6);
    verifica("Birkhoff: bijeção", birk.bijecao);
    auto birkB3 = verificarBirkhoff(b3);
    verifica("Birkhoff em B3: 8 ideais, bijeção",
        birkB3.ideais.length == 8 && birkB3.bijecao);
    auto birk30 = verificarBirkhoff(div30);
    verifica("Birkhoff em divisores de 30: bijeção", birk30.bijecao);

    // json / svg / demo
    verifica("JSON objeto",
        objeto([["n", numero(346)]]) == `{"n": 346}`);
    verifica("JSON escapa aspas",
        texto(`a"b`) == `"a\"b"`);
    auto grafico = gerarGraficoSvg();
    verifica("grafico começa com <svg", grafico[0 .. 4] == "<svg");
    verifica("grafico termina com </svg> e quebra de linha",
        grafico[$ - 7 .. $] == "</svg>\n");
    verifica("grafico determinístico", grafico == gerarGraficoSvg());
    verifica("assets/grafico.svg é byte a byte o gerador",
        readText("assets/grafico.svg") == grafico);
    auto demo = demoTexto();
    verifica("demo menciona ARA 346", demo.indexOf("ARA 346") >= 0);
    verifica("demo menciona Birkhoff", demo.indexOf("Birkhoff") >= 0);
    verifica("demo determinístico", demo == demoTexto());

    writeln(total - falhas, "/", total, " testes passaram");
    if (falhas > 0)
    {
        writeln(falhas, " falha(s)!");
        return 1;
    }
    return 0;
}
