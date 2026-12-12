// ordem.d — posets e reticulados finitos.
//
// Um poset é dado pelos nomes dos elementos e pela matriz da relação
// <= (le[i][j] significa elemento i <= elemento j). Tudo é calculado
// por força bruta determinística: os exemplos são pequenos e os
// valores são conferíveis à mão.
module ara346.ordem;

import std.algorithm : canFind, count, map, maxElement, sort;
import std.array : array;
import std.conv : to;
import std.range : iota;

struct Poset
{
    string nome;
    string[] elementos;
    bool[][] le;

    size_t n() const { return elementos.length; }
    bool menor(size_t i, size_t j) const { return le[i][j]; }
    bool menorEstrito(size_t i, size_t j) const { return i != j && le[i][j]; }

    /// i é coberto por j (i < j sem nada entre os dois).
    bool cobre(size_t i, size_t j) const
    {
        if (!menorEstrito(i, j)) return false;
        foreach (k; 0 .. n)
            if (k != i && k != j && le[i][k] && le[k][j])
                return false;
        return true;
    }

    /// Pares [i, j] de cobertura (arestas do diagrama de Hasse).
    size_t[2][] coberturas() const
    {
        size_t[2][] pares;
        foreach (i; 0 .. n)
            foreach (j; 0 .. n)
                if (cobre(i, j))
                    pares ~= [i, j];
        return pares;
    }

    size_t[] maximais() const
    {
        size_t[] r;
        foreach (i; 0 .. n)
        {
            bool temMaior = false;
            foreach (j; 0 .. n)
                if (menorEstrito(i, j)) temMaior = true;
            if (!temMaior) r ~= i;
        }
        return r;
    }

    size_t[] minimais() const
    {
        size_t[] r;
        foreach (i; 0 .. n)
        {
            bool temMenor = false;
            foreach (j; 0 .. n)
                if (menorEstrito(j, i)) temMenor = true;
            if (!temMenor) r ~= i;
        }
        return r;
    }

    /// Altura: tamanho da maior cadeia (programação dinâmica).
    size_t altura() const
    {
        auto dp = new size_t[](n);
        size_t melhor = 0;
        foreach (j; 0 .. n)
        {
            dp[j] = 1;
            foreach (i; 0 .. n)
                if (menorEstrito(i, j) && dp[i] + 1 > dp[j])
                    dp[j] = dp[i] + 1;
            if (dp[j] > melhor) melhor = dp[j];
        }
        return melhor;
    }

    /// Largura: tamanho da maior anticadeia (força bruta, n pequeno).
    size_t largura() const
    {
        size_t melhor = 0;
        foreach (mascara; 0 .. (1u << n))
        {
            size_t[] sel;
            foreach (i; 0 .. n)
                if (mascara & (1u << i)) sel ~= i;
            if (sel.length <= melhor) continue;
            bool ok = true;
            foreach (a; sel)
                foreach (b; sel)
                    if (a != b && le[a][b]) ok = false;
            if (ok) melhor = sel.length;
        }
        return melhor;
    }

    /// Decomposição mínima em cadeias (Dilworth) via emparelhamento
    /// máximo no grafo bipartido i_esq -> j_dir quando i < j.
    /// Número de cadeias = n - |emparelhamento máximo|.
    size_t[][] decomposicaoDilworth() const
    {
        auto parDir = new long[](n); // para cada j, quem o precede
        parDir[] = -1;
        bool tenta(size_t i, bool[] visto)
        {
            foreach (j; 0 .. n)
            {
                if (!menorEstrito(i, j) || visto[j]) continue;
                visto[j] = true;
                if (parDir[j] < 0 || tenta(cast(size_t) parDir[j], visto))
                {
                    parDir[j] = cast(long) i;
                    return true;
                }
            }
            return false;
        }
        foreach (i; 0 .. n)
            tenta(i, new bool[](n));
        auto sucessor = new long[](n);
        sucessor[] = -1;
        auto temAntecessor = new bool[](n);
        foreach (j; 0 .. n)
            if (parDir[j] >= 0)
            {
                sucessor[parDir[j]] = cast(long) j;
                temAntecessor[j] = true;
            }
        size_t[][] cadeias;
        foreach (i; 0 .. n)
            if (!temAntecessor[i])
            {
                size_t[] cadeia;
                long atual = cast(long) i;
                while (atual >= 0)
                {
                    cadeia ~= cast(size_t) atual;
                    atual = sucessor[atual];
                }
                cadeias ~= cadeia;
            }
        return cadeias;
    }

