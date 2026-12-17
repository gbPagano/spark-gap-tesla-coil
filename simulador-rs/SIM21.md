# SIM.2.1 — tanque livre em Rust e ngspice

Esta rota implementa o equivalente de MOD.1 nas quatro configurações de MOD.3,
sem iniciar o circuito completo de MOTs, recarga, centelhador ou descarga ativa.
O binário é `sim21`; os comandos antigos de `sgtc-sim` continuam separados.
Não há nova dependência Python, crate de interface ou vínculo com a ABI de
`libngspice`: Rust exporta a netlist e, **somente com `--ngspice`**, executa
o ngspice instalado em modo batch. O executor ignora `.spiceinit` (`-n`).

## Circuito e métodos

- Dois ramos LC com resistências série opcionais e acoplamento mútuo assinado.
  Fonte desconectada; malha primária fechada idealmente; sem chaveamento,
  capacitâncias parasitas extras, resistores de carga ou regularização física
  acrescentados para obter convergência.
- Estado exportado: `[Vp, Vs, ip, is]`. As correntes seguem MOD.1, `dq/dt=i`;
  são o **negativo das correntes dos dois indutores** orientados dos nós para
  o terra no circuito nodal e na netlist. A energia mútua conserva o sinal
  `eta k sqrt(Lp Ls) ip is`.
- **Nativo:** `circuit::Builder` monta a MNA e `solver::Stepper::step` resolve
  cada passo pelo trapezoidal implícito, `theta=0.5`. O passo é fixo e ajustado
  para terminar exatamente no horizonte. Não se copia o RK4 de Python e não
  se usa Euler implícito na partida deste tanque livre. A rotina adaptativa
  do circuito completo não foi modificada.
  Os controles de resíduo linear/Newton são registrados: relativo `1e-10`,
  absoluto KCL `1e-14 A` e KVL `1e-10 V`. Os pisos absolutos evitam exigir
  resíduos inferiores ao cancelamento em `C (x1-x0)/h` nos passos de RF;
  não são tolerâncias de erro global ou uma estimativa de incerteza física.
- **Referência matricial:** equações independentes em cargas/correntes,
  escalonadas por energia; solução `exp(Bt)`, avaliada numericamente por
  `nalgebra`. A propagação não usa a matriz MNA nem seu solver temporal.
  Testes confrontam também o caso desacoplado com expressões LC/RLC fechadas.
  Exponencial matricial não é aritmética exata nem validação física.
- **ngspice:** trapezoidal adaptativo, `maxord=2`, `reltol=1e-9`,
  `abstol=1e-15 A`, `vntol=1e-12 V`. Passo máximo **interno** e intervalo
  solicitado de saída são separados na netlist e no relatório. Exportam-se
  os pontos de `wrdata`; não se presume que sejam uniformes.

O balanço é `W(t)+E_R(t)-W(0)`, com as energias próprias e mútua. A dissipação
é integrada por quadratura trapezoidal das **potências nos extremos** dos
passos, e não pela identidade discreta de ponto médio que forçaria o fechamento
do próprio integrador. No nativo, o máximo resíduo abrange todos os passos,
mesmo os não exportados. No ngspice, usa os pontos disponíveis no arquivo.

## Preparar a referência sem simular

Comandos a partir de `simulador-rs/`; todos os destinos devem ser novos:

```sh
cargo run --locked --release --bin sim21 -- prepare .. examples/sim21-four-mmc.json
cargo run --locked --release --bin sim21 -- inspect examples/sim21-four-mmc.json
```

`prepare` verifica os hashes de origem dos artefatos atuais de MOD.3.1, MOD.3.2
e MOD.3.3. Recusa origens divergentes ou fora do repositório, confere as quatro
associações e a sintonia, e congela os valores não arredondados. **Não executa
Python, não regenera MOD.3 e não ajusta os parâmetros silenciosamente.**
O JSON preparado é um snapshot portátil: `run` usa seu conteúdo e registra
seu hash; não requer os arquivos originais e não afirma que continuem atuais.
Para conferir uma nova referência, preparar outro arquivo e comparar versões.
`serde_json` usa a feature `float_roundtrip`: o valor binário `f64` das entradas
é preservado ao ler e reexportar JSON, mesmo quando muda a grafia decimal.
Há uma regressão específica para a diferença de um ULP encontrada no parser
padrão durante esta implementação.

A grade preparada tem **48 casos**, não executados automaticamente:

- 16S × 2/3/4/5P: 41,25 / 61,875 / 82,5 / 103,125 nF;
- `k=0; 0,05; 0,15; 0,30`, exploratórios; `eta=+1` (a API aceita ambos os sinais);
- sem perdas; mesmos Qp/Qs de referência de MOD.3.3; mesmas resistências em
  ohms derivadas da primeira configuração. Q isolado não é Q modal, e não
  há perdas RF medidas;
- somente Cp inicialmente carregado a **1 V de normalização matemática**,
  não tensão de ensaio; demais tensões/correntes nulas;
- janela comum **1 ms**, aproximadamente dez períodos de batimento em `k=0,05`
  e seis constantes de tempo de amplitude do ramo secundário isolado para
  Qs=100. A pertinência da janela é condicional a estes cenários, não geral;
- 2048 passos nativos por período rápido sem perdas; uma amostra a cada oito
  passos, além das duas fronteiras. O erro de Newton não é o erro global de
  integração e estes valores não constituem aceite geral de SIM.2.3.

