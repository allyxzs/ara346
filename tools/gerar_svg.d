// gerar_svg.d — regenera assets/grafico.svg a partir do código.
// Rode com `make grafico`; o CI regenera e confere com git diff.
module gerar_svg;

import std.file : write;
import std.stdio : writeln;

import ara346.svg : gerarGraficoSvg;

int main()
{
    write("assets/grafico.svg", gerarGraficoSvg());
    writeln("assets/grafico.svg regenerado.");
    return 0;
}