    /// Meet (ínfimo) de i e j, ou -1 se não existir.
    long meet(size_t i, size_t j) const
    {
        long melhor = -1;
        foreach (k; 0 .. n)
            if (le[k][i] && le[k][j])
            {
                bool maior = true;
                foreach (m; 0 .. n)
                    if (le[m][i] && le[m][j] && !le[m][k])
                        maior = false;
                if (maior) melhor = cast(long) k;
            }
        return melhor;
    }

    /// Join (supremo) de i e j, ou -1 se não existir.
    long join(size_t i, size_t j) const
    {
        long melhor = -1;
        foreach (k; 0 .. n)
            if (le[i][k] && le[j][k])
            {
                bool menor = true;
                foreach (m; 0 .. n)
                    if (le[i][m] && le[j][m] && !le[k][m])
                        menor = false;
                if (menor) melhor = cast(long) k;
            }
        return melhor;
    }

    bool ehReticulado() const
    {
        foreach (i; 0 .. n)
            foreach (j; 0 .. n)
                if (meet(i, j) < 0 || join(i, j) < 0)
                    return false;
        return true;
    }

    /// x ∧ (y ∨ z) = (x ∧ y) ∨ (x ∧ z) para todos x, y, z.
    bool ehDistributivo() const
    {
        if (!ehReticulado()) return false;
        foreach (x; 0 .. n)
            foreach (y; 0 .. n)
                foreach (z; 0 .. n)
                {
                    auto esq = meet(x, cast(size_t) join(y, z));
                    auto dir = join(cast(size_t) meet(x, y),
                                    cast(size_t) meet(x, z));
                    if (esq != dir) return false;
                }
        return true;
    }

    /// x <= z implica x ∨ (y ∧ z) = (x ∨ y) ∧ z.
    bool ehModular() const
    {
        if (!ehReticulado()) return false;
        foreach (x; 0 .. n)
            foreach (y; 0 .. n)
                foreach (z; 0 .. n)
                    if (le[x][z])
                    {
                        auto esq = join(x, cast(size_t) meet(y, z));
                        auto dir = meet(cast(size_t) join(x, y), z);
                        if (esq != dir) return false;
                    }
        return true;
    }

    /// Join-irredutíveis: cobrem exatamente um elemento.
    size_t[] joinIrredutiveis() const
    {
        size_t[] r;
        foreach (j; 0 .. n)
        {
            size_t cobertos = 0;
            foreach (i; 0 .. n)
                if (cobre(i, j)) cobertos++;
            if (cobertos == 1) r ~= j;
        }
        return r;
    }
}

private Poset montar(string nome, string[] elementos,
                     bool delegate(size_t, size_t) rel)
{
    Poset p;
    p.nome = nome;
    p.elementos = elementos;
    p.le = new bool[][](elementos.length, elementos.length);
    foreach (i; 0 .. elementos.length)
        foreach (j; 0 .. elementos.length)
            p.le[i][j] = rel(i, j);
    return p;
}

/// Divisores de n ordenados por divisibilidade.
Poset divisores(int n)
{
    int[] ds;
    foreach (d; 1 .. n + 1)
        if (n % d == 0) ds ~= d;
    return montar("divisores de " ~ to!string(n),
        ds.map!(d => to!string(d)).array,
        (i, j) => ds[j] % ds[i] == 0);
}

