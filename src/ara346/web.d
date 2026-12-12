// web.d — servidor HTTP próprio via std.socket, só 127.0.0.1.
module ara346.web;

import std.array : join, split;
import std.conv : to;
import std.socket;
import std.stdio : writeln;
import std.string : indexOf, startsWith;

import ara346.birkhoff;
import ara346.galois;
import ara346.json;
import ara346.mobius;
import ara346.ordem;
import ara346.svg;

void servir(ushort porta)
{
    auto servidor = new TcpSocket();
    servidor.setOption(SocketOptionLevel.SOCKET, SocketOption.REUSEADDR, true);
    servidor.bind(new InternetAddress("127.0.0.1", porta));
    servidor.listen(16);
    writeln("ARA 346 ouvindo em http://127.0.0.1:", porta, "/ (Ctrl+C para parar)");
    while (true)
    {
        auto cliente = servidor.accept();
        char[8192] buffer;
        auto recebidos = cliente.receive(buffer[]);
        if (recebidos > 0)
            cliente.send(responder(buffer[0 .. recebidos].idup));
        cliente.close();
    }
}

private string responder(string requisicao)
{
    auto linhas = requisicao.split("\n");
    if (linhas.length == 0)
        return erro(400, "Bad Request", "requisição vazia");
    auto partes = linhas[0].split(" ");
    if (partes.length < 2)
        return erro(400, "Bad Request", "requisição malformada");
    if (partes[0] != "GET")
        return erro(405, "Method Not Allowed", "método não permitido");
    return rotear(partes[1]);
}

private string rotear(string caminho)
{
    string rota = caminho;
    string[string] params;
    auto q = caminho.indexOf('?');
    if (q >= 0)
    {
        rota = caminho[0 .. q];
        foreach (par; caminho[q + 1 .. $].split("&"))
        {
            auto eq = par.indexOf('=');
            if (eq >= 0) params[par[0 .. eq]] = par[eq + 1 .. $];
            else if (par.length) params[par] = "";
        }
    }
    switch (rota)
    {
        case "/":
            return resposta(200, "OK", "text/html; charset=utf-8",
                paginaInicial());
        case "/api/hasse":
            return apiHasse(params);
        case "/api/mobius":
            return apiMobius(params);
        case "/api/birkhoff":
            return apiBirkhoff();
        case "/api/grafico.svg":
            return resposta(200, "OK", "image/svg+xml; charset=utf-8",
                gerarGraficoSvg());
        default:
            return erro(404, "Not Found", "rota não encontrada: " ~ rota);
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

private string apiHasse(string[string] params)
{
    auto nome = params.get("exemplo", "");
    Poset p;
    if (!exemploPoset(nome, p))
        return erro(400, "Bad Request",
            "exemplo desconhecido: " ~ nome
            ~ " (use divisores12, divisores30, booleano3, m3, n5, particoes4)");
    string[] elementos, coberturas;
    foreach (e; p.elementos) elementos ~= texto(e);
    foreach (par; p.coberturas())
        coberturas ~= lista([texto(p.elementos[par[0]]),
                             texto(p.elementos[par[1]])]);
    return jsonResposta(objeto([
        ["exemplo", texto(nome)],
        ["elementos", lista(elementos)],
        ["coberturas", lista(coberturas)],
        ["altura", numero(cast(long) p.altura())],
        ["largura", numero(cast(long) p.largura())],
        ["reticulado", logico(p.ehReticulado())],
        ["distributivo", logico(p.ehDistributivo())],
        ["modular", logico(p.ehModular())],
    ]));
}

private string apiMobius(string[string] params)
{
    auto textoN = params.get("n", "");
    int n;
    try n = to!int(textoN);
    catch (Exception)
        return erro(400, "Bad Request", "parâmetro n inválido: " ~ textoN);
    if (n < 1 || n > 10_000)
        return erro(400, "Bad Request", "parâmetro n fora do intervalo");
    return jsonResposta(objeto([
        ["n", numero(n)],
        ["mu", numero(muClassica(n))],
        ["phi", numero(phiEuler(n))],
    ]));
}

private string apiBirkhoff()
{
    auto p = divisores(12);
    auto r = verificarBirkhoff(p);
    string[] jis, ideais;
    foreach (i; r.joinIrredutiveis) jis ~= texto(p.elementos[i]);
    foreach (idx, mascara; r.ideais)
    {
        string[] membros;
        foreach (a; 0 .. r.joinIrredutiveis.length)
            if (mascara & (1u << a))
                membros ~= texto(p.elementos[r.joinIrredutiveis[a]]);
        ideais ~= objeto([
            ["ideal", lista(membros)],
            ["join", texto(p.elementos[r.imagem[idx]])],
        ]);
    }
    return jsonResposta(objeto([
        ["reticulado", texto("divisores de 12")],
        ["join_irredutiveis", lista(jis)],
        ["ideais", lista(ideais)],
        ["bijecao", logico(r.bijecao)],
    ]));
}

private string paginaInicial()
{
    return [
        "<!DOCTYPE html>",
        `<html lang="pt-BR">`,
        `<head><meta charset="utf-8"><title>ARA 346 — Reticulados e Ordens</title></head>`,
        `<body style="background:#0d1117;color:#e6edf3;font-family:monospace;text-align:center">`,
        "<h1>ARA 346 — Teoria dos Reticulados e Ordens em D</h1>",
        `<p><em>"A ordem, desenhada."</em></p>`,
        `<img src="/api/grafico.svg" alt="Diagrama de Hasse de B3" width="760">`,
        "<p>API: /api/hasse?exemplo=divisores12 · /api/mobius?n=30 · /api/birkhoff</p>",
        "</body></html>",
    ].join("\n") ~ "\n";
}

private string jsonResposta(string corpo)
{
    return resposta(200, "OK", "application/json; charset=utf-8", corpo ~ "\n");
}

private string erro(int codigo, string motivo, string mensagem)
{
    return resposta(codigo, motivo, "application/json; charset=utf-8",
        objeto([["erro", texto(mensagem)]]) ~ "\n");
}

private string resposta(int codigo, string motivo, string tipo, string corpo)
{
    return "HTTP/1.1 " ~ to!string(codigo) ~ " " ~ motivo
        ~ "\r\nContent-Type: " ~ tipo
        ~ "\r\nContent-Length: " ~ to!string(corpo.length)
        ~ "\r\nConnection: close\r\n\r\n" ~ corpo;
}
