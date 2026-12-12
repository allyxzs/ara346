// birkhoff.d — teorema de representação de Birkhoff.
//
// Todo reticulado distributivo finito é isomorfo ao reticulado dos
// ideais de ordem (conjuntos inferiores) do poset dos seus
// join-irredutíveis. Aqui verificamos a bijeção ideal ↦ join dos
// seus elementos num exemplo concreto.
module ara346.birkhoff;

import ara346.ordem;

struct ResultadoBirkhoff
{
    size_t[] joinIrredutiveis; // índices no reticulado
    uint[] ideais;             // máscaras sobre os join-irredutíveis
    size_t[] imagem;           // join de cada ideal (índice no reticulado)
    bool bijecao;
}

ResultadoBirkhoff verificarBirkhoff(Poset p)
{
    ResultadoBirkhoff r;
    r.joinIrredutiveis = p.joinIrredutiveis();
    auto k = r.joinIrredutiveis.length;
    foreach (mascara; 0 .. (1u << k))
    {
        // ideal: se x está e y <= x (y join-irredutível), y está
        bool ok = true;
        foreach (a; 0 .. k)
            foreach (b; 0 .. k)
                if ((mascara & (1u << a))
                        && p.le[r.joinIrredutiveis[b]][r.joinIrredutiveis[a]]
                        && !(mascara & (1u << b)))
                    ok = false;
        if (!ok) continue;
        r.ideais ~= mascara;
        // join dos elementos do ideal (join vazio = mínimo)
        long atual = -1;
        foreach (a; 0 .. k)
            if (mascara & (1u << a))
                atual = atual < 0 ? cast(long) r.joinIrredutiveis[a]
                    : p.join(cast(size_t) atual, r.joinIrredutiveis[a]);
        if (atual < 0)
        {
            // mínimo do reticulado: elemento <= todos
            foreach (i; 0 .. p.n)
            {
                bool ehMin = true;
                foreach (j; 0 .. p.n)
                    if (!p.le[i][j]) ehMin = false;
                if (ehMin) atual = cast(long) i;
            }
        }
        r.imagem ~= cast(size_t) atual;
    }
    // bijeção: tantos ideais quanto elementos, imagens distintas
    r.bijecao = r.ideais.length == p.n;
    foreach (i; 0 .. r.imagem.length)
        foreach (j; 0 .. r.imagem.length)
            if (i != j && r.imagem[i] == r.imagem[j])
                r.bijecao = false;
    return r;
}
