<p align="center">
  <img src="assets/logo.svg" alt="Logo do ARA 346" width="180">
</p>

<h1 align="center">ARA 346 — Teoria dos Reticulados e Ordens em D</h1>

<p align="center"><em>"A ordem, desenhada."</em></p>

<p align="center">
  <img src="assets/print.png" alt="Terminal executando o demo do ARA 346" width="820">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Animação do demo do ARA 346" width="820">
</p>

Agente de **teoria dos reticulados e ordens** da família ARA, de
**allyxzs**, escrito em **D** com **zero dependências externas** — só a
linguagem e a biblioteca padrão Phobos, com harness de testes próprio.

Uma ordem parcial organiza sem comparar tudo com tudo: alguns elementos
ficam acima, outros abaixo, outros simplesmente incomparáveis. O
**diagrama de Hasse** desenha essa ordem; os **reticulados** são os
posets onde todo par tem ínfimo e supremo — e os teoremas de Dilworth,
Möbius, Galois e Birkhoff mostram quanta estrutura cabe num desenho.

## O que ele calcula

- **Posets e Hasse**: coberturas, minimais/maximais, altura (maior
  cadeia) e largura (maior anticadeia) de divisores, booleano B3, M3,
  N5 e partições Π4 — e a **decomposição de Dilworth** por
  emparelhamento máximo: o mínimo de cadeias que cobrem o poset é a
  largura.
- **Reticulados**: meet/join de todos os pares, teste de
  **distributividade** e **modularidade** — o diamante M3 é modular mas
  não distributivo; o pentágono N5 não é nenhum dos dois (são os dois
  únicos obstáculos, pelo critério de Birkhoff–Dedekind).
- **Partições e contagens**: reticulado Π_n por refinamento, números de
  **Bell** (B4 = 15) e números de **Dedekind** M(k) de anticadeias em
  B_k por força bruta (M(3) = 20, M(4) = 168).
- **Möbius e inversão**: a função μ do poset, a μ clássica via
  reticulado de divisores e **φ de Euler por inversão de Möbius** de
  `n = Σ_{d|n} φ(d)`.
- **Conexão de Galois**: operadores de derivação da análise formal de
  conceitos (números 2..6 × propriedades), fechos e os 9 conceitos
  formais do exemplo.
- **Representação de Birkhoff**: todo reticulado distributivo finito é
  o reticulado dos ideais de ordem dos seus join-irredutíveis —
  verificado por bijeção explícita ideal ↦ join.

Tudo é **determinístico** e calculado por força bruta honesta sobre os
exemplos pequenos: cada valor do demo é conferido nos testes contra o
valor conhecido da literatura.

## Demonstração

```
$ ./bin/ara346 demo
ARA 346 — Teoria dos Reticulados e Ordens em D
"A ordem, desenhada."

== Posets e diagramas de Hasse ==
  divisores de 12: 1, 2, 3, 4, 6, 12 (7 coberturas)
  altura = 4, largura = 2 (anticadeia máxima: 2, 3)
  Dilworth: 2 cadeias bastam: 1 < 2 < 4 < 12  |  3 < 6
  B3: 8 subconjuntos, altura 4, largura 3 (Sperner: C(3,1) = 3)

== Reticulados ==
  divisores de 12: distributivo = sim (meet = mdc, join = mmc)
  M3 (diamante): modular = sim, distributivo = não
  N5 (pentágono): modular = não, distributivo = não
  partições Π4: 15 elementos (Bell B4 = 15)
  Dedekind M(3) = 20, M(4) = 168 anticadeias

== Möbius e inversão ==
  μ(30) = -1, μ(12) = 0, μ(6) = 1
  φ(36) = 12 por inversão de Möbius de n = Σ φ(d)
  μ em B3: μ({}, {a,b,c}) = -1 = (-1)^3

== Galois e Birkhoff ==
  conceitos formais (números 2..6): 9
  fecho de {2, 3} = {2, 3, 5} (atributo comum: primo)
  Birkhoff: divisores de 12 ≅ ideais de {2, 3, 4}: 6 ideais, bijeção = sim
```

<p align="center">
  <img src="assets/grafico.svg" alt="Diagrama de Hasse do reticulado booleano B3" width="760">
</p>

## Uso

Requer um **compilador D** (LDC2 ou DMD). Sem pacotes para baixar: só a
Phobos.

```sh
make build          # compila com ldc2 (variável DC)
make test           # harness próprio, 61 verificações
./bin/ara346 --version
./bin/ara346 demo
./bin/ara346 hasse divisores12
./bin/ara346 reticulado m3
./bin/ara346 mobius 36
./bin/ara346 galois
./bin/ara346 birkhoff
./bin/ara346 serve               # http://127.0.0.1:3460/
```

