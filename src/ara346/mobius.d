// mobius.d — função de Möbius de um poset e inversão de Möbius.
//
// μ(x, x) = 1; para x < y, μ(x, y) = -Σ_{x <= z < y} μ(x, z).
// No reticulado de divisores, μ(1, n) é a μ clássica da teoria dos
// números, e a inversão de Möbius recupera φ de Euler de
// n = Σ_{d|n} φ(d):  φ(n) = Σ_{d|n} μ(d) · (n/d).
module ara346.mobius;

import ara346.ordem;

/// Matriz μ do poset (0 fora da ordem).
long[][] matrizMobius(Poset p)
{
    auto mu = new long[][](p.n, p.n);
    // processa por altura crescente do intervalo
    foreach (i; 0 .. p.n)
        mu[i][i] = 1;
    // ordena pares por tamanho do intervalo [i, j]
    size_t[2][] pares;
    foreach (i; 0 .. p.n)
        foreach (j; 0 .. p.n)
            if (p.menorEstrito(i, j))
                pares ~= [i, j];
    import std.algorithm : sort;
    size_t tamanho(size_t[2] par)
    {
        size_t c = 0;
        foreach (k; 0 .. p.n)
            if (p.le[par[0]][k] && p.le[k][par[1]]) c++;
        return c;
    }
    pares.sort!((a, b) => tamanho(a) < tamanho(b));
    foreach (par; pares)
    {
        long soma = 0;
        foreach (k; 0 .. p.n)
            if (k != par[1] && p.le[par[0]][k] && p.le[k][par[1]])
                soma += mu[par[0]][k];
        mu[par[0]][par[1]] = -soma;
    }
    return mu;
}

/// μ clássica: (-1)^k se n é produto de k primos distintos, 0 se
/// algum quadrado divide n. Calculada via reticulado de divisores.
long muClassica(int n)
{
    auto p = divisores(n);
    auto mu = matrizMobius(p);
    return mu[0][p.n - 1];
}

/// φ de Euler por inversão de Möbius: φ(n) = Σ_{d|n} μ(d)·(n/d).
long phiEuler(int n)
{
    long soma = 0;
    foreach (d; 1 .. n + 1)
        if (n % d == 0)
            soma += muClassica(d) * (n / d);
    return soma;
}

/// Inversão geral: se g(y) = Σ_{x<=y} f(x), então
/// f(y) = Σ_{x<=y} μ(x, y)·g(x). Devolve f a partir de g.
long[] inversao(Poset p, long[] g)
{
    auto mu = matrizMobius(p);
    auto f = new long[](p.n);
    foreach (y; 0 .. p.n)
    {
        long soma = 0;
        foreach (x; 0 .. p.n)
            if (p.le[x][y])
                soma += mu[x][y] * g[x];
        f[y] = soma;
    }
    return f;
}
