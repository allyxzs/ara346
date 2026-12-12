// svg.d — grafico.svg gerado à mão, determinístico byte a byte.
//
// Diagrama de Hasse do reticulado booleano B3: 8 subconjuntos de
// {a, b, c} em 4 níveis (0, 1, 2, 3 elementos), arestas de cobertura.
module ara346.svg;

import std.array : join;
import std.conv : to;
import std.format : format;

string gerarGraficoSvg()
{
    // posições (x, y) por máscara 0..7
    double[2][8] pos = [
        [380, 330], // {}
        [190, 255], // {a}
        [380, 255], // {b}
        [285, 180], // {a,b}
        [570, 255], // {c}
        [380, 180], // {a,c}
        [475, 180], // {b,c}
        [380, 105], // {a,b,c}
    ];
    string[8] rotulos = ["{}", "{a}", "{b}", "{a,b}",
                         "{c}", "{a,c}", "{b,c}", "{a,b,c}"];
    string[] linhas;
    linhas ~= `<svg xmlns="http://www.w3.org/2000/svg" width="760" height="400" viewBox="0 0 760 400">`;
    linhas ~= `  <rect width="760" height="400" fill="#0d1117"/>`;
    linhas ~= `  <text x="380" y="40" fill="#e6edf3" font-family="monospace" font-size="22" font-weight="bold" text-anchor="middle">A ordem, desenhada</text>`;
    linhas ~= `  <text x="380" y="66" fill="#8b949e" font-family="monospace" font-size="14" text-anchor="middle">diagrama de Hasse do reticulado booleano B3</text>`;
    foreach (i; 0 .. 8)
        foreach (j; 0 .. 8)
        {
            // cobertura: j = i com um bit a mais
            auto dif = j ^ i;
            if ((i & ~j) == 0 && dif != 0 && (dif & (dif - 1)) == 0)
                linhas ~= format(
                    `  <line x1="%.0f" y1="%.0f" x2="%.0f" y2="%.0f" stroke="#30363d" stroke-width="2"/>`,
                    pos[i][0], pos[i][1], pos[j][0], pos[j][1]);
        }
    foreach (i; 0 .. 8)
    {
        auto cor = (i == 0 || i == 7) ? "#3fb950" : "#58a6ff";
        linhas ~= format(
            `  <circle cx="%.0f" cy="%.0f" r="7" fill="%s"/>`,
            pos[i][0], pos[i][1], cor);
        linhas ~= format(
            `  <text x="%.0f" y="%.0f" fill="#e6edf3" font-family="monospace" font-size="14" text-anchor="middle">%s</text>`,
            pos[i][0], pos[i][1] - 14, rotulos[i]);
    }
    linhas ~= `  <text x="380" y="384" fill="#8b949e" font-family="monospace" font-size="13" text-anchor="middle">ARA 346 — Teoria dos Reticulados e Ordens em D</text>`;
    linhas ~= `</svg>`;
    return linhas.join("\n") ~ "\n";
}
