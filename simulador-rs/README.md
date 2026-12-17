# Simulador Rust de MOTs e SGTC

**Extensão SIM.2.1:** o binário separado `sim21` implementa o tanque livre nas
quatro configurações de MOD.3, reutilizando o solver nativo e oferecendo
comparação batch com ngspice por Rust. Ver [métodos e reprodução](SIM21.md).
Essa rota não habilita campanhas do circuito completo descrito abaixo.

**Consolidação SIM.2:** a campanha r2 abrange 48 casos do tanque livre e um
piloto de nove casos em três resoluções. Os [comandos de reprodução](analise/README.md)
e o relatório local em `resultados/sim2-consolidado-r2/relatorio.md` registram
os critérios, resultados e limites da comparação numérica.

**Nenhuma campanha do circuito completo foi executada na entrega original.**
Os testes usam circuitos sintéticos, soluções analíticas e validação de
arquivos. A comparação do tanque livre não valida o protótipo real.

## O que está implementado

- Núcleo **nativo em Rust**, não apenas um lançador de ngspice: análise nodal
  modificada, integração implícita, Newton com Jacobiano analítico e passo
  adaptativo por duplicação de passo.
- Dois MOTs individuais, entradas no mesmo barramento, saídas aditivas em
  série e centro aterrado; resistências, dispersão, excitação e perdas de núcleo.
- Magnetização linear **explicitamente condicional**, ou curva fornecida de
  **fluxo concatenado versus corrente**, sem extrapolação silenciosa.
- CA direta ou dobrador definido por dois Cm e dois diodos; fonte continua
  conectada durante a RF. Nenhum estado elétrico é zerado a cada disparo.
- Ballast resistivo e/ou indutivo **na entrada comum**, com perdas separadas
  da impedância da rede. Não é uma limitação ideal por recorte de corrente.
- Ressonadores acoplados, energias mútuas, capacitâncias parasitas explícitas,
  gap prescrito para regressão ou **Mayr regularizado** para sensibilidade.
- Saída aberta, carga RC substituta ou arco até alvo por condutância dinâmica.
  **Não há previsão de comprimento, ramificação ou diâmetro de streamer.**
- RMS, picos, potências por elemento, fator de potência, fator de crista,
  eventos, resíduo energético e comparação com ratings fornecidos pelo usuário.
  Há métricas separadas da janela observada e de todo o intervalo, incluindo partida.
- Exportação SPICE de um **subconjunto de referência claramente restrito** e
  comparação offline de CSVs. O programa nunca inicia ngspice automaticamente.
- Diagnóstico de FWHM de um perfil óptico já calibrado, na biblioteca; não é
  uma conversão de watts/joules em milímetros.

## Hipóteses e interpretação

As [equações e os limites dos modelos](MODELAGEM.md) descrevem o circuito
completo. Para avaliar corrente, compare a partida e o regime observado,
incluindo RMS, picos e duração das sobrecargas. As métricas não fixam uma
corrente admissível nem escolhem um limitador.

O exemplo `examples/baseline-direct.json` preserva valores do estudo antigo
para uma futura comparação. **20 nF, os valores RF e o filtro não são escolhas
aprovadas.** As leituras em vazio foram repetidas pelo usuário, mas essa
confirmação não fornece a curva de saturação. Não foi inventada uma curva.

## Compilar e testar — não executa a campanha física

Requer Rust/Cargo; utilizado Rust 1.96.0. Dependências fixadas em `Cargo.lock`.

```sh
cargo test --locked --all-targets
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo build --locked --release
```

Sem argumentos, o executável mostra ajuda e termina. `inspect` apenas valida
e faz contas algébricas, sem integração no tempo:

```sh
cargo run --locked --release -- inspect examples/baseline-direct.json
```

Todos os valores numéricos do JSON estão em **SI**. Campos desconhecidos,
NaN, parâmetros negativos indevidos e modelos incompletos são rejeitados.
Não existe filtro automático de 10–11 A ou exclusão automática de 15 A.

## Execução futura — NÃO utilizada nesta entrega

Somente `run` integra o circuito. Exige reconhecimento explícito das
limitações e uma pasta de saída que ainda não exista:

```sh
# Somente quando a execução for autorizada:
cargo run --locked --release -- run examples/baseline-direct.json \
  resultados/caso-01 --acknowledge-unvalidated-models
```

O diretório pai precisa existir. Saídas:

- `config.json`: configuração efetiva, inclusive hipóteses e proveniência;
- `trace.csv`: amostras reduzidas, sem manter toda a trajetória em memória;
- `summary.json`: métricas dos passos internos, eventos, diagnósticos,
  orçamento de tubo e hashes da configuração/implementação;
- se houver erro: `failure.json` e, quando disponível, `trace.csv.partial`.
  Uma trajetória parcial não é apresentada como resultado concluído.

O comando não faz varreduras, não ajusta componentes automaticamente e não
decide uma corrente segura. Parâmetros não identificados exigem revisão
humana mesmo com a opção de reconhecimento.

## Comparação independente futura

Para separar erros do integrador das incertezas do plasma, a referência
suporta núcleo linear e gap **prescrito com limiar zero**. Não substitui
automaticamente núcleo não linear ou Mayr por componentes lineares.

```sh
# Apenas prepara arquivos; não executa nenhuma integração:
cargo run --locked --release -- reference-config examples/baseline-direct.json referencia.json
cargo run --locked --release -- export-spice referencia.json referencia.cir
```

`referencia.json` é um **caso diferente, identificado como tal**, para comparar
os dois motores numéricos. Depois de autorização, tanto o solver nativo como
ngspice devem receber esse MESMO caso; não comparar sua saída com a do caso
original de limiar de 5 kV. A netlist escreve `reference.dat` no diretório em
que ngspice for executado. O exportador usa bordas de 1 fs para representar
as transições ideais; essa pequena diferença é declarada na netlist.

Depois que existirem saídas completas:

```sh
cargo run --locked --release -- convert-spice reference.dat referencia.csv
cargo run --locked --release -- compare resultados/referencia/trace.csv referencia.csv
```

A comparação recusa janelas diferentes, dados não finitos e tempos
desordenados. Interpola linearmente na união dos tempos; resolução insuficiente
pode esconder picos. Equivalência das configurações deve ser verificada à parte.
Se os primeiros/últimos tempos exportados diferirem, uma janela comum pode
ser solicitada explicitamente: `compare nativo.csv referencia.csv INICIO FIM`,
com tempos em segundos. Não há corte silencioso ou extrapolação.

## Desempenho: o que podemos afirmar agora

A implementação evita interpretar equações em Python, processos externos,
parsing de logs e arquivos volumosos entre etapas. Reutiliza fatorações LU
em trechos lineares com o mesmo passo/estado do gap e acumula métricas em fluxo.

**Não foi medido ganho de velocidade.** O solver anterior já executava o
miolo numérico no ngspice, que é compilado; trocar Python por Rust na camada
externa não garante aceleração. O núcleo novo precisa ser comparado com a
mesma física e precisão. Duplicação de passo e modelos não lineares custam
mais; esta versão usa matrizes densas pequenas, sem GPU, AMR ou paralelismo
entre casos. Não foi criada uma varredura para executar sem solicitação.

Os dados locais usados na análise e na auditoria da campanha r2 permanecem
em `resultados/`, que é ignorado pelo Git. As rodadas preliminares e as notas
separadas de corrente, referências e verificação foram arquivadas fora da
pasta do simulador.