/// Reticulado booleano B_k: subconjuntos de {a, b, c, ...} por inclusão.
Poset booleano(int k)
{
    string[] nomes;
    foreach (mascara; 0 .. (1 << k))
    {
        string s = "{";
        bool primeiro = true;
        foreach (i; 0 .. k)
            if (mascara & (1 << i))
            {
                if (!primeiro) s ~= ",";
                s ~= cast(char)('a' + i);
                primeiro = false;
            }
        nomes ~= s ~ "}";
    }
    return montar("booleano B" ~ to!string(k), nomes,
        (i, j) => (i & ~j) == 0);
}

/// Cadeia 0 < 1 < ... < n-1.
Poset cadeia(int n)
{
    return montar("cadeia C" ~ to!string(n),
        iota(n).map!(i => to!string(i)).array,
        (i, j) => i <= j);
}

/// Anticadeia: n elementos incomparáveis.
Poset anticadeia(int n)
{
    return montar("anticadeia A" ~ to!string(n),
        iota(n).map!(i => to!string(i)).array,
        (i, j) => i == j);
}

/// M3, o diamante: 0 < a, b, c < 1 (modular, não distributivo).
Poset diamanteM3()
{
    return montar("diamante M3", ["0", "a", "b", "c", "1"],
        (i, j) => i == j || i == 0 || j == 4);
}

/// N5, o pentágono: 0 < a < 1 e 0 < b < c < 1 (nem modular).
Poset pentagonoN5()
{
    // ordem: 0=0, a=1, b=2, c=3, 1=4; 0<a<1, 0<b<c<1
    bool rel(size_t i, size_t j)
    {
        if (i == j || i == 0 || j == 4) return true;
        return i == 2 && j == 3;
    }
    return montar("pentágono N5", ["0", "a", "b", "c", "1"], &rel);
}

/// Partições do conjunto {0, ..., n-1} por refinamento (Π_n).
Poset particoes(int n)
{
    int[][] parts;
    void gera(int pos, int[] atual, int blocos)
    {
        if (pos == n) { parts ~= atual.dup; return; }
        foreach (b; 0 .. blocos + 1)
        {
            atual[pos] = b;
            gera(pos + 1, atual, b == blocos ? blocos + 1 : blocos);
        }
    }
    gera(0, new int[](n), 0);
    string[] nomes;
    foreach (p; parts)
    {
        string s;
        auto maxB = p.maxElement;
        foreach (b; 0 .. maxB + 1)
        {
            if (b) s ~= "|";
            foreach (i, v; p)
                if (v == b) s ~= to!string(i);
        }
        nomes ~= s;
    }
    bool refina(size_t i, size_t j) // i refina j: mesmo bloco em i => em j
    {
        foreach (a; 0 .. n)
            foreach (b; 0 .. n)
                if (parts[i][a] == parts[i][b] && parts[j][a] != parts[j][b])
                    return false;
        return true;
    }
    return montar("partições Π" ~ to!string(n), nomes, &refina);
}

/// Número de Bell B_n (partições de um conjunto de n elementos).
long bell(int n)
{
    auto stirling = new long[][](n + 1, n + 1);
    stirling[0][0] = 1;
    foreach (i; 1 .. n + 1)
        foreach (k; 1 .. i + 1)
            stirling[i][k] = stirling[i - 1][k - 1] + k * stirling[i - 1][k];
    long soma = 0;
    foreach (k; 0 .. n + 1) soma += stirling[n][k];
    return soma;
}

/// Número de Dedekind M(k): anticadeias em B_k (força bruta, k <= 4).
long dedekind(int k)
{
    auto p = booleano(k);
    long total = 0;
    foreach (mascara; 0 .. (1u << p.n))
    {
        bool ok = true;
        foreach (a; 0 .. p.n)
            foreach (b; 0 .. p.n)
                if (a != b && (mascara & (1u << a)) && (mascara & (1u << b))
                        && p.le[a][b])
                    ok = false;
        if (ok) total++;
    }
    return total;
}
