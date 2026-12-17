# Estagnação do resíduo linear e correção de arredondamento

## Falha observada e preservação

A campanha `resultados/sim2-campanha-r1/` foi interrompida no caso
`MMC-16S5P-k030-lossless`, com 8192 passos por período rápido e horizonte de
1 ms. Há 45 registros aceitos anteriores; não foi emitido resumo de campanha
concluída. A falha, os resultados e a descrição da interrupção permanecem no
diretório r1, inclusive `interrupcao.json`. A revisão não os reetiqueta como
resultados da implementação corrigida.

Uma execução diagnóstica, sem alteração de método, parâmetros ou tolerâncias,
reproduziu a falha no passo **175152**, a partir de
`t0=9.014299793879164e-5 s`, com `h=5.146587683701015e-10 s` e estado MNA anterior:

```text
[-0.552543620336953, 10.67562114501646,
 2.4600340298833215e-5, -0.0017605664910837556]
```

Esse vetor é de tensões e correntes dos indutores no sentido MNA, não das
correntes exportadas que seguem `dq/dt=i`. A nova regressão de **um único
passo** foi primeiro executada com o algoritmo anterior e reproduziu o erro.

## Causa e alteração

No passo implícito, o resíduo contém `C (x−x0)/h`. Ao subtrair estados próximos,
o erro absoluto de representação de `x` e `x0` é amplificado por `C/h`. Perto
de uma passagem por zero, o resíduo calculado pode ficar acima do piso absoluto
mesmo quando uma nova correção já não altera os bits do estado. A busca linear
do Newton então não consegue reduzir esse resíduo.

Para circuitos **lineares**, antes de normalizar o resíduo, a implementação
passou a considerar o limite de avaliação em ponto flutuante

```text
b = γ (|C|/h + |J|) (|x0| + |x|)
γ = 4 (n+1) ε_f64
r_avaliável = sinal(r) max(|r| − b, 0)
```

As operações são por componente onde indicado; `J` é o Jacobiano linear e
`n` é a dimensão do estado. O limite tem as unidades da equação de cada linha.
Não se altera o estado, não se acrescenta resistência ou dissipação e não se
muda o trapezoidal. O tratamento não é aplicado ao caminho não linear.
Valores não finitos continuam rejeitados, e a fatoração ainda verifica a
unicidade da solução: um resíduo pequeno não valida um circuito flutuante.

Os controles configurados continuam exatamente `newton_relative=1e-10`,
`kcl_abs_a=1e-14 A` e `kvl_abs_v=1e-10 V` no tanque. Os passos, tolerâncias
ngspice e critérios externos de precisão de estado/energia/modos também não
mudaram. A mudança é no tratamento do erro de avaliação do resíduo, não um
relaxamento desses números ou do aceite da trajetória.

O contador `roundoff_limited_linear_acceptances` torna visível quando o novo
tratamento foi necessário. No caso que havia falhado, a trajetória fina
completou **1.943.035 passos**, com **quatro** aceitações limitadas pelo
arredondamento. Seu erro de estado contra a referência foi aproximadamente
`6.4567e-5` e o resíduo energético máximo, `8.8425e-14`.

## Verificação e novas versões

- A regressão capturada passa após a correção; compara o passo com a solução
  matricial e confere energia, sem depender apenas do teste de resíduo.
- Outra regressão exige que resíduos genuinamente grandes e valores não
  finitos não sejam ocultados pelo limite de arredondamento.
- Os **56 testes Rust normais** passaram, incluindo os anteriores; dois
  continuam ignorados por padrão. O defeito preexistente da borda do rotor
  permanece fora deste recorte, sem alegação de correção.
- O piloto r2 passou com **nove casos e 27 trajetórias novas**, incluindo o
  caso problemático em h, h/2 e h/4. A revisão 2 dos critérios só acrescenta
  esse caso à cobertura; preserva todos os limites numéricos e resoluções.
- Por ter mudado a implementação, os resultados r1 não são reutilizados como
  resultados atuais. A campanha r2 usa os casos finos do novo piloto e novas
  execuções para o restante da grade.

As fontes anterior e atual, os dois arquivos de exemplo e o lockfile foram
preservados em `resultados/sim2-fontes-r2/`. A fonte anterior foi reconstruída
revertendo somente as alterações desta correção em uma cópia, e sua identidade
foi conferida pelo hash agregado embutido no executável original. A primeira
conferência incompleta está em `sha256.json`; a conferência correta e final é
`sha256-verificado.json`:

- Anterior: `60b863eac2b5da897deb6c1135161049898c9e323015f1c9d796225776fa06ba`.
- Corrigida: `0d86470fef9e41ebbd6671a7dbc9b307f16492e0c67ee378c89753726f3eaa2c`.

Essas verificações dizem respeito ao modelo concentrado e à aritmética do
solver. Não validam parâmetros RF, hardware, desempenho de descarga ou operação.