Exemplos de poset: `divisores12`, `divisores30`, `booleano3`, `m3`,
`n5`, `particoes4`. O lançador usa a variável `DC` (ou `LDC`) se
definida, ou `ldc2`/`dmd` do `PATH`, e compila na primeira execução se
`build/` não existir.

### Exemplo

```
$ ./bin/ara346 hasse divisores12
Diagrama de Hasse: divisores de 12
  elementos: 1, 2, 3, 4, 6, 12
  1 ⋖ 2
  1 ⋖ 3
  2 ⋖ 4
  2 ⋖ 6
  3 ⋖ 6
  4 ⋖ 12
  6 ⋖ 12
  altura = 4, largura = 2
  minimais: 1 · maximais: 12
  Dilworth: decomposição mínima em 2 cadeias
```

### API web (somente 127.0.0.1:3460)

```sh
curl "http://127.0.0.1:3460/api/hasse?exemplo=divisores12"
curl "http://127.0.0.1:3460/api/mobius?n=30"
curl "http://127.0.0.1:3460/api/birkhoff"
curl "http://127.0.0.1:3460/api/grafico.svg"
```

JSON montado à mão, `charset=utf-8`, erros 400/404/405 em JSON.

## A matemática, passo a passo

1. **Ordem parcial.** Reflexiva, antissimétrica e transitiva. No
   diagrama de Hasse, `x ⋖ y` (x é coberto por y) vira aresta: a
   transitividade fica implícita no desenho.
2. **Cadeias e anticadeias.** Cadeia é conjunto totalmente ordenado;
   anticadeia, conjunto de incomparáveis. Altura e largura são os
   tamanhos máximos. Em B3, a largura 3 é o teorema de Sperner:
   `C(3, 1) = 3`.
3. **Dilworth.** O mínimo de cadeias que particionam o poset é a
   largura. A prova construtiva vira algoritmo: emparelhamento máximo
   no grafo bipartido `x_esq → y_dir` quando `x < y`, e as cadeias são
   os caminhos do emparelhamento.
4. **Reticulados.** Meet `x ∧ y` é o maior limitante inferior; join
   `x ∨ y`, o menor limitante superior. Nos divisores, meet = mdc e
   join = mmc. Distributivo: `x ∧ (y ∨ z) = (x ∧ y) ∨ (x ∧ z)`;
   modular é a versão enfraquecida com `x <= z`. M3 e N5 são os únicos
   obstáculos: um reticulado é distributivo se, e somente se, não
   contém M3 nem N5 como sub-reticulado.
5. **Möbius.** `μ(x, x) = 1` e `μ(x, y) = -Σ_{x <= z < y} μ(x, z)`. Nos
   divisores, `μ(1, n)` é a μ clássica; a inversão desfaz somas sobre
   ideais: de `n = Σ_{d|n} φ(d)` sai `φ(n) = Σ_{d|n} μ(d)·(n/d)`.
6. **Galois.** Derivar objetos dá seus atributos comuns; derivar
   atributos dá os objetos que os têm. Vale `A ⊆ B' ⟺ B ⊆ A'`, e o
   fecho `A''` é extensivo, monótono e idempotente. Conceitos formais
   são os pares fechados `(A, A')`.
7. **Birkhoff.** Num reticulado distributivo finito, cada elemento é o
   join dos join-irredutíveis abaixo dele, e esses conjuntos são
   exatamente os ideais de ordem do poset dos join-irredutíveis.
   Divisores de 12: join-irredutíveis `{2, 3, 4}` com `2 < 4`, 6 ideais,
   6 elementos.
8. **Contagens.** Bell conta partições; Dedekind conta anticadeias (ou
   funções booleanas monótonas): 2, 3, 6, 20, 168 — o próximo, 7581,
   já pede algoritmo mais esperto que força bruta.

## Estrutura

```
src/ara346/app.d       entrada (main)
src/ara346/ordem.d     posets, Hasse, Dilworth, reticulados, Bell, Dedekind
src/ara346/mobius.d    função de Möbius e inversão
src/ara346/galois.d    conexão de Galois / conceitos formais
src/ara346/birkhoff.d  representação de Birkhoff
src/ara346/json.d      JSON à mão
src/ara346/svg.d       grafico.svg determinístico (Hasse de B3)
src/ara346/demo.d      demonstração
src/ara346/web.d       HTTP próprio via std.socket, só 127.0.0.1
src/ara346/main.d      CLI
tests/testes.d         harness de testes (make test)
tools/gerar_svg.d      regenera assets/grafico.svg
tools/make_gifs.py     gera demo.gif e print.png da saída real
assets/                logo, gráfico, print e GIF
```

## Licença

MIT — veja [LICENSE](LICENSE). Projeto de allyxzs, família ARA.