O orçamento do primário é **preservado de MOD.3.1**, sem o arredondamento para
voltas inteiras e a espira adicional do exemplo antigo: espiral plana,
abertura livre 180 mm, tubo DE 6,35 mm, vão livre 6,35 mm, folga radial nominal
40 mm ao secundário de 100 mm. São 9 m bobinados + 1 m de conexões/reserva =
10 m para cotação, sem espira extra; o restante após cada tomada já pertence
aos 9 m e não é nova reserva. A margem de sintonia é a espiral existente,
sem faixa física qualificada. Custo = 10 × preço verificado por metro +
acessórios/frete; preço pendente, não zero. Guarda ≈1,46 m adicionais, fora
dos 10 m e sem suas conexões. Tomadas e comprimentos ativos permanecem no JSON
`primary_reference`; nenhuma compra ou alteração de CAD é autorizada.

## Executar explicitamente

Um caso, somente nativo:

```sh
cargo run --locked --release --bin sim21 -- run examples/sim21-four-mmc.json /tmp/opencode/sim21-native-01 --case MMC-16S2P-k015-lossless
```

O mesmo caso nas duas rotas:

```sh
cargo run --locked --release --bin sim21 -- run examples/sim21-four-mmc.json /tmp/opencode/sim21-cross-01 --case MMC-16S2P-k015-lossless --ngspice
```

Refinamento explícito, em outro destino:

```sh
cargo run --locked --release --bin sim21 -- run examples/sim21-four-mmc.json /tmp/opencode/sim21-cross-02 --case MMC-16S2P-k015-lossless --ngspice --refinement 2
```

O multiplicador reduz o passo interno nas duas rotas e mantém aproximadamente
a mesma resolução de visualização. Cada execução registra os passos efetivos.
`run` exige `--case ID` ou `--all`; este último seleciona toda a grade e só
deve ser usado se a campanha inteira for desejada. Em 1 ms, cada caso pode gerar centenas de milhares de pontos
ngspice: prever espaço em disco e não lançar refinamentos ou a grade completa
como se fossem testes pequenos.

Também é possível exportar uma netlist sem iniciar nenhum solver:

```sh
cargo run --locked --release --bin sim21 -- export-spice examples/sim21-four-mmc.json MMC-16S2P-k015-lossless /tmp/opencode/sim21-reference.cir
```

## Saídas e interpretação

- `campaign.json` e `case.json`: snapshot e parâmetros efetivamente utilizados;
- `native.csv` e, quando solicitado, `ngspice.csv`: tensões, correntes, energias
  próprias/mútua/total/dissipada e resíduo ao longo do tempo;
- `circuit.cir`, `reference.dat`, logs de stdout/stderr: referência independente
  e saída nativa do processo;
- `summary.json`: métodos, passos, erro de estado nativo versus exponencial
  matricial, balanço energético, diferenças nativo/ngspice, versões e hashes;
- `failure.json`: falha explícita. Não há repetição automática ou resumo de
  sucesso global se um caso falhar; casos anteriores concluídos são preservados.

A comparação usa a união dos tempos e interpolação linear, sem deslocar fase,
alinhar picos ou truncar janelas. Quando UIC não exporta `t=0`, acrescenta-se
somente a condição inicial prescrita, identificada no relatório; não se
extrapola a primeira amostra. A análise recusa sinais/tempos inválidos e
arquivos que não alcancem o horizonte.

O erro de estado é `max ||z_num-z_ref|| / sqrt(2 W0)`, nas amostras exportadas,
com `z=[sqrt(Cp)Vp,sqrt(Cs)Vs,sqrt(Lp)ip,sqrt(Ls)is]`. Isso evita divisão
pela passagem de um sinal por zero. A comparação cruzada registra diferenças
absolutas, RMSE ponderado no tempo e RMSE dividido pelo pico de referência;
normalização pelo pico é nula quando o sinal de referência é identicamente zero.
Os relatórios medem erros, mas **não mudam tolerâncias ou critérios para declarar
sucesso numérico**. Execução concluída não significa convergência demonstrada.

## Testes

```sh
cargo test --locked --all-targets
cargo test --locked --lib tank_spice::tests::native_and_ngspice_agree_for_both_signs_and_losses -- --ignored --exact
cargo clippy --locked --all-targets -- -D warnings
```

Os testes normais não iniciam ngspice. O teste ignorado exige ação explícita e
executa quatro pulsos sintéticos de 40 µs, com/sem perdas e ambos os sinais,
em destinos novos em `/tmp/opencode`. Ele não é a campanha dos quatro MMCs.
O teste ignorado preexistente do solver completo sobre uma falha em uma borda
do rotor permanece separado e não foi corrigido ou habilitado por esta entrega.

Esta implementação prepara SIM.2.1. A caracterização de envoltórias e modos
de SIM.2.2 e o aceite sistemático de refinamento de SIM.2.3 continuam separados.
Nenhuma comparação entre dois programas valida parâmetros não medidos,
o circuito distribuído real ou a segurança do protótipo.

## Consolidação posterior de SIM.2

A etapa preliminar descrita acima foi ampliada para a campanha de 48 casos,
com piloto de nove casos em três resoluções, identificação modal, figuras e
análise de transferência/retorno de energia. O código de análise e os comandos
estão em [analise/README.md](analise/README.md). O relatório e a auditoria
ficam em `resultados/sim2-consolidado-r2/`.

A campanha r1 foi interrompida por estagnação do resíduo linear, preservada e
sucedida pela r2 com uma correção de arredondamento e regressões. O passo e os
limites de precisão não foram relaxados. Ver
[SIM2-CORRECAO-RESIDUO.md](SIM2-CORRECAO-RESIDUO.md). O contador de aceitações
limitadas por arredondamento está nos resumos nativos. As limitações de
parâmetros não medidos, validação física e operação continuam aplicáveis.
