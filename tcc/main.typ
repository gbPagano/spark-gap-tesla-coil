#import "template/lib.typ": conf
#import "template/fig.typ": abnt-figure, abnt-image, abnt-tabela, abnt-quadro
#import "template/pretextuais.typ": apendice, anexo, glossario
#import "template/citacoes.typ": citacao-longa
#import "template/titulos.typ": titulo-sem-numero

#show: conf.with(
  universidade: "UNIVERSIDADE FEDERAL DE UBERLÂNDIA",
  faculdade: "Curso de Engenharia Elétrica",
  autores: (
    "Guilherme Borges Pagano - 12111EEL020",
  ),
  titulo: "Projeto e validação experimental de uma bobina de Tesla com centelhador baseada em circuitos ressonantes acoplados",
  cidade: "Uberlândia",
  ano: "2026",
  natureza: "Trabalho de Conclusão de Curso apresentado à Faculdade de Engenharia Elétrica da Universidade Federal de Uberlândia como requisito parcial para a obtenção do título de Bacharel em Engenharia Elétrica.",
  orientador: "Prof. Luiz Carlos Gomes de Freitas",
  dedicacao: [
    A quem compartilha livremente o que sabe e deixa o caminho aberto para que
    outras pessoas aprendam e construam a partir dali.
  ],
  agradecimentos: [
    À minha família, em especial à minha mãe, Lucineide, ao meu pai, Adauto, e
    à minha vó Beth, por todo o apoio ao longo da minha vida acadêmica. Esta
    conquista também é de vocês.

    Agradeço ao corpo docente do curso de Engenharia Elétrica pela dedicação
    ao ensino e pelo apoio aos alunos. Em especial, agradeço ao meu orientador,
    Prof. Luiz Carlos Gomes de Freitas, pelo apoio e pela confiança durante a
    realização deste trabalho.

    Aos meus queridos amigos Ítalo, Pedro Luca, Rafael, Amado, Maria e Arthur,
    que compartilharam comigo tantos momentos e conquistas ao longo dessa
    jornada, agradeço pelo suporte, pelo incentivo e pelas muitas horas que
    dedicaram a me ajudar.
  ],
  epigrafe: [
    Lorem ipsum dolor sit amet, consectetur adipiscing elit.

    *TODO*
  ],
  resumo: [
    Este trabalho avalia em que medida o modelo linear de circuitos ressonantes
    magneticamente acoplados prevê as frequências de oscilação de uma bobina de
    Tesla e investiga o papel do centelhador rotativo na operação do protótipo.
    Na etapa de projeto e modelagem, o dimensionamento analítico foi confrontado
    com quatro configurações nominais no JavaTC, enquanto a solução numérica do
    circuito equivalente foi verificada em 48 casos de simulação transitória em
    Rust e no ngspice. Na caracterização experimental em baixa energia, as
    varreduras baseadas no mínimo de tensão na base do secundário indicaram
    371 quilohertz sem terminal capacitivo e 204 quilohertz com terminal, valores
    em relação aos quais as previsões nominais ficaram 1,41 por cento acima e
    2,72 por cento abaixo, respectivamente. Além disso, o registro de decaimento
    livre forneceu um fator de qualidade de aproximadamente 28 para a montagem de
    medição do secundário. Embora o confronto com a bancada sustente o uso da
    aproximação concentrada para a ressonância do secundário nas condições
    ensaiadas, a verificação experimental das frequências dos modos acoplados
    permaneceu em aberto e o orçamento parcial de incerteza não permitiu
    estabelecer compatibilidade formal. Em ensaio operacional complementar com
    alvo, foram relatadas descargas recorrentes a 110 centímetros e ocasionais a
    115 centímetros. Para os ajustes de 50 e 100 por cento do controlador de
    velocidade do centelhador, a análise acústica forneceu estimativas
    exploratórias de 160 e 350 disparos por segundo, respectivamente, sob a
    hipótese de um disparo por período classificado como ativo e sem validação
    por contagem individual.
  ],
  palavras-chave: (
    "bobina de Tesla", "circuitos ressonantes acoplados", "frequência de ressonância",
    "centelhador rotativo", "caracterização experimental",
  ),
  abstract: [
    This study assesses how accurately a linear model of magnetically coupled
    resonant circuits predicts the oscillation frequencies of a Tesla coil and
    investigates the role of the rotary spark gap in prototype operation. During
    design and modeling, the analytical calculations were compared against four
    nominal configurations in JavaTC, while the numerical solution of the
    equivalent circuit was verified across 48 transient simulation cases in Rust
    and ngspice. In low-energy experimental characterization, sweeps based on the
    voltage minimum at the base of the secondary indicated 371 kilohertz without
    the top load and 204 kilohertz with it, with nominal predictions falling
    1.41 percent above and 2.72 percent below the respective readings. In
    addition, free-decay measurements yielded a quality factor of approximately
    28 for the secondary measurement setup. Although the bench comparison
    supports the lumped approximation for secondary resonance under the tested
    conditions, experimental verification of the coupled-mode frequencies
    remained open, and the partial uncertainty budget did not allow formal
    assessment of compatibility. In a complementary operational test with a
    target, discharges were reported repeatedly at 110 centimeters and
    occasionally at 115 centimeters. At 50 and 100 percent of the spark gap
    speed controller setting, acoustic analysis yielded exploratory estimates of
    160 and 350 firings per second, respectively, assuming one firing per period
    classified as active and without validation by counting individual events.
  ],
  keywords: (
    "Tesla coil", "coupled resonant circuits", "resonant frequency",
    "rotary spark gap", "experimental characterization",
  ),
  siglas: (
    ("AWG", [American Wire Gauge]),
    ("CAD", [Projeto assistido por computador (_computer-aided design_)]),
    ("DRSSTC", [Bobina de Tesla de estado sólido com dupla ressonância]),
    ("FDM", [Modelagem por deposição fundida (_fused deposition modeling_)]),
    ("GUM", [Guia para a Expressão da Incerteza de Medição]),
    ("MMC", [Banco de múltiplos capacitores (_multi-mini capacitor_)]),
    ("MOT", [Transformador de forno de micro-ondas (_microwave oven transformer_)]),
    ("PE", [Condutor de proteção (_protective earthing conductor_)]),
    ("PVC", [Policloreto de vinila]),
    ("PWM", [Modulação por largura de pulso (_pulse-width modulation_)]),
    ("RF", [Radiofrequência]),
    ("RLC", [Resistência, indutância e capacitância]),
    ("SGTC", [Bobina de Tesla com centelhador]),
    ("SSTC", [Bobina de Tesla de estado sólido]),
  ),
  // Conversão vetorial do PDF oficial em tcc/ficha-catalografica.pdf.
  ficha: "../assets/ficha-catalografica.svg",
  // A folha de aprovação depende dos dados oficiais da banca.
)

= Introdução

Este trabalho trata do projeto, da construção e da caracterização experimental
de uma bobina de Tesla com centelhador rotativo (_rotary spark gap_). A
investigação concentra-se em duas frentes complementares: avaliar a capacidade
do modelo linear de circuitos ressonantes acoplados para prever as frequências
de oscilação do protótipo em baixa energia e examinar como o centelhador
rotativo condiciona a operação em alta tensão. Para situar o estudo, este
capítulo apresenta o contexto histórico e as aplicações do equipamento, delimita
o problema de pesquisa, define os objetivos e explicita a justificativa e a
contribuição esperada.

== Contextualização e aplicações

A bobina de Tesla é um transformador ressonante com núcleo de ar concebido para
gerar altas tensões em alta frequência. Em 1891, Nikola Tesla descreveu, na
patente US 454.622, um sistema de iluminação elétrica no qual a descarga
oscilatória de um capacitor em um circuito primário induzia tensões elevadas em
um circuito secundário @tesla1891-lighting.

Esse princípio permanece na base da configuração clássica com centelhador,
denominada SGTC, do inglês _spark gap Tesla coil_. A @fig-tesla-palestra-1891
mostra o arranjo apresentado por Tesla em uma palestra de 1891. A bobina de
alimentação carrega o capacitor, que se descarrega pelo enrolamento primário
quando o centelhador entra em condução. O acoplamento magnético transfere
energia ao enrolamento secundário.

#abnt-figure(
  image("assets/introducao/tesla-palestra-1891-fig127.jpg", width: 90%,
    alt: "Da esquerda para a direita: bobina de alimentação, capacitor, centelhador e enrolamentos primário e secundário acoplados."),
  title: [Circuito de descarga oscilatória apresentado por Tesla em 1891],
  source: [#cite(<tesla1891-lecture-martin1894>, form: "prose", supplement: [p. 193, fig. 127]).],
) <fig-tesla-palestra-1891>

Na aproximação por parâmetros concentrados, essa transferência é modelada por
dois circuitos ressonantes magneticamente acoplados com resistência (R),
indutância (L) e capacitância (C), denominados circuitos RLC. Sob essa
representação, a análise leva em conta a indutância mútua e a sintonia entre os
ressonadores, de modo que a elevação de tensão resulta do acoplamento ressonante
e não apenas da razão entre os números de espiras @terman1943.

Além do acionamento por centelhador, o primário pode ser excitado por
dispositivos semicondutores. Nas bobinas de estado sólido, denominadas SSTC, do
inglês _solid state Tesla coil_, a excitação eletrônica dispensa o tanque
ressonante primário característico da configuração clássica. Já a topologia
DRSSTC, do inglês _double resonant solid state Tesla coil_, incorpora um
capacitor em série com o primário para formar um sistema de dupla ressonância
com acionamento eletrônico. Assim, as três topologias distinguem-se tanto pela
forma como fornecem energia ao ressonador quanto pelos recursos disponíveis para
controlar o chaveamento @wasatonic2013.

No campo das aplicações, bobinas de Tesla são empregadas na geração de pulsos de
alta tensão, em ensaios de materiais isolantes e no estudo de descargas
elétricas @denicolai2001, sendo também utilizadas em demonstrações educacionais
de ressonância, acoplamento magnético e ruptura dielétrica @wasatonic2013. Como
esses usos envolvem diferentes montagens e regimes de operação, a adequação de
um modelo teórico e de um protótipo precisa ser avaliada à luz das condições
efetivas de cada aplicação.

== Problema de pesquisa

O dimensionamento de uma bobina de Tesla exige estimativas consistentes de
indutâncias, capacitâncias e perdas, além da definição do acoplamento magnético
entre os enrolamentos. Na prática, contudo, o secundário possui parâmetros
distribuídos e pode sustentar ressonâncias que um único circuito RLC não
descreve integralmente; por esse motivo, a aproximação por parâmetros
concentrados precisa ser avaliada na faixa de frequência e nas condições de
carregamento em que é empregada @craven2014. A essa limitação do modelo soma-se
o efeito da própria instrumentação de bancada, uma vez que Voitkāns e Voitkāns
(#cite(<voitkans2014>, form: "year")) observaram alterações nas condições do
ressonador mesmo diante da conexão de pequenas capacitâncias.

No modelo de dois circuitos ressonantes acoplados, as frequências dos dois modos
naturais dependem simultaneamente do coeficiente de acoplamento e dos parâmetros
de cada malha. A superposição desses modos produz batimentos na resposta
transitória, ao passo que as perdas governam o amortecimento @denicolai2001.
Consequentemente, ao confrontar o modelo com medições experimentais, é
necessário distinguir a troca de energia entre as malhas da dissipação efetiva,
bem como analisar a ressonância do secundário com a malha primária aberta
separadamente dos modos do sistema acoplado.

Quando o equipamento opera em alta tensão, o centelhador rotativo introduz uma
segunda escala de tempo no problema. Sua rotação define a cadência com que os
eletrodos se aproximam e, portanto, as oportunidades mecânicas de disparo, mas
as rupturas efetivas dependem também das condições de recarga do capacitor e de
rigidez dielétrica do ar. Diante desse cenário, o problema de pesquisa divide-se
em duas questões: em que medida o modelo linear prevê as frequências de
oscilação observáveis em baixa energia e como o centelhador rotativo influencia
a cadência de excitação e o desempenho de descarga do protótipo em operação?

== Objetivos

Para responder a essas questões, o estudo concentra-se em um protótipo de duas
bobinas acionado por centelhador rotativo, restringindo a análise das topologias
SSTC e DRSSTC à revisão bibliográfica. A avaliação experimental em baixa energia
abrange as frequências de interesse do modelo RLC concentrado, enquanto a atuação
do centelhador em alta tensão é examinada separadamente por meio da cadência de
disparos e dos registros de descarga. Ficam fora da formulação linear a
distribuição espacial ao longo do secundário e a dinâmica não linear tanto do
centelhador quanto das descargas no ar. Com essa delimitação, definem-se a
seguir o objetivo geral e os objetivos específicos do trabalho.

=== Objetivo geral

Avaliar em que medida o modelo linear de circuitos RLC magneticamente
acoplados prevê as frequências de oscilação de um protótipo de bobina de Tesla,
por meio da comparação entre resultados analíticos, simulados e medidos
em baixa energia, e investigar a influência do centelhador rotativo na
operação do protótipo, considerando a cadência de disparos, a recarga do
capacitor primário e o desempenho das descargas.

=== Objetivos específicos

+ Descrever o princípio de funcionamento das bobinas de Tesla e comparar as
  topologias SGTC, SSTC e DRSSTC em revisão bibliográfica;
+ Implementar o modelo matemático de circuitos RLC magneticamente acoplados,
  com indutância mútua, perdas e a energia inicial do capacitor primário;
+ Dimensionar o protótipo por métodos analíticos convencionais;
+ Comparar o dimensionamento analítico com as estimativas do JavaTC;
+ Simular o comportamento transitório do sistema acoplado em simulador de
  circuitos ou por integração numérica das equações;
+ Construir um protótipo funcional de bobina de Tesla com centelhador rotativo;
+ Medir as indutâncias, as capacitâncias e o coeficiente de acoplamento do
  protótipo;
+ Traçar a curva experimental de separação entre as frequências dos modos
  naturais em função do coeficiente de acoplamento, mediante variação da altura
  do primário;
+ Avaliar o fator de qualidade do secundário pela técnica do decaimento livre
  (_ring-down_), bem como os efeitos do terminal capacitivo e do ponto de
  descarga (_breakout_) na frequência de ressonância e no amortecimento;
+ Caracterizar, de forma complementar, o desempenho de descarga do protótipo
  pelo registro do comprimento das descargas e da taxa de disparos do
  centelhador rotativo;
+ Quantificar as diferenças relativas entre os resultados analíticos, simulados
  e medidos e elaborar o orçamento de incerteza das medições conforme o Guia
  para a Expressão da Incerteza de Medição (GUM).

== Justificativa e contribuição esperada

Do ponto de vista formativo, a pesquisa integra conhecimentos de circuitos
elétricos, eletromagnetismo, altas tensões e medidas elétricas na construção e
na caracterização de um protótipo físico. Além desse papel acadêmico imediato, o
equipamento e sua documentação podem subsidiar futuras atividades didáticas,
desde que observados os requisitos de segurança e de uso dos laboratórios.

Na literatura, #cite(<denicolai2001>, form: "prose") apresenta o projeto de uma
bobina de Tesla e o ajuste de parâmetros para reproduzir suas respostas
transitórias, ao passo que #cite(<craven2014>, form: "prose") discute os limites
da representação do secundário ao investigar modos superiores, fator de
qualidade e efeitos do terminal e do carregamento imposto pela medição. Reunir
essas perspectivas em um mesmo equipamento permite examinar diretamente onde a
modelagem simplificada se sustenta e onde as condições reais de bancada passam a
dominar.

Nesse contexto, a contribuição esperada consiste em documentar a adequação e os
limites do modelo linear para um mesmo protótipo, vinculando o dimensionamento e
as características da montagem às frequências efetivamente medidas. Em paralelo,
a análise em operação busca esclarecer como a cadência de disparos do
centelhador rotativo condiciona a excitação do circuito primário e como essa
dinâmica se relaciona com a recarga do capacitor e com as descargas observadas.
De forma complementar, o plano de caracterização contempla ainda o decaimento
livre do secundário e a influência do terminal capacitivo e do ponto de
descarga.

= Fundamentação teórica

A descrição teórica da bobina de Tesla relaciona a excitação do circuito
primário à transferência de energia e à resposta oscilatória do secundário. Na
análise em baixa energia, adota-se a aproximação por dois circuitos ressonantes
magneticamente acoplados, com as perdas representadas por resistências
equivalentes. Como a resposta prevista por essa representação depende tanto das
condições de sintonia e acoplamento quanto dos parâmetros atribuídos a cada
malha, torna-se necessário examinar também as contribuições capacitivas e a
distribuição espacial de tensão e corrente no secundário, que delimitam a
validade do modelo concentrado. Este capítulo desenvolve esses fundamentos,
partindo do princípio de funcionamento da SGTC e de sua comparação com as
topologias de estado sólido até chegar às relações de ressonância,
transferência de energia, amortecimento e modelagem distribuída.

#let foto-painel(foto, rotulo) = stack(
  spacing: 4pt,
  foto,
  align(center, text(size: 10pt, rotulo)),
)

== Princípio de funcionamento e ciclo de operação da SGTC

Na SGTC clássica, uma fonte de alta tensão carrega o capacitor primário, cuja
descarga na malha oscilatória é chaveada pelo centelhador. Do ponto de vista
construtivo, o enrolamento primário possui poucas espiras de condutor de maior
seção, ao passo que o secundário reúne muitas espiras de fio fino sobre um
suporte isolante, tendo sua ressonância determinada conjuntamente pela
indutância do enrolamento, pelas capacitâncias distribuídas e pelo terminal
metálico superior @wasatonic2013.

Enquanto o centelhador permanece aberto, a fonte transfere carga ao capacitor
primário. Assim que a tensão entre os eletrodos atinge o limite de ruptura
dielétrica do ar, estabelece-se um caminho condutor que fecha o capacitor sobre
o enrolamento primário, dando início à descarga oscilatória descrita por
#cite(<tesla1891-lighting>, form: "prose"). Esse intervalo de condução, no qual
a malha primária permanece fechada, corresponde ao circuito equivalente
ilustrado na @fig-equivalente-rlc.

Durante a condução, a energia oscila entre os campos elétricos e magnéticos das
duas malhas, enquanto o acoplamento mútuo promove sua transferência gradual ao
secundário ao longo de vários ciclos. Quando os circuitos estão sintonizados,
essa troca manifesta-se pelo crescimento inicial da envoltória da tensão
secundária acompanhado pela redução da envoltória das oscilações no primário.
Contudo, caso o centelhador continue conduzindo após esse instante, parte da
energia retorna ao primário, em um ciclo de trocas associado à superposição dos
dois modos naturais do conjunto e aos batimentos resultantes na resposta. Em
paralelo a essa troca, as perdas nos componentes e no próprio centelhador
dissipam progressivamente a energia total, e o eventual surgimento de descargas
no ar a partir do secundário passa a drenar energia adicional do ressonador
@queiroz2006.

A interrupção da condução no centelhador é denominada extinção, ou _quenching_.
Se a malha primária se abrir em um mínimo de energia nesse circuito, impede-se
o retorno da energia acumulada no secundário e, em uma descrição idealizada, a
energia remanescente decai apenas na malha secundária. A passagem por esse
mínimo, entretanto, não garante por si só a extinção, pois é necessário que a
corrente deixe de sustentar o arco e que o ar entre os eletrodos recupere
rigidez dielétrica suficiente para impedir a reignição; na prática, portanto, a
extinção pode ocorrer somente após o primeiro mínimo @burnett-quenching. Uma
vez restabelecido o estado aberto do centelhador, a fonte retoma a recarga do
capacitor primário e prepara o ciclo seguinte.

No centelhador rotativo empregado neste trabalho, a passagem periódica dos
eletrodos móveis diante dos eletrodos fixos cria janelas mecânicas de
aproximação. Cada aproximação resulta em disparo apenas quando a tensão
disponível entre os eletrodos é suficiente para romper o ar @burnett-rotary,
razão pela qual a taxa de aproximação mecânica não coincide necessariamente com
a taxa de disparos efetivamente observados. Como cada disparo desencadeia um
transitório composto por vários ciclos de alta frequência, a cadência do
centelhador governa a repetição dos pulsos sem determinar as frequências
naturais nem o amortecimento interno dos circuitos acoplados.

== Comparação entre SGTC, SSTC e DRSSTC

As topologias SGTC, SSTC e DRSSTC distinguem-se principalmente pelo modo como
fornecem energia aos ressonadores e pela presença ou ausência de um tanque
ressonante no primário, aspectos sintetizados no @quadro-topologias. Na SGTC,
toda a energia de cada transitório é previamente acumulada no capacitor
primário, cabendo ao centelhador fechar a malha de descarga por um intervalo
condicionado à manutenção e à extinção do arco. Mesmo quando se utiliza um
centelhador rotativo para impor os instantes de aproximação dos eletrodos, a
duração da condução continua sem controle eletrônico independente.

Na SSTC, por outro lado, uma ponte de semicondutores alimentada por um
barramento contínuo aplica tensão alternada diretamente ao primário, em
frequência ajustada à ressonância do secundário. Nessa configuração de
ressonância simples não existe um capacitor dimensionado para ressoar com a
indutância primária, sendo eventual capacitor em série destinado apenas ao
bloqueio da componente contínua.

Já na DRSSTC, a inserção de um capacitor de tanque em série com o enrolamento
primário constitui um segundo circuito ressonante alimentado pelo barramento ao
longo dos ciclos de excitação. Nesse arranjo, a realimentação de corrente
permite acompanhar a oscilação e comutar os semicondutores próximo das
passagens por zero, enquanto um sinal de interrupção limita o tempo de
crescimento da corrente no tanque ao definir a duração e a repetição dos
pulsos. Embora tanto a SGTC quanto a DRSSTC operem com dois ressonadores, elas
diferem essencialmente na excitação: na primeira, o transitório evolui a partir
da descarga livre de um capacitor previamente carregado; na segunda, a ponte de
semicondutores continua injetando energia no tanque durante o intervalo ativo.

#[
  #set text(size: 10pt)
  #set par(leading: 0.35em, spacing: 0em, first-line-indent: 0em, justify: false)
  #set table(inset: 5pt)
  #abnt-quadro(
    title: [Comparação dos princípios de acionamento de SGTC, SSTC e DRSSTC],
    source: [Elaborado pelo autor, com base em #cite(<wasatonic2013>, form: "prose").],
    columns: (0.19fr, 0.27fr, 0.27fr, 0.27fr),
    align: left + top,
    table.header([Aspecto], [SGTC], [SSTC], [DRSSTC]),
    [Chaveamento],
    [Centelhador estático ou rotativo.],
    [Ponte de semicondutores.],
    [Ponte de semicondutores.],
    [Tanque ressonante primário],
    [Presente.],
    [Ausente na configuração de ressonância simples.],
    [Presente.],
    [Fornecimento de energia],
    [Capacitor carregado antes do disparo.],
    [Barramento contínuo durante o acionamento.],
    [Barramento contínuo durante o acionamento do tanque.],
    [Temporização],
    [Vinculada à carga e à ruptura do centelhador; o rotativo também impõe instantes de aproximação dos eletrodos.],
    [Definida pelo circuito de acionamento e por eventual interrupção.],
    [Intervalos de excitação e repetição definidos pelo controle eletrônico.],
    [Limitações do acionamento],
    [Perdas no centelhador e dificuldade de controlar sua extinção.],
    [Esforços nos semicondutores e adequação da frequência de excitação.],
    [Corrente crescente no tanque, exigindo controle e proteção dos semicondutores.],
  ) <quadro-topologias>
]

Na literatura, o acionamento eletrônico duplamente ressonante é exemplificado
pelo projeto de #cite(<obeidat2023>, form: "prose"), que combina ponte
completa, realimentação e interrupção programada em uma DRSSTC. Em abordagem
comparativa, #cite(<wasatonic2013>, form: "prose") confronta esse acionamento
eletrônico com um centelhador rotativo aplicados ao mesmo ressonador e verifica
que a relação entre o comprimento de descarga e a alimentação depende da
duração e da taxa de repetição dos pulsos. Como esses resultados permanecem
restritos às condições ensaiadas e não estabelecem superioridade absoluta entre
as topologias, o confronto entre arquiteturas limita-se, neste trabalho, à
revisão bibliográfica, mantendo-se a construção centrada na SGTC com
centelhador rotativo.

== Ressonância, sintonia e acoplamento magnético

Para analisar a interação entre os ressonadores, convém partir do comportamento
de cada circuito considerado de forma isolada. Em um circuito RLC série com
parâmetros constantes, a ressonância de corrente ocorre quando as reatâncias
indutiva e capacitiva se cancelam, resultando em uma frequência determinada
pelo produto entre indutância e capacitância
#cite(<terman1943>, supplement: [p. 135-136]). Para o primário e o secundário
tomados separadamente, essas frequências são dadas por

$
  f_(0 p) = 1 / (2 pi sqrt(L_p C_p)),
  quad
  f_(0 s) = 1 / (2 pi sqrt(L_s C_s)),
$ <eq-frequencias-desacopladas>

em que os índices $p$ e $s$ identificam o primário e o secundário, $L_p$ e $L_s$
representam suas indutâncias, $C_p$ é a capacitância do banco primário e $C_s$
corresponde à capacitância equivalente do secundário. Essas grandezas coincidem
com as frequências naturais não amortecidas de cada malha isolada, de modo que
a condição de sintonia nominal expressa-se por $f_(0 p) = f_(0 s) = f_0$, ou, de
forma equivalente, por $L_p C_p = L_s C_s$.

Embora as frequências isoladas definam a sintonia nominal, a dinâmica do
conjunto depende igualmente da interação magnética entre os enrolamentos. Essa
interação é quantificada pela indutância mútua $M$, que relaciona a taxa de
variação de corrente em uma bobina à tensão induzida na outra, permitindo
definir o coeficiente de acoplamento adimensional por

$ k = abs(M) / sqrt(L_p L_s). $ <eq-coeficiente-acoplamento>

Adota-se o intervalo $0 <= k < 1$, ficando o sinal dos termos mútuos nas
equações de malha determinado pelos sentidos de enrolamento e pelas referências
de corrente escolhidas. Como a posição relativa entre as bobinas altera
diretamente $M$ e $k$, o deslocamento vertical do primário constitui um recurso
prático para variar o acoplamento no protótipo; ainda assim, a sintonia precisa
ser conferida em cada posição, pois o ajuste mecânico pode alterar capacitâncias
parasitas e não assegura automaticamente a igualdade dos produtos LC.

Quando as duas malhas são acopladas, as oscilações livres deixam de ocorrer nas
frequências isoladas e passam a pertencer aos modos naturais do sistema
conjunto. No caso idealizado sem perdas, sob sintonia exata e com $k > 0$, a
condição de oscilação deduzida para circuitos acoplados por
#cite(<terman1943>, form: "prose", supplement: [p. 149-155]) fornece

$
  f_(-) = f_0 / sqrt(1 + k),
  quad
  f_(+) = f_0 / sqrt(1 - k),
$ <eq-modos-sintonizados>

em que os índices $-$ e $+$ designam, respectivamente, o modo inferior e o modo
superior. À medida que $k$ aumenta, amplia-se a separação entre os dois ramos,
ao passo que ambos convergem para $f_0$ quando $k$ tende a zero, comportamento
ilustrado pelas curvas ressintonizadas da @fig-rlc-modos-dessintonia. Na
presença de dessintonia, porém, as frequências passam a depender dos dois
produtos LC separadamente, invalidando a @eq-modos-sintonizados e permitindo
que a separação entre os ramos persista mesmo sob acoplamento nulo.

Cumpre observar que essas expressões descrevem apenas as frequências naturais
sem perdas, cuja definição difere tanto das frequências amortecidas quanto dos
picos de uma resposta forçada. A inclusão das perdas e da impedância do circuito
de excitação modifica a resposta em frequência e pode dificultar a distinção de
dois picos próximos. Por essa razão, qualquer comparação experimental consistente
exige que o valor previsto e a grandeza extraída do sinal medido correspondam à
mesma definição física e à mesma configuração de ensaio.

== Transferência de energia, batimentos e dissipação

Para vincular os modos naturais à transferência de energia observada durante um
disparo, consideram-se correntes iniciais nulas nos dois enrolamentos,
secundário inicialmente descarregado e tensão inicial $V_0$ aplicada ao
capacitor primário. Nessas condições, toda a energia inicial encontra-se
armazenada no campo elétrico do capacitor primário e vale

$ E_0 = 1 / 2 C_p V_0^2. $ <eq-energia-inicial>

Assim que a malha primária se fecha, essa energia redistribui-se continuamente
entre os campos elétricos e magnéticos dos dois circuitos. Como descreve
#cite(<queiroz2006>, form: "prose"), o sentido da transferência pode inverter-se
e devolver energia ao primário, fazendo com que a redução da energia em um dos
ressonadores acompanhe o crescimento da energia no outro. Na interpretação de
um registro transitório, torna-se indispensável separar essa troca reversível
entre as malhas da dissipação efetiva, que reduz monotonicamente a energia
total do sistema.

Essa alternância na distribuição de energia manifesta-se diretamente nos
batimentos produzidos pela superposição dos dois modos naturais. Por meio da
identidade trigonométrica

$
  cos(omega_(-) t) - cos(omega_(+) t)
  = 2 sin(((omega_(+) + omega_(-)) t) / 2)
      sin(((omega_(+) - omega_(-)) t) / 2),
$ <eq-identidade-batimentos>

com $omega_(-) = 2 pi f_(-)$ e $omega_(+) = 2 pi f_(+)$, observa-se que uma
oscilação rápida é modulada por uma envoltória de variação mais lenta. Embora
essa forma descreva exatamente a resposta ideal sintonizada com energia inicial
no primário, no caso geral a envoltória passa a depender também das amplitudes,
das fases e das taxas de amortecimento de cada modo. Como quedas momentâneas de
amplitude podem resultar da transferência de energia para a outra malha, os
mínimos observados em uma tensão medida não indicam, por si só, que a energia
total tenha sido dissipada. Essa diferença entre modulação de envoltória e
perda energética é ilustrada no caso simulado da @fig-rlc-transitorio, que
relaciona diretamente as formas de onda ao balanço de energia.

Para quantificar a dissipação, consideram-se dois circuitos RLC acoplados com
parâmetros constantes, sem excitação externa e com perdas concentradas nas
resistências série $R_p$ e $R_s$. A partir das equações de malha, o balanço
energético do conjunto resulta em

$
  (upright(d) W) / (upright(d) t)
  = -R_p i_p^2 - R_s i_s^2,
$ <eq-balanco-energia>

em que $i_p$ e $i_s$ são as correntes nas malhas e $W$ reúne a energia elétrica
dos capacitores e a energia magnética dos indutores, incluindo a parcela da
indutância mútua. O termo à direita exprime a potência dissipada nos resistores
e serve de referência para verificar a consistência da energia calculada nas
simulações. A representação de fenômenos não lineares, como a resistência
variável do centelhador e as descargas ativas no ar, exigiria termos adicionais
além dessa formulação linear.

O princípio de conservação de energia permite estabelecer ainda um limite
superior teórico para a tensão secundária. Caso toda a energia inicial se
concentrasse simultaneamente em $C_s$, sem perdas, o pico de tensão atenderia a

$
  abs(V_s)_max <= abs(V_0) sqrt(C_p / C_s)
  = abs(V_0) sqrt(L_s / L_p),
$ <eq-limite-tensao>

sendo a segunda igualdade válida sob sintonia exata ($L_p C_p = L_s C_s$). Na
prática, contudo, o valor efetivamente atingido durante o transitório pode
ficar abaixo desse teto em função da relação entre os modos e das perdas nas
malhas. Em regime operacional com descargas, tanto o carregamento adicional do
secundário quanto o instante de extinção do centelhador modificam ainda mais a
resposta, de modo que o limite da @eq-limite-tensao não determina diretamente o
comprimento das descargas observadas.

== Amortecimento e fator de qualidade

Como a transferência de energia e a dissipação modificam a resposta transitória
de maneiras distintas, a análise do amortecimento precisa separar o decaimento
de um ressonador isolado da dinâmica dos modos acoplados. Essa distinção
orienta tanto a escolha do modelo de ajuste quanto a estimação do fator de
qualidade, pois a envoltória de um sinal com batimentos não pode ser
interpretada da mesma forma que o decaimento exponencial de um único modo. Em
ambos os casos, é necessário considerar ainda o carregamento introduzido pela
instrumentação de medição, que contribui diretamente para as perdas observadas.
A seguir, examinam-se a resposta livre de um ressonador isolado, sua estimação
experimental e o amortecimento próprio dos modos acoplados.

=== Resposta livre de um ressonador

Na descrição de um ressonador isolado, admite-se que uma resistência
equivalente represente o conjunto de perdas dentro de uma faixa limitada de
frequência. Esse parâmetro reúne contribuições que superam a resistência em
corrente contínua do fio, uma vez que os efeitos pelicular e de proximidade
alteram a distribuição da corrente no enrolamento, enquanto a radiação, o
ambiente e o carregamento externo também influenciam o decaimento observado
@craven2014. Por essa razão, a resistência equivalente varia conforme o modo de
oscilação e a configuração física do ensaio.

Com as perdas concentradas nessa resistência equivalente, a resposta livre de
tensão ou corrente de um circuito RLC série subamortecido de parâmetros
constantes assume a forma

$ x(t) = A_0 e^(-alpha t) cos(omega_d t + phi), $ <eq-decaimento-livre>

cujos parâmetros são definidos por

$
  omega_0 = 1 / sqrt(L C),
  quad alpha = R / (2 L),
  quad omega_d = sqrt(omega_0^2 - alpha^2).
$ <eq-parametros-decaimento>

Nessas expressões, a amplitude inicial $A_0$ e a fase $phi$ decorrem das
condições iniciais, $alpha$ expressa a taxa de decaimento da envoltória,
$omega_0$ corresponde à frequência angular natural não amortecida e $omega_d$
indica a frequência angular amortecida, caracterizando-se o regime subamortecido
pela condição $alpha < omega_0$. O fator de qualidade do circuito RLC série é
definido pela razão entre a reatância indutiva na ressonância e a resistência
total #cite(<terman1943>, supplement: [p. 135-136, 139]); combinando essa
definição com a expressão de $alpha$ na @eq-parametros-decaimento, obtém-se

$ Q = (omega_0 L) / R = omega_0 / (2 alpha). $ <eq-q-amortecimento>

Quanto maior o valor de $Q$, mais lento é o decaimento em relação ao período de
oscilação. Enquanto a amplitude decai com constante de tempo $tau_A = 1 / alpha$,
a energia armazenada varia com o quadrado das tensões e correntes e, no regime
de perdas pequenas, decai aproximadamente segundo $tau_E = 1 / (2 alpha)$. Essa
diferença de fator dois precisa ser considerada ao estimar $Q$, conforme se
analise a envoltória de amplitude ou a curva de energia.

=== Estimativa por decaimento livre e carregamento da medição

O decaimento exponencial descrito anteriormente pode ser observado pela técnica
de _ring-down_, que consiste em registrar a resposta livre imediatamente após a
retirada da excitação. Quando um único modo domina o sinal, estima-se $alpha$
ajustando a envoltória da @eq-decaimento-livre ou calculando o decréscimo
logarítmico entre módulos de picos de mesmo sinal $A_j$ e $A_(j+N)$, separados
por $N$ períodos completos:

$
  delta = 1 / N ln(A_j / A_(j+N)) = alpha T_d,
  quad T_d = (2 pi) / omega_d.
$ <eq-decremento-logaritmico>

Combinando a @eq-parametros-decaimento, a @eq-q-amortecimento e a
@eq-decremento-logaritmico, chega-se a

$ Q = sqrt(1 / 4 + (pi / delta)^2) approx pi / delta, $ <eq-q-decremento>

em que a expressão exata preserva a diferença entre $omega_0$ e $omega_d$, ao
passo que a aproximação à direita pressupõe amortecimento pequeno. A aplicação
desse procedimento por meio de cursores ao secundário do protótipo é detalhada
no Apêndice D.

Como alternativa à análise no domínio do tempo, o fator de qualidade pode ser
estimado no domínio da frequência pela razão entre a frequência central e a
largura de banda de meia potência, desde que a ressonância esteja
suficientemente isolada e sua forma seja compatível com o modelo de um único
ressonador. #cite(<craven2014>, form: "prose") emprega essa abordagem em
conjunto com medições por carta de Smith e observa que o gerador e as conexões
influenciam diretamente o valor obtido, de modo que o resultado reflete o
carregamento do arranjo de ensaio. No _ring-down_, retirar a excitação elimina
uma fonte relevante de carregamento, mas a influência residual do sensor, das
conexões e do ambiente permanece presente no sinal.

Neste trabalho, $Q_s$ designa o fator de qualidade do secundário avaliado com a
malha primária aberta, sob o carregamento residual da montagem de medição. Para
que essa estimativa seja consistente, a janela de análise deve abranger um
trecho compatível com o decaimento de um único modo, evitando tanto a presença
de oscilações secundárias quanto a porção final do registro dominada pelo
ruído.

=== Amortecimento dos modos acoplados

Ao fechar a malha primária, a resposta passa a ser governada pelos modos do
sistema acoplado, cujos polos incorporam as perdas das duas malhas. Para o par
complexo conjugado associado a cada modo $r$, definem-se

$
  s_r^(plus.minus) = -alpha_r plus.minus j omega_(d,r),
  quad
  Q_r = sqrt(alpha_r^2 + omega_(d,r)^2) / (2 alpha_r),
$ <eq-q-modal>

em que $r$ identifica o modo inferior ou superior, $alpha_r > 0$ e $j^2 = -1$.
Definido a partir da razão de amortecimento do par de polos, o fator $Q_r$
difere, em geral, tanto de $Q_s$ quanto dos fatores de qualidade das malhas
isoladas. Além disso, os batimentos presentes na resposta acoplada impedem o
ajuste de sua envoltória completa por uma única exponencial de perdas, já que
as variações de amplitude combinam dissipação e superposição modal. Por esse
motivo, a caracterização dos modos acoplados requer um ajuste que contemple a
soma das componentes modais, enquanto o _ring-down_ do secundário é analisado
com a malha primária aberta.

== Capacitância própria, terminal capacitivo e influência do ambiente

No enrolamento secundário, as capacitâncias distribuem-se entre as espiras, o
terminal superior e os condutores ou superfícies presentes no entorno. Como o
potencial elétrico varia ao longo da altura do solenoide, a capacitância
equivalente $C_s$ depende tanto do modo de oscilação quanto das condições de
contorno da montagem. Consequentemente, sua determinação precisa considerar o
conjunto montado na configuração de interesse, uma vez que a soma algébrica de
capacitâncias medidas isoladamente em cada parte não coincide necessariamente
com o valor equivalente do ressonador.

Entre essas contribuições capacitivas, o terminal superior, ou _top-load_,
acrescenta capacitância ao topo do enrolamento e redistribui o campo elétrico
nessa extremidade, reduzindo a frequência natural para uma mesma indutância
equivalente. A forma e os raios de curvatura desse terminal condicionam ainda o
surgimento de corona e o início das descargas, como discute
#cite(<craven2014>, form: "prose"). De modo complementar, o ponto de descarga
(_breakout_) concentra o campo elétrico em uma região definida para iniciar a
ruptura; como sua presença altera também a geometria eletrostática do topo, ela
precisa ser registrada tanto na caracterização em baixa energia quanto nos
ensaios operacionais.

Para pequenas variações capacitivas com indutância constante, o deslocamento
relativo da frequência natural pode ser estimado pela diferenciação da
@eq-frequencias-desacopladas, o que conduz a

$ (Delta f_(0 s)) / f_(0 s) approx -1 / 2 (Delta C_s) / C_s. $ <eq-sensibilidade-capacitancia>

Embora essa aproximação seja válida no âmbito do modelo LC, alterações na
geometria dos campos podem modificar simultaneamente os parâmetros efetivos do
enrolamento. A sensibilidade prática a pequenos acréscimos capacitivos fica
evidente no ressonador investigado por Voitkāns e Voitkāns
(#cite(<voitkans2014>, form: "year")), cuja frequência fundamental caiu de
1,635 MHz sem carga adicional para 1,362 MHz após a instalação de uma esfera de
capacitância declarada de 3,62 pF; os autores registraram deslocamentos
mensuráveis mesmo ao conectar capacitâncias da ordem de 1 pF, evidenciando a
limitação das medições diretas por sondas.

Essa elevada sensibilidade impõe cuidados específicos com o ambiente e com a
instrumentação de bancada. A altura da bobina em relação ao plano de referência,
a proximidade de objetos condutores e o posicionamento dos equipamentos integram
a configuração elétrica do ensaio e precisam ser mantidos constantes ou
devidamente registrados nas comparações. No caso de pontas de prova, a elevada
resistência de entrada não basta para evitar perturbações, pois sua capacitância
de entrada pode deslocar a frequência de ressonância e acrescentar perdas ao
ressonador.

As mesmas distinções precisam ser observadas ao confrontar medições com
ferramentas computacionais de dimensionamento. O JavaTC, por exemplo, define a
capacitância efetiva referindo ao terminal superior as contribuições
distribuídas do enrolamento @javatc-ces, ao mesmo tempo em que diferencia a
indutância medida em baixa frequência da indutância série efetiva em
ressonância, calculada a partir do perfil não uniforme de corrente
@javatc-les. Assim, inferir $C_s$ combinando uma frequência medida com uma
indutância de baixa frequência não assegura correspondência direta com a
capacitância efetiva fornecida pela ferramenta, exigindo que a comparação entre
cálculo e bancada utilize definições compatíveis dos parâmetros.

== Modelos concentrados e distribuídos

A diferença entre parâmetros equivalentes e grandezas distribuídas reflete
diretamente a escolha de como representar o secundário. No modelo concentrado,
a SGTC é descrita por duas malhas RLC acopladas pela indutância mútua, nas quais
o centelhador em condução fecha a malha primária e as perdas são agrupadas em
resistências equivalentes. Como as cargas dos dois capacitores e as correntes
nos dois enrolamentos formam quatro variáveis de estado, o sistema resulta de
quarta ordem e pode exibir até dois pares de polos complexos conjugados.

Essa simplificação permite calcular transitórios e parâmetros modais sem
resolver a distribuição espacial dos campos eletromagnéticos. Nos modelos
distribuídos, em contraste, tensão e corrente variam também com a posição ao
longo do enrolamento, o que leva à subdivisão da bobina em seções indutivas e
capacitivas acopladas entre si ou à aproximação por uma linha de transmissão,
com o terminal superior e os condutores vizinhos incorporados como elementos de
carga ou condições de contorno.

Na literatura, essas duas abordagens complementam-se na delimitação da validade
do equivalente concentrado. #cite(<denicolai2001>, form: "prose") estabelece a
ligação entre elas ao derivar parâmetros equivalentes a partir dos perfis
espaciais de corrente e potencial do secundário. Avançando na análise espacial,
#cite(<craven2014>, form: "prose") investiga os modos superiores e os efeitos do
sentido de enrolamento, mostrando que a aplicabilidade do modelo concentrado
depende do carregamento capacitivo do topo e da distância entre a frequência de
operação e as ressonâncias internas do solenoide. Em perspectiva semelhante,
Voitkāns e Voitkāns (#cite(<voitkans2014>, form: "year")) modelam o secundário
como uma linha monocondutora equivalente, inicialmente homogênea e sem perdas,
para confrontar suas ressonâncias e distribuições de tensão com dados medidos.

Ao incorporar a distribuição espacial à discussão, torna-se essencial distinguir
os modos superiores do secundário do par de modos do sistema acoplado. Os modos
superiores possuem perfis espaciais distintos daquele do modo fundamental, podem
ser excitados mesmo com a malha primária aberta e não apresentam, em geral,
frequências múltiplas inteiras da fundamental. O par $f_(-)$ e $f_(+)$, por sua
vez, surge especificamente da interação magnética entre os dois ressonadores na
faixa analisada. Consequentemente, a presença de múltiplos picos em um espectro
medido exige identificar sua origem física antes de atribuí-los ao acoplamento.

Com base nesses fundamentos, o modelo concentrado é avaliado neste trabalho na
faixa de frequência e nas configurações ensaiadas em baixa energia, enquanto as
formulações distribuídas servem de referência para interpretar as discrepâncias
observadas, sem validação experimental dos perfis espaciais do enrolamento. A
eventual concordância na frequência fundamental permanece, portanto, restrita a
essas condições e não se estende automaticamente aos modos superiores, a outros
terminais capacitivos ou à operação com descargas ativas.

= Metodologia

A pesquisa compreendeu o dimensionamento, a construção e a caracterização
experimental de uma SGTC, organizados em etapas progressivas de verificação.
Para avaliar o modelo linear sem a interferência de descargas no secundário,
realizaram-se ensaios em baixa energia voltados ao confronto entre frequências
previstas e medidas, enquanto o amortecimento foi investigado por simulação e
pela análise do decaimento do secundário. Em uma etapa distinta, o ensaio
operacional com o centelhador rotativo permitiu observar o alcance das
descargas contra um alvo e examinar a cadência de operação a partir de
registros audiovisuais. Essa separação entre caracterização em baixa potência e
operação em alta tensão segue o precedente de #cite(<queiroz2006>, form: "prose"),
em que a sintonia e a observação dos transitórios precedem a geração de
descargas.

== Estratégia e etapas da pesquisa

Na fase de projeto e modelagem, o dimensionamento analítico foi confrontado com
as estimativas do JavaTC para as mesmas geometrias nominais, observando-se as
definições particulares de parâmetros adotadas por cada método. Em paralelo, a
implementação numérica das equações do circuito equivalente foi verificada
contra a solução analítica, incluindo os casos limites sem perdas e
desacoplados, de modo a separar eventuais erros de integração numérica das
discrepâncias observadas na bancada.

Para garantir transparência no confronto experimental, as previsões nominais
foram arquivadas sem nenhum ajuste posterior às medições, enquanto os recálculos
que incorporam parâmetros medidos ou inferidos receberam identificação separada;
já as dimensões verificadas e as alterações de montagem constam no registro
conforme construído do Capítulo 5. Embora o planejamento inicial previsse medir
os componentes passivos, caracterizar os modos acoplados e registrar o
decaimento livre do secundário, a campanha experimental do conjunto acoplado
produziu apenas estimativas preliminares do coeficiente de acoplamento e um
registro exploratório do transitório, ficando a varredura de frequência do
sistema acoplado para trabalhos futuros. Por sua vez, a demonstração funcional
constituiu uma etapa independente, sujeita à liberação específica para operação
em alta tensão.

== Grandezas investigadas e configurações de referência

O plano de caracterização contemplou as indutâncias e capacitâncias passivas
($L_p$, $L_s$, $C_p$ e $C_s$), a indutância mútua $M$, o coeficiente de
acoplamento $k$ e os parâmetros dinâmicos do sistema, isto é, as frequências
amortecidas, as taxas de amortecimento e os fatores de qualidade. Em
conformidade com a fundamentação teórica, o ensaio destinado à determinação de
$Q_s$ mantém a malha primária aberta, constituindo uma configuração física
distinta daquela empregada na definição dos fatores modais da @eq-q-modal.

Em todos os ensaios de baixa energia, a fonte de alta tensão permanece
fisicamente desconectada do restante do circuito. Na configuração prevista para
identificar os modos acoplados, uma ligação condutora substitui o centelhador
rotativo para manter a malha primária fechada de maneira contínua. Além do
estado da malha primária, a configuração de referência de cada ensaio é
especificada pela altura e pela tomada ativa do primário, pela presença do
terminal capacitivo e do ponto de descarga, bem como pelo posicionamento dos
sensores, pelas conexões utilizadas e pelas condições ambientais registradas.

== Instrumentação, condições de ensaio e segurança

Os registros de bancada empregaram três instrumentos principais: o medidor LCR
FNIRSI LC1020E para a medição das indutâncias, o gerador e osciloscópio
portátil FNIRSI 2C23T nas varreduras por contato e o osciloscópio Tektronix
MDO3034 no registro do decaimento. No caso do secundário, a série de indutância
foi levantada a 1 kHz em representação série, enquanto a varredura por contato
utilizou ponta de prova com atenuação de dez vezes. Como o Apêndice C distingue
as especificações nominais dos instrumentos das condições efetivamente
confirmadas em bancada, o efeito do carregamento introduzido pelos sensores
sobre a frequência e o fator de qualidade @craven2014 foi considerado na
interpretação de cada arranjo de medição.

No tocante à segurança, os procedimentos adotados estabelecem que os ensaios
dependem de análise de risco, autorização prévia e supervisão, em conformidade
com as normas do laboratório e com a NR-10 @nr10-2019. O protocolo prevê o uso
de barreiras físicas, controle de acesso, dispositivo de parada e proteções
elétricas, com limites de excitação definidos a partir da elevação ressonante de
tensão e da energia armazenada no banco capacitivo. Qualquer intervenção na
montagem exige desenergização, impedimento de reenergização, descarga dos
capacitores e verificação formal de ausência de tensão com dispositivos
adequados @illinois-electrical-safety. Para a operação em alta tensão, exige-se
acompanhamento presencial, proibição de contato humano com as descargas e
avaliação dos riscos elétricos, térmicos, acústicos, ópticos, de gases e de
interferência eletromagnética. Quanto à instrumentação, preserva-se sempre a
proteção de terra e evita-se a conexão de sondas comuns a pontos de alta
tensão, prevendo-se a interrupção imediata e a reavaliação do ensaio diante de
qualquer condição fora da liberação ou de falha de proteção.

== Procedimentos de caracterização em baixa energia

O procedimento de referência para medir as indutâncias individuais prevê a
desconexão dos capacitores externos, a manutenção do outro enrolamento em
circuito aberto e a compensação prévia dos cabos, embora a frequência de teste
e a execução dessa compensação não estejam documentadas em todas as séries
obtidas. Para o banco capacitivo primário (MMC), dispõe-se das leituras
individuais dos capacitores e das cinco placas montadas, estimando-se a
capacitância do conjunto completo pela soma das placas. No secundário,
mantiveram-se separadas as grandezas medidas em baixa frequência e os
parâmetros efetivos em ressonância @javatc-ces @javatc-les, tratando-se a
capacitância $C_s$ obtida a partir da frequência medida e de $L_s$ pela relação
LC estritamente como parâmetro inferido.

Para evitar dependência em relação às frequências modais, a indutância mútua
foi estimada de maneira independente por meio da associação em série dos dois
enrolamentos nas duas polaridades, sob aproximação indutiva. A partir das
indicações $L_a$ e $L_b$, calcularam-se $M$ e $k$ segundo

$
  abs(M) = abs(L_a - L_b) / 4,
  quad k = abs(M) / sqrt(L_p L_s),
$ <eq-k-serie>

procedimento com precedente no levantamento do acoplamento em função da altura
apresentado por #cite(<denicolai2001>, form: "prose", supplement: [p. 64-65]).
Como a ordem entre $L_a$ e $L_b$ varia com o sentido das ligações e a diferença
entre ambas é pequena diante de $L_s$, conferiu-se se a soma das duas leituras
permanecia coerente com $2(L_p + L_s)$. De forma complementar, estimou-se $k$
pela comparação entre as indutâncias indicadas no secundário com o primário
aberto e em curto-circuito, sob a hipótese de curto ideal; os modelos de medição
correspondentes a ambos os métodos são detalhados no Apêndice C.

A localização das ressonâncias dos circuitos isolados foi conduzida por meio de
varreduras de frequência. Para o sistema acoplado, o plano inicial combinava
varreduras em frequência, voltadas à identificação dos picos da resposta
forçada, com o ajuste de uma soma de duas senoides amortecidas aos transitórios
livres após a retirada da excitação, o que permitiria determinar as frequências
amortecidas e as taxas de amortecimento modais. Entretanto, a tentativa
exploratória de registro temporal não forneceu dados adequados a esse ajuste e
a varredura de frequência do conjunto acoplado não chegou a ser executada.

Essa mesma lacuna repercutiu no estudo da variação de altura do primário,
planejado com concentricidade, tomada, capacitor e terminal mantidos fixos,
medição independente de $k$ e retorno à posição inicial para avaliar a
repetibilidade mecânica. Embora a campanha tenha fornecido estimativas
preliminares de $k$ em diferentes alturas relativas, a ausência de frequências
modais medidas deixou em aberto o levantamento experimental da curva de
separação modal em função de $k$.

No estudo do decaimento livre do secundário, o procedimento de referência
previa o ajuste de uma senoide amortecida à forma de onda exportada após o
bloqueio da excitação. O registro efetivamente disponível, porém, compreende
dois pares de picos e vales lidos por cursores, a partir dos quais se estimaram
$f_(d,s)$, $alpha_s$ e o fator de qualidade pelo decréscimo logarítmico e pelas
relações do circuito RLC. Como o resistor de excitação permaneceu conectado
durante a captura e a forma de onda completa não foi exportada, o resultado
caracteriza o arranjo completo de medição, e não o ressonador isolado.

Por fim, investigou-se a influência da geometria terminal sobre a frequência de
ressonância em varreduras sem descarga ativa. Foram confrontadas as leituras do
secundário sem e com terminal capacitivo, bem como as configurações com o
toroide sozinho, com o ponto de descarga instalado e com um fio longo acoplado
ao terminal; contudo, os registros não abrangem uma comparação sistemática do
amortecimento entre essas variantes.

== Demonstração funcional e caracterização complementar das descargas

No ensaio operacional em alta tensão, adotou-se uma escada metálica como alvo,
afastando-a progressivamente da bobina enquanto se ajustava a tomada do
primário. O alcance relatado corresponde à distância entre o equipamento e o
alvo nos pontos em que as descargas atingiram a escada; uma conferência
fotográfica rigorosa dessa separação exigiria referência de escala no quadro e
registro da geometria da câmera. Convém ressaltar que a meta de aproximadamente
1 m foi adotada apenas como referência complementar de desempenho funcional, de
modo independente da avaliação do modelo linear em baixa energia.

A taxa média de disparos do centelhador rotativo foi investigada a partir de
quatro registros audiovisuais obtidos nos ajustes de 50% e 100% do controlador
de velocidade (dimmer): dois vídeos em velocidade normal, com áudio, e dois
vídeos em câmera lenta, sem áudio. Nos arquivos de áudio, elevaram-se ao
quadrado as diferenças entre amostras consecutivas, combinando os canais por
média para formar uma série de energia cujo espectro indicou a cadência
dominante utilizada como referência no rastreamento da fase local.

Com base nessa fase, delimitaram-se janelas de um período centradas nos máximos
da componente rastreada e calculou-se, em cada janela, a potência relativa do
áudio nas bandas de 2 a 8 kHz, 8 a 14 kHz e 14 a 20 kHz. Aplicou-se então o
limiar de #cite(<otsu1979-threshold-histograms>, form: "prose") à escala
logarítmica de potência em cada banda e gravação, adotando-se como estimativa
exploratória a mediana das três taxas de janelas classificadas como ativas;
para avaliar a sensibilidade desse critério, cada limiar foi ainda deslocado em
±3 dB.

Complementarmente, nos vídeos em câmera lenta, monitorou-se a intensidade média
do canal azul na região do centelhador, agrupando-se os quadros em pares em
razão da semelhança entre quadros consecutivos. A taxa de reprodução permitiu
expressar a periodicidade dos grupos de clarões no tempo do vídeo, mas a
conversão inequívoca para o tempo real dependeria da confirmação da taxa de
captura e do processamento interno empregado pela câmera.

== Tratamento, rastreabilidade e preservação dos dados

A preservação dos dados e das rotinas de cálculo foi organizada nas revisões
documentais SIM.3 e CAR.4, que arquivam as previsões nominais, os registros de
bancada disponíveis e os scripts de processamento, acompanhados de manifestos
SHA-256 para verificação de integridade. No Apêndice D, discriminam-se os dados
efetivamente empregados nos cálculos atualizados e as grandezas inferidas por
ajuste. Em consonância com o princípio de explicitar a procedência dos
resultados #cite(<jcgm100-2008>, supplement: [seção 7]), mesmo os registros
experimentais incompletos e as leituras excluídas de comparações quantitativas
foram preservados com a descrição explícita de suas limitações.

== Erros relativos e orçamento de incerteza conforme o GUM

Para cada grandeza comparável $x$, adota-se a diferença absoluta
$Delta x = x_"prev" - x_"med"$ e o erro relativo assinado, expresso em
porcentagem, definido por

$
  e_x = 100 (x_"prev" - x_"med") / x_"med",
$ <eq-erro-relativo-metodos>

sem que o uso da leitura experimental no denominador implique tratá-la como
valor verdadeiro exato. Nos casos em que o valor medido é nulo ou
indistinguível de zero, utiliza-se apenas a diferença absoluta; já na
verificação entre soluções analíticas e numéricas, toma-se o valor analítico
como referência.

O orçamento de incerteza segue as diretrizes do GUM @jcgm100-2008, combinando
avaliações do tipo A, extraídas de medições repetidas, e do tipo B, oriundas de
calibração, especificações dos fabricantes e resolução instrumental, além de
fatores ligados ao posicionamento, ao carregamento e à sensibilidade dos
ajustes. Essas contribuições são propagadas por meio do modelo de medição: para
uma grandeza de saída $Y = g(X_1, dots, X_m)$, a incerteza-padrão combinada é
calculada por

$
  u_c^2(y) = sum_(i=1)^m c_i^2 u^2(x_i)
    + 2 sum_(i=1)^(m-1) sum_(j=i+1)^m
      c_i c_j op("cov")(x_i, x_j),
  quad c_i = (∂ g) / (∂ x_i),
$ <eq-incerteza-combinada>

com os coeficientes de sensibilidade avaliados nas estimativas das grandezas de
entrada. Sempre que parâmetros de um mesmo ajuste ou previsões e medições
compartilham entradas comuns, preservam-se as respectivas covariâncias,
verificando-se também a adequação da aproximação linear de primeira ordem em
expressões não lineares. De forma análoga, a incerteza da diferença entre
previsão e medição incorpora as parcelas de ambas e sua covariância mútua.

A incerteza expandida é obtida por $U = k_"abr" u_c$, em que $k_"abr"$ indica o
fator de abrangência, distinto do coeficiente de acoplamento $k$. Para alcançar
um nível de confiança próximo de 95%, a escolha desse fator requer justificativa
baseada na distribuição aplicável e nos graus de liberdade efetivos. O
orçamento apresentado no Apêndice C quantifica as parcelas sustentadas pelos
registros disponíveis, uma vez que a documentação experimental não permitiu
estimar a incerteza expandida total.

== Critérios de comparação e interpretação das discrepâncias

Todo confronto entre modelo e bancada exige que as grandezas comparadas
compartilhem a mesma definição física e a mesma configuração de ensaio. Assim,
os picos identificados em varreduras correspondem à resposta forçada, ao passo
que as expressões analíticas de sintonia valem apenas sob suas hipóteses
ideais. Em uma caracterização experimental futura dos modos acoplados, portanto,
as frequências amortecidas deverão ser confrontadas com o módulo da parte
imaginária dos polos dividido por $2 pi$, enquanto as taxas de amortecimento
deverão ser comparadas diretamente ao módulo de sua parte real.

Como critério de compatibilidade pontual, adota-se a condição
$abs(Delta x) <= U_(Delta x)$, em que $U_(Delta x)$ denota a incerteza
expandida da diferença, esclarecendo-se que essa regra representa uma escolha
operacional desta pesquisa e não um critério universal estabelecido pelo GUM.
As discrepâncias observadas são analisadas à luz de dessintonia, carregamento
instrumental, perdas e limites do modelo concentrado, classificando-se como
inconclusivos os resultados que não dispõem de resolução ou de avaliação de
incerteza adequadas.

Por fim, as conclusões distinguem explicitamente previsões nominais, previsões
atualizadas com entradas medidas e grandezas ajustadas aos próprios dados
experimentais. Essa separação assegura que a reprodução de medições utilizadas
na identificação de parâmetros não seja interpretada como validação
independente, mantendo a avaliação do modelo restrita às configurações e
grandezas ensaiadas em baixa energia, sem extensão automática à operação com
descargas.

= Modelagem matemática e simulação

Na fundamentação teórica, a transferência de energia entre os enrolamentos foi
associada à superposição dos modos naturais do conjunto. Para calcular a
resposta livre correspondente a essa dinâmica, formula-se neste capítulo o
circuito equivalente de duas malhas RLC acopladas, definindo suas hipóteses,
equações em espaço de estados e condições iniciais. A partir dessa formulação,
analisam-se as frequências naturais, os polos amortecidos e o balanço de energia,
fornecendo uma referência analítica para verificar as simulações numéricas e
examinar a sensibilidade do sistema às variações de parâmetros e perdas.

== Circuito equivalente, parâmetros e convenções de sinais

As duas malhas do circuito equivalente adotam a representação empregada por
#cite(<denicolai2001>, form: "prose", supplement: [p. 48-49]). No circuito
primário, a capacitância $C_p$ representa o banco de capacitores e a indutância
$L_p$ corresponde ao trecho ativo definido pela tomada, enquanto a resistência
série $R_p$ concentra as perdas da malha. De modo análogo, no secundário, $L_s$
e $R_s$ descrevem o enrolamento na faixa de frequência investigada, ao passo que
$C_s$ reúne as contribuições capacitivas distribuídas do enrolamento, do
terminal superior e do ambiente. Referida à tensão entre o topo e a base, essa
capacitância equivalente fecha a malha secundária sem pressupor a existência de
um único capacitor físico discreto.

Em ambas as malhas, as resistências série representam o conjunto de perdas que
podem ser aproximadas por valores constantes na faixa considerada. Assim, $R_p$
engloba, conforme a montagem, contribuições do enrolamento primário, do banco
capacitivo e das conexões. No secundário, a mesma distinção entre a resistência
equivalente da malha e a resistência de um elemento isolado mostra-se necessária,
já que a resistência do fio em corrente contínua não contempla a totalidade das
perdas em ressonância @chaniotakis-cory2006-capacitores-indutores @craven2014.

Para formular as equações de malha, referem-se as cargas $q_p$ e $q_s$ às placas
positivas dos capacitores, nas quais entram as correntes $i_p$ e $i_s$, de modo
que $i_p = dot(q)_p$ e $i_s = dot(q)_s$; no enrolamento secundário, essa
convenção estabelece o sentido positivo da base para o topo. Como a
@eq-coeficiente-acoplamento define apenas o módulo da indutância mútua,
$M = k sqrt(L_p L_s)$, o sinal da parcela mútua precisa ser especificado
conforme as referências de corrente adotadas. Introduz-se, para isso, o fator
$eta M$, com $eta = +1$ para referências concordantes e $eta = -1$ para
referências opostas, o que conduz aos enlaces de fluxo

$
  lambda_p = L_p i_p + eta M i_s, quad
  lambda_s = eta M i_p + L_s i_s.
$ <eq-enlaces-fluxo>

Sob a hipótese de indutores lineares e recíprocos, o mesmo coeficiente mútuo
aparece nas duas equações @ling-moebs-sanny2016-v2, com sinal ditado pelas
referências do circuito. Na @fig-equivalente-rlc, ambas as correntes entram
pelos terminais pontuados, o que corresponde a $eta = +1$; contudo, para
vincular essa convenção à montagem física, é necessário identificar previamente
a polaridade relativa dos enrolamentos.

#abnt-figure(
  image("assets/modelagem/rlc-acoplado.svg", width: 94%,
    alt: "Duas malhas RLC fechadas e sem fonte. Ambas as correntes entram nos terminais pontuados dos indutores."),
  title: [Convenção de sinais no circuito equivalente RLC acoplado],
  source: [Elaboração própria (2026)],
) <fig-equivalente-rlc>

== Hipóteses e domínio de validade

O circuito equivalente pressupõe parâmetros constantes ao longo de cada registro
e modela a interação entre os enrolamentos exclusivamente pela indutância mútua,
desprezando o acoplamento capacitivo direto. Como o secundário é representado
por uma única malha RLC, ficam igualmente fora do modelo a distribuição espacial
de tensão ao longo da bobina e os modos superiores, restringindo sua validade à
faixa em que essa malha descreve adequadamente o modo fundamental de interesse
@craven2014. Sempre que o carregamento imposto pela instrumentação se mostrar
relevante nessa faixa, seu efeito precisa ser incorporado ao equivalente para
que a previsão corresponda à condição efetivamente medida.

No ensaio dos modos acoplados, essa topologia traduz a situação em que a fonte
de alta tensão permanece desconectada e uma ligação condutora mantém a malha
primária fechada. Quando aplicada à interpretação de um pulso isolado em
operação, a mesma formulação descreve somente o intervalo de condução do
centelhador; permanecem de fora, portanto, a recarga do banco capacitivo, a
rotação, a ignição e a extinção do centelhador, bem como a dinâmica das
descargas no ar.

Para analisar o decaimento próprio do secundário, por sua vez, abre-se a malha
primária de modo a anular sua corrente no modelo idealizado. Mesmo aberta,
porém, essa malha continua sujeita à tensão induzida pelo secundário, motivo
pelo qual tal configuração de ensaio difere fisicamente do caso teórico com as
duas malhas fechadas e $k = 0$.

Ainda que a topologia do circuito corresponda exatamente à condição ensaiada, a
interpretação física das variáveis calculadas depende dos parâmetros atribuídos
ao ressonador. Como demonstra #cite(<mcguyer2014-drude>, form: "prose"),
reproduzir a resposta de um sistema distribuído mediante um circuito
equivalente não assegura a reprodução correta de sua energia interna. Neste
modelo, $q_s/C_s$ representa a tensão entre o topo e a base do equivalente, de
modo que sua interpretação quantitativa como tensão de topo da bobina exige
confirmar se os parâmetros adotados descrevem a configuração real, sobretudo
quando se combinam leituras de baixa frequência com parâmetros efetivos em
ressonância.

== Equações diferenciais e representação em espaço de estados

Na resposta livre das duas malhas fechadas, a ausência de excitação externa faz
com que a soma das tensões em cada malha seja nula. Substituindo as tensões
indutivas a partir dos enlaces de fluxo da @eq-enlaces-fluxo, obtém-se o
sistema acoplado

$
  L_p dot(i)_p + eta M dot(i)_s + R_p i_p + q_p/C_p &= 0, \
  eta M dot(i)_p + L_s dot(i)_s + R_s i_s + q_s/C_s &= 0,
$ <eq-rlc-malhas>

no qual tanto as taxas de variação dos enlaces quanto as parcelas resistiva
($R i$) e capacitiva ($q/C$) possuem dimensão de tensão. Como cada corrente é a
derivada primeira da respectiva carga, os termos indutivos reescrevem-se em
derivadas de segunda ordem e os resistivos em derivadas de primeira ordem.
Agrupando as cargas no vetor $bold(q) = mat(q_p; q_s)$, a @eq-rlc-malhas assume
a forma matricial

$
  bold(L) dot.double(bold(q)) + bold(R) dot(bold(q))
    + bold(K)_C bold(q) = bold(0),
$ <eq-rlc-segunda-ordem>

com as matrizes de indutância, resistência e elastância definidas por

$
  bold(L) = mat(L_p, eta M; eta M, L_s), quad
  bold(R) = mat(R_p, 0; 0, R_s), quad
  bold(K)_C = mat(1/C_p, 0; 0, 1/C_s).
$ <eq-rlc-matrizes>

Para converter esse sistema de segunda ordem em uma representação em espaço de
estados, é necessário isolar as derivadas das correntes mediante a inversão de
$bold(L)$. Sob as condições físicas $L_p, L_s, C_p, C_s > 0$, $R_p, R_s >= 0$ e
$0 <= k < 1$, a matriz indutiva é definida positiva e apresenta determinante
estritamente positivo, $Delta_L = L_p L_s (1 - k^2) > 0$. No caso limite
$k = 1$, esse determinante anula-se e a matriz torna-se singular, inviabilizando
a inversão exigida pela formulação em quatro estados.

Uma vez que o armazenamento energético do circuito reside nas cargas dos
capacitores e nas correntes dos indutores @mit2018-estados-aula5, adotam-se
essas quatro grandezas como vetor de estado,
$bold(x) = mat(q_p, q_s, i_p, i_s)^T$, o que conduz a

$
  dot(bold(x)) = bold(A) bold(x), quad
  bold(A) = mat(
    bold(0)_2, bold(I)_2;
    -bold(L)^(-1) bold(K)_C, -bold(L)^(-1) bold(R)
  ).
$ <eq-rlc-estados>

Na primeira linha de blocos de $bold(A)$, as matrizes nula $bold(0)_2$ e
identidade $bold(I)_2$, ambas de ordem dois, apenas registram que a derivada de
cada carga coincide com a corrente correspondente já presente no vetor de
estado; a partir dessas cargas recuperam-se diretamente as tensões simuladas
$v_p = q_p/C_p$ e $v_s = q_s/C_s$. Por não conter termos de entrada, a
@eq-rlc-estados descreve exclusivamente a resposta livre a partir das condições
iniciais, enquanto a modelagem de uma varredura em resposta forçada exigiria
acrescentar o termo de excitação e as impedâncias do arranjo de medição.

== Condições iniciais e energia armazenada no capacitor primário

Ao modelar um pulso idealizado durante o intervalo de condução, toma-se como
instante inicial o fechamento da malha primária, admitindo-se correntes iniciais
nulas nos dois enrolamentos, secundário descarregado e tensão inicial $V_0$ no
capacitor primário. Desse modo, somente a carga primária é não nula em $t = 0$:

$
  bold(x)(0) = mat(C_p V_0, 0, 0, 0)^T.
$ <eq-rlc-estado-inicial>

Sob tais condições, toda a energia inicial encontra-se concentrada no capacitor
primário, conforme a @eq-energia-inicial. Como a evolução regida por $bold(A)$
é linear, tensões e correntes escalam proporcionalmente a $V_0$, ao passo que a
energia varia com $V_0^2$. Essa linearidade permite fixar $V_0 = 1$ V para
normalizar as amplitudes nas simulações de referência, sem associar esse valor
à tensão real de disparo ou de um ensaio de bancada. Havendo carga inicial no
secundário ou correntes não nulas na partida, basta incorporar essas parcelas
diretamente ao vetor de estado inicial.

== Frequências desacopladas e modos naturais em função do acoplamento

Para analisar como o acoplamento magnético desloca as frequências naturais,
tomam-se como referência as frequências angulares desacopladas não amortecidas,
$omega_(0 p) = 2 pi f_(0 p)$ e $omega_(0 s) = 2 pi f_(0 s)$, com $f_(0 p)$ e
$f_(0 s)$ definidos pela @eq-frequencias-desacopladas. No regime sem perdas, a
substituição de uma solução harmônica na @eq-rlc-segunda-ordem impõe a condição
$det(bold(K)_C - omega^2 bold(L)) = 0$ para que existam soluções não triviais.
Dividindo o determinante expandido por $L_p L_s$ e definindo $u = omega^2$,
chega-se à equação característica que reúne as frequências desacopladas e o
acoplamento:

$
  (1 - k^2) u^2 - (omega_(0 p)^2 + omega_(0 s)^2) u
    + omega_(0 p)^2 omega_(0 s)^2 = 0.
$ <eq-rlc-polinomio-sem-perdas>

As duas raízes reais e positivas dessa equação quadrática definem os dois ramos
de frequência natural do sistema acoplado:

$
  omega_(±)^2 =
    frac(
      omega_(0 p)^2 + omega_(0 s)^2
        ± sqrt((omega_(0 p)^2 - omega_(0 s)^2)^2
          + 4 k^2 omega_(0 p)^2 omega_(0 s)^2),
      2 (1 - k^2)
    ), quad f_(±) = omega_(±)/(2 pi).
$ <eq-rlc-modos-gerais>

Os sinais $-$ e $+$ correspondem, respectivamente, ao modo inferior e ao modo
superior, e o fato de a indutância mútua figurar no determinante apenas por
meio de $M^2$ assegura que a inversão de $eta$ não altera essas frequências. Em
sintonia exata, a expressão reduz-se às fórmulas da @eq-modos-sintonizados,
enquanto em $k = 0$ ela recupera exatamente o par de frequências desacopladas.
Por consequência, quando os circuitos estão dessintonizados, os dois ramos já
partem separados em $k = 0$, de modo que a simples observação de duas
frequências distintas não basta para atribuir seu afastamento ao acoplamento.

// Entradas nominais e comparação sem perdas: docs/previsoes-mod31.md.
// Versão congelada das entradas: docs/registro-projeto-referencia-sim3.md.
Para aplicar essa condição de sintonia ao projeto do protótipo, analisaram-se
quatro associações do banco capacitivo primário formadas por cadeias de 16
capacitores em série, dispostas em dois a cinco ramos em paralelo. À medida que
se adicionam ramos, a capacitância nominal assume os valores de 41,25; 61,875;
82,5 e 103,125 nF, exigindo que a indutância primária diminua, na mesma ordem,
para 15,59; 10,40; 7,80 e 6,24 µH a fim de manter a sintonia. Convertendo essas
indutâncias em posições de tomada pela adaptação da expressão de Wheeler
apresentada por #cite(<denicolai2001>, form: "prose", supplement: [p. 27-28]),
obtêm-se cerca de 5,72; 4,40; 3,66 e 3,18 m de tubo ativo sobre a espiral plana
de referência, concebida com abertura interna livre de 180 mm, tubo de cobre de
6,35 mm de diâmetro externo, vão de 6,35 mm entre espiras, passo radial de
12,70 mm e folga radial nominal de 40 mm em relação ao secundário.

Embora cada associação empregue um comprimento ativo diferente, as quatro
usam a mesma espiral de cerca de 9 m, que inclui a margem de sintonia após
cada tomada. O orçamento considera 1 m para conexões e reserva e mais 3 m de
reserva adicional, totalizando 13 m para o primário, estimados em R\$ 263,90
conforme a @tab-apendice-bom.

Todas essas tomadas foram calculadas para a mesma frequência secundária nominal
de aproximadamente 198,44 kHz, obtida a partir de 22,04 mH e 29,18 pF, sendo
essa capacitância a soma da autocapacitância empírica do enrolamento
@medhurst1947b com a estimativa para o terminal capacitivo isolado. Como o
reajuste da tomada restabelece a igualdade dos produtos LC em cada uma das
quatro associações, todas exibem as mesmas frequências modais sob condições
idênticas: sem perdas e adotando um coeficiente de acoplamento exploratório de
0,15, os modos situam-se em 185,05 kHz e 215,24 kHz, com separação de
30,19 kHz. Cabe observar que esse valor de $k$ foi utilizado apenas para
explorar o afastamento modal, sem correspondência direta com uma altura medida
do primário.

Por outro lado, quando se altera $C_p$ mantendo fixa a tomada do primário,
rompe-se a compensação entre capacitância e indutância que sustentava a
sintonia. A @fig-rlc-modos-dessintonia contrasta o comportamento das quatro
associações sob ressintonia com o caso em que se fixa a tomada calculada para
16S × 2P, no qual as configurações de três, quatro e cinco placas em paralelo
já apresentam separação modal em $k = 0$ na previsão sem perdas.

#abnt-figure(
  image("assets/resultados/modos-calculados.svg", width: 100%,
    alt: "Curvas modais calculadas. As quatro associações coincidem após ressintonia; com tomada fixa, três delas partem dessintonizadas."),
  title: [Frequências modais calculadas com ressintonia e com tomada fixa],
  source: [Elaboração própria (2026)],
) <fig-rlc-modos-dessintonia>

== Polos, amortecimento e fator de qualidade modal

Ao incorporar as perdas ao modelo, interessa conhecer tanto a frequência de
oscilação de cada modo quanto a rapidez com que sua amplitude decai. Mantendo
os termos resistivos na @eq-rlc-segunda-ordem e assumindo soluções
proporcionais a $e^(s t)$, a condição modal escreve-se como
$det(s^2 bold(L) + s bold(R) + bold(K)_C) = 0$, cuja expansão resulta no
polinômio característico de quarta ordem

$
  (L_p s^2 + R_p s + 1/C_p)(L_s s^2 + R_s s + 1/C_s) - M^2 s^4 = 0.
$ <eq-rlc-polinomio-polos>

As raízes desse polinômio coincidem com os autovalores de $bold(A)$, de forma
que cada par complexo conjugado corresponde a uma componente oscilatória de
frequência $f_(d,r) = omega_(d,r)/(2 pi)$, com taxa de amortecimento $alpha_r$
e fator de qualidade $Q_r$ definidos pela @eq-q-modal. Sempre que $alpha_r > 0$,
a envoltória dessa componente decai com constante de tempo $1/alpha_r$; no
limite sem perdas, $alpha_r$ anula-se e não há $Q_r$ finito, ao passo que
eventuais polos puramente reais representam respostas aperiódicas às quais não
se atribui frequência modal.

Como as correntes de cada modo acoplado circulam pelas duas malhas, ambos os
resistores participam da dissipação e determinam o valor de $Q_r$. Esse
comportamento difere do ensaio de determinação de $Q_s$ com a malha primária
aberta: desprezada a corrente residual no primário, a dinâmica reduz-se à de um
circuito RLC série isolado, ao qual se aplicam diretamente a
@eq-parametros-decaimento e a @eq-q-amortecimento com os parâmetros equivalentes
da configuração de medição.

== Respostas transitórias e transferência de energia

Embora os polos determinem as frequências e taxas de decaimento possíveis do
circuito, o peso com que cada modo aparece no transitório depende da excitação
aplicada. Na resposta livre, essa participação decorre diretamente do estado
inicial por meio da solução $bold(x)(t) = exp(bold(A)t) bold(x)(0)$. Em
particular, sob sintonia exata, ausência de perdas e energia inicial restrita
ao capacitor primário (@eq-rlc-estado-inicial), a tensão secundária assume a
forma fechada

$
  v_s(t) = eta V_0/2 sqrt(C_p/C_s)
    (cos(omega_- t) - cos(omega_+ t)),
$ <eq-rlc-tensao-secundaria-ideal>

na qual os batimentos resultam diretamente da superposição dos dois cossenos,
como indicado pela @eq-identidade-batimentos. Na presença de perdas, os dois
modos podem apresentar taxas de amortecimento distintas, o que deforma
gradualmente a envoltória dos batimentos. Além disso, o acoplamento e o estado
inicial condicionam a própria excitabilidade dos modos: se $k = 0$ e o
secundário parte descarregado e sem corrente, o pulso excita exclusivamente o
primário, mesmo que a matriz $bold(A)$ continue possuindo os polos das duas
malhas.

Enquanto os batimentos descrevem a evolução das formas de onda, o balanço de
energia permite separar a troca reversível entre as malhas da dissipação
resistiva. A energia eletromagnética total do circuito resulta da soma das
energias próprias de cada malha com o termo magnético mútuo:

$
  W = underbrace(q_p^2/(2 C_p) + L_p i_p^2/2, W_p)
    + underbrace(q_s^2/(2 C_s) + L_s i_s^2/2, W_s)
    + eta M i_p i_s.
$ <eq-rlc-energia-total>

Multiplicando cada equação de malha pela respectiva corrente e somando os
resultados, recupera-se a @eq-balanco-energia, que confirma a conservação de
$W$ na ausência de perdas e seu decrescimento estrito sob dissipação resistiva.
Entretanto, mesmo quando $W$ se conserva, a energia própria do secundário $W_s$
oscila continuamente; aplicando o mesmo procedimento apenas à segunda malha,
obtém-se a taxa instantânea de variação dessa parcela:

$
  dot(W)_s = -eta M i_s dot(i)_p - R_s i_s^2.
$ <eq-rlc-fluxo-secundario>

Na @eq-rlc-fluxo-secundario, o termo de acoplamento ora injeta, ora retira
energia de $W_s$ conforme seu sinal instantâneo, enquanto $-R_s i_s^2$ exprime
a dissipação local no secundário. Cumpre notar que, mesmo nos trechos em que o
acoplamento reduz $W_s$, a potência que deixa o secundário não aparece
integralmente em $W_p$ no mesmo instante, pois a parcela magnética mútua
também varia ao longo do ciclo.

Em decorrência dessas sucessivas trocas entre as malhas, a integral das
transferências acumuladas em um único sentido pode exceder a energia inicial
$E_0$ sem violar a conservação de energia. Na interpretação da
@fig-rlc-transitorio, torna-se essencial, portanto, distinguir esse fluxo
acumulado tanto do máximo instantâneo atingido por $W_s$ quanto da energia
total dissipada. Por fim, como o modelo descreve apenas o circuito equivalente
em regime linear, nenhuma dessas grandezas fornece diretamente a energia
dissipada em uma descarga no ar.

#abnt-figure(
  image("assets/modelagem/transitorio-sim2.svg", width: 100%,
    alt: "Tensões, correntes, energia, envoltória e erros para o caso 16S por 3P, com acoplamento de 0,15 e perdas representadas por fatores de qualidade fixos."),
  title: [Transitório simulado para 16S × 3P com $k = 0","15$ e fatores de qualidade isolados fixos],
  source: [Elaboração própria (2026)],
) <fig-rlc-transitorio>

== Implementação numérica e verificação de consistência

// Verificação algébrica: docs/verificacao-consistencia-mod32.md.
// Campanha e critérios: docs/transitorio-sim2.md e
// simulador-rs/resultados/sim2-consolidado-r2/relatorio.md.
Antes de empregar a formulação em espaço de estados como referência numérica,
confirmaram-se sua consistência dimensional, sua convergência ao limite
desacoplado e o atendimento exato ao balanço energético. Para comparar
quantitativamente as quatro variáveis de estado, que combinam cargas e
correntes de unidades distintas, reescalonaram-se as componentes em termos de
$q_r/sqrt(C_r)$ e $i_r sqrt(L_r)$ (com $r = p, s$), ambos expressos em raiz
quadrada de joule. Essa normalização energética evita que a diferença de
unidades distorça o peso relativo dos erros entre as variáveis.

Com essa métrica definida, confrontaram-se duas implementações independentes do
circuito equivalente, baseadas no método trapezoidal implícito com passo fixo
em Rust e no método trapezoidal com passo adaptativo no ngspice
@vogt2026-ngspice-manual-v47, tomando como referência a solução modal conferida
pela exponencial matricial e, nos casos sem perdas, pela solução LC sem
amortecimento. Como a energia total pode permanecer praticamente invariante
mesmo diante de erros de fase, a comparação foi efetuada ponto a ponto nos
mesmos instantes de tempo, sem qualquer deslocamento temporal para alinhar os
picos das formas de onda.

Para assegurar cobertura ampla das condições de projeto, a campanha de
verificação abrangeu 48 casos em janelas de 1 ms, combinando as quatro
associações capacitivas, quatro valores exploratórios de acoplamento ($k =$ 0;
0,05; 0,15 e 0,30) e três hipóteses de perdas. A influência da discretização
temporal foi examinada em um piloto de nove casos avaliados em três resoluções
sucessivas, reduzindo-se o passo fixo em Rust e o limite máximo do passo
interno no ngspice enquanto se mantinham fixas as tolerâncias deste último. Na
resolução aceita, o passo de referência correspondeu a 8.192 divisões do
período do modo mais rápido e atuou também como teto para o integrador
adaptativo.

Nessa resolução, os maiores erros de estado em relação à referência,
normalizados por $sqrt(2 E_0)$, atingiram 6,46 × 10⁻⁵ em Rust e 6,45 × 10⁻⁵ no
ngspice, ambos inferiores ao critério de 10⁻⁴ definido para a campanha. De modo
consistente, o maior resíduo relativo do balanço energético permaneceu abaixo
de 1,5 × 10⁻⁷ nas duas implementações, bem abaixo do limite de 10⁻⁵. No estudo
de refinamento ilustrado na @fig-rlc-convergencia, dividir o passo à metade
reduziu o erro por um fator próximo de quatro, confirmando a convergência de
segunda ordem esperada do método trapezoidal. Convém ressaltar que tanto essa
verificação quanto a do balanço energético validam apenas a integração numérica
do equivalente, enquanto sua aderência ao protótipo físico depende do confronto
com as medições experimentais.

#abnt-figure(
  image("assets/modelagem/convergencia-sim2.svg", width: 100%,
    alt: "Para os nove casos do piloto, o erro de estado diminui ao refinar o passo em Rust e no ngspice."),
  title: [Convergência temporal do circuito equivalente em Rust e no ngspice],
  source: [Elaboração própria (2026)],
) <fig-rlc-convergencia>

Complementarmente ao erro de trajetória no tempo, verificou-se a recuperação
das frequências e das taxas de amortecimento diretamente a partir dos sinais
simulados. Para garantir o mesmo intervalo de amostragem entre os dois códigos,
os traços do ngspice foram interpolados sobre a malha temporal uniforme gerada
em Rust; a regressão linear dos estados consecutivos forneceu então a matriz de
transição discreta, cujos autovalores foram convertidos em polos contínuos pelo
logaritmo dividido pelo passo de amostragem. Por basear-se exclusivamente nas
séries simuladas, o confronto com a @eq-rlc-polinomio-polos limitou-se aos
modos efetivamente excitados nos sinais, sem impor os polos analíticos ao
ajuste.

Em relação aos polos analíticos, o maior erro relativo nas frequências
estimadas foi de 5,54 × 10⁻⁸ nas duas implementações, muito inferior ao limite
de 10⁻⁴. Quanto às taxas de amortecimento, o erro relativo máximo nos casos com
perdas atingiu 4,00 × 10⁻⁷ ante o critério de 10⁻³, ao passo que, nos casos sem
perdas cuja taxa analítica é nula, o maior módulo estimado alcançou
5,03 × 10⁻⁴ s⁻¹, também bem abaixo do limite absoluto de 1 s⁻¹.

== Sensibilidade aos parâmetros e às perdas

// Base, intervalos e resultados: docs/sensibilidade-mod33.md.
Enquanto a verificação numérica confirma a precisão das soluções para entradas
fixas, o projeto exige avaliar como as previsões respondem a incertezas ou
variações nos parâmetros físicos. Para quantificar esse efeito em torno de um
ponto de operação, relacionam-se pequenas variações relativas de uma saída
positiva $y$ e de uma entrada $x$ pelo coeficiente de sensibilidade relativa

$
  S_x^y = x/y (partial y)/(partial x).
$ <eq-rlc-sensibilidade-relativa>

Sob sintonia exata, sem perdas e com $k > 0$, a diferenciação da
@eq-rlc-modos-gerais resulta no mesmo coeficiente local, igual a $-1/4$, para
ambos os modos diante da variação isolada de qualquer indutância ou
capacitância. Em relação ao coeficiente de acoplamento, entretanto, a
@eq-modos-sintonizados conduz a sensibilidades assimétricas entre os dois
ramos:

$
  S_k^(f_-) = -k/(2 (1 + k)), quad S_k^(f_+) = k/(2 (1 - k)).
$ <eq-rlc-sensibilidade-acoplamento>

Os sinais dessas derivadas mostram que, nessas condições ideais, o aumento de
$k$ reduz a frequência inferior e eleva a superior, com maior deslocamento
relativo no ramo mais alto. Para avaliar perturbações finitas de capacitância
sem alterar o acoplamento, fixou-se $k = 0","15$ a partir da configuração
sintonizada de cada associação do banco, preservando a tomada original do
primário em vez de ressintonizá-la e mantendo, nos casos com perdas, as
resistências em ohms do estado inicial.

Sob esse protocolo, o maior deslocamento relativo em módulo, considerando os
quatro bancos, os dois modos e os cenários com e sem perdas, atingiu 7,75% para
uma variação de ±20% em $C_s$ e 1,41% para uma variação de ±5% em $C_p$. Uma vez
que ambas as capacitâncias compartilham a mesma sensibilidade local no caso
ideal, a diferença entre esses máximos reflete principalmente a amplitude
distinta das faixas exploradas, as quais foram escolhidas para sondar a
resposta matemática do modelo e não representam as incertezas experimentais
tratadas no Capítulo 3.

Ao reduzir $C_s$ em 20% no cenário com perdas, a taxa de amortecimento do modo
inferior passou de 16,26 × 10³ para 24,31 × 10³ s⁻¹, aumento de 49,47% em
relação à condição sintonizada da mesma associação. Essa foi a maior variação
em módulo de $alpha$ nas perturbações individuais de indutância e capacitância.

Para investigar o impacto das perdas ao alternar entre as associações do banco
capacitivo, compararam-se duas hipóteses de atribuição das resistências. Na
primeira, adotaram-se fatores de qualidade isolados hipotéticos de 20 para o
primário e de 100 para o secundário, recalculando as resistências de cada
configuração pela @eq-q-amortecimento. Na segunda, conservaram-se nas demais
associações as resistências em ohms obtidas para o caso inicial de 16S × 2P.

Com o mesmo valor de $k$ e a sintonia restabelecida para cada banco, manter
constantes os fatores de qualidade isolados produziu respostas normalizadas
coincidentes entre as quatro associações. Em contraste, ao manter fixas as
resistências em ohms, a redução de $L_p$ necessária para ressintonizar os
bancos de maior capacitância elevou a razão $R_p/L_p$, fazendo o amortecimento
modal variar mesmo com a sintonia nominal preservada, como mostra o painel
direito da @fig-rlc-sensibilidade.

Nessa segunda hipótese, avaliou-se também o pico de energia própria transferida
ao secundário em $k = 0","15$. O máximo de $W_s$ na janela simulada atingiu
56,7% da energia inicial no banco de 41,25 nF e caiu para 31,9% no banco de
103,125 nF; ainda assim, como ambos partiram da mesma tensão $V_0$, o banco de
maior capacitância acumulava energia inicial superior e resultou em um pico
maior em joules no secundário, conclusão condicionada às resistências
hipotéticas e ao estado inicial assumidos.

#abnt-figure(
  image("assets/modelagem/sensibilidade-mod33.svg", width: 100%,
    alt: "À esquerda, frequências modais ao variar a capacitância secundária sem ressintonia e sem perdas. À direita, taxas de amortecimento ao trocar a associação do banco primário com ressintonia, sob fatores de qualidade fixos ou resistências fixas."),
  title: [Sensibilidade modal à capacitância secundária e às hipóteses de perdas],
  source: [Elaboração própria (2026)],
) <fig-rlc-sensibilidade>

Em síntese, como a capacitância efetiva e a dessintonia deslocam diretamente as
frequências previstas, qualquer discrepância frente ao protótipo exige
caracterizar o terminal capacitivo, o ambiente e o coeficiente de acoplamento
de maneira independente. Da mesma forma, diferenças nas taxas de decaimento
podem decorrer de como as perdas se repartem entre as malhas, demandando
medições de resposta livre nas configurações estabelecidas no Capítulo 3. Como
a interpretação desses dados depende de conhecer precisamente a montagem física
correspondente, o capítulo seguinte dedica-se ao dimensionamento e à construção
do protótipo.

= Projeto, dimensionamento e construção do protótipo

No modelo formulado no capítulo anterior, a frequência secundária nominal de
198,44 kHz foi obtida considerando-se um terminal capacitivo representado por
um anel idealizado, servindo de referência para dimensionar as tomadas do
enrolamento primário. Na implementação física do protótipo, a fonte de alta
tensão carrega o banco capacitivo da malha primária, cuja descarga é chaveada
pelo centelhador rotativo e transferida por acoplamento magnético ao
ressonador secundário encimado pelo terminal capacitivo. Este capítulo detalha
os requisitos práticos, a seleção dos subconjuntos, o dimensionamento analítico
e no JavaTC, bem como os registros de fabricação e integração mecânica e
elétrica que estabelecem a base de comparação com as medições de bancada.

== Requisitos de projeto e restrições práticas

A concepção do protótipo precisou atender a duas condições distintas de uso. Na
caracterização em baixa energia, a fonte de alta tensão permanece fisicamente
desconectada para permitir a medição isolada ou acoplada das malhas ressonantes;
já na demonstração funcional, o centelhador rotativo assume o chaveamento da
malha primária sob alta tensão. Para acomodar esses dois regimes, optou-se pela
separação física dos subconjuntos em compartimentos próprios, o que facilita a
identificação das ligações em cada ensaio e assegura acesso seguro para inspeção
e medição com o equipamento desenergizado.

Além da acessibilidade, o projeto incorporou recursos de ajuste voltados à
caracterização paramétrica. No circuito primário, a previsão de tomadas ao longo
da espiral permite ajustar a indutância de sintonia, enquanto calços
intercambiáveis nos apoios possibilitam variar a altura do primário em relação
ao secundário para alterar o acoplamento. Como deslocar o enrolamento pode
modificar capacitâncias parasitas e mudar a tomada altera o trecho ativo do
condutor, esses ajustes podem produzir efeitos combinados; de forma
complementar, a remoção do terminal capacitivo amplia o conjunto de
configurações disponíveis para caracterizar o secundário.

Por fim, o comprimento de descarga de aproximadamente 1 m foi estabelecido
apenas como meta complementar da demonstração funcional, sem ser utilizado para
dimensionar a potência da fonte, fixar limites operacionais ou validar o modelo
linear de ressonadores acoplados. A visão geral dos cinco estágios elétricos
concebidos para atender a esses requisitos, abrangendo os dois transformadores
da fonte, o dobrador de tensão, os canais de proteção de alta tensão, o tanque
primário com o acionamento isolado do centelhador rotativo e o ressonador
secundário, com o retorno de radiofrequência (RF) interligado ao mesmo ponto de
terra de proteção, encontra-se na @fig-prototipo-esquema-eletrico.

#abnt-figure(
  image("assets/projeto/esquema-funcional.svg", width: 100%,
    alt: "Esquema funcional completo do protótipo dividido em cinco blocos: fonte com dois MOTs, dobrador de tensão de 0,90 µF por ramo, proteção de alta tensão com SG_A e SG_B, tanque primário com centelhador rotativo SG1, acionamento isolado do motor e MMC modular, e secundário com terminal toroidal e retorno RF interligado ao ponto de terra comum de proteção (haste aterrada e escada metálica como contrapeso)."),
  title: [Esquema funcional de referência do protótipo],
  source: [Elaboração própria (2026)],
) <fig-prototipo-esquema-eletrico>

== Seleção e justificativa da fonte de alimentação

// Aquisição e caracterização: docs/cotacao-materiais.md e
// docs/ensaio-mots-t1-t2-2026-10-28.md.
Entre as alternativas avaliadas para carregar o banco capacitivo primário,
consideraram-se o transformador para letreiros de neon e o transformador de
forno de micro-ondas, denominado MOT, do inglês _microwave oven transformer_. A
disponibilidade de duas unidades usadas atribuídas ao modelo LG/DPC EBJ38621128
possibilitou caracterizá-las individualmente em bancada e adotar o par como
referência para o estudo de recarga. Embora a etiqueta de pelo menos um dos
exemplares indicasse alimentação de 220 V em 60 Hz, permaneceram sem
confirmação documental a identificação completa da segunda unidade e as
especificações do fabricante para regime de carga.

Para contemplar eventuais assimetrias entre os dois transformadores no estudo de
recarga, levantaram-se individualmente as resistências dos enrolamentos, a
relação de transformação e os parâmetros em ensaios a vazio e em curto-circuito.
As relações de transformação estimadas alcançaram 10,93 para T1 e 10,98 para T2,
enquanto a vazio, sob indicação de 221 V na entrada, registraram-se correntes de
4,70 A e 4,60 A e potências de 78 W e 65 W, respectivamente. No ensaio em
curto-circuito, o maior ponto de corrente indicado foi de 2 A, valor que reflete
apenas a condição atingida no levantamento individual e não define uma corrente
nominal de serviço. Ademais, os registros não abrangem medição direta da tensão
de saída em carga, ensaio conjunto dos dois transformadores nem qualificação
térmica ou dielétrica.

// Evolução, interfaces e escopo da fonte: docs/fechamento-cm-cp-modular-2026-11-02.md,
// docs/registro-projeto-referencia-sim3.md e eletrica/README-svg.md.
Em termos de topologia, o estudo da fonte evoluiu de um arranjo em corrente
alternada direta para a configuração de referência, na qual o par de MOTs
alimenta um dobrador de tensão de dois ramos acoplado ao tanque primário. Nas
faixas avaliadas na comparação de recarga, o emprego de capacitores de 1,00 µF
elevou os picos de corrente de entrada, razão pela qual se adotou o valor
nominal de 0,90 µF por ramo no dobrador; a suportabilidade efetiva desses
componentes e o desempenho da fonte integrada ao protótipo completo ainda
demandam verificação experimental.

Convém distinguir a função dos capacitores do dobrador, que integram a fonte de
recarga, da capacitância $C_p$, pertencente ao tanque ressonante primário. Essa
separação de estágios, assim como a alimentação independente do motor do
centelhador, encontra-se representada no esquema de projeto da
@fig-prototipo-esquema-eletrico, cuja correspondência integral com as ligações
físicas executadas permanece em aberto.

== Dimensionamento do secundário

Como o enrolamento secundário estabelece a frequência natural de referência em
torno da qual se sintoniza o circuito primário, seu dimensionamento condiciona
os demais parâmetros do protótipo. Nesta seção, descrevem-se inicialmente a
geometria, a bitola do fio e a contagem de espiras previstas e observadas na
montagem; em seguida, apresentam-se as estimativas analíticas de indutância e
autocapacitância confrontadas com a leitura preliminar em baixa frequência.

=== Geometria, fio e número de espiras

// Entradas de projeto e observações da montagem: docs/memoria-calculo-mod21.md
// e docs/caracterizacao-secundario-2026-11-22.md.
O enrolamento secundário consiste em uma única camada de fio de cobre esmaltado
Corfio AWG 26 (do inglês _American Wire Gauge_) enrolada sobre um tubo de
policloreto de vinila (PVC). No dimensionamento nominal, adotou-se um suporte de
100 mm de diâmetro externo com 1.100 espiras distribuídas ao longo de 500 mm de
altura, o que resulta em uma razão altura/diâmetro próxima de 5:1. Dividindo a
altura pelo número nominal de espiras, obtém-se um passo médio de 0,455 mm, que
aproxima o diâmetro externo do fio esmaltado em enrolamento justaposto sem
substituir a medição direta do lote; para o cobre nu dessa bitola, o catálogo do
fabricante especifica diâmetro de 0,404 mm @corfio-catalogo-esmaltados.

A partir desse passo nominal e do raio médio da trajetória helicoidal, estimou-se
um comprimento de aproximadamente 347 m de fio, desconsiderando sobras para
conexões e reserva, o que equivale a cerca de 0,40 kg de cobre. O mesmo modelo
geométrico forneceu uma resistência em corrente contínua próxima de 46 Ω a
20 °C, útil apenas como referência em baixa frequência, já que o amortecimento
em ressonância incorpora as demais parcelas de perdas discutidas na
fundamentação teórica.

Na conferência preliminar do enrolamento construído, observaram-se 505 mm de
altura ocupada e densidade local de 22 espiras por centímetro em um trecho
amostrado, valor que, extrapolado para toda a extensão, corresponderia a cerca
de 1.111 espiras. Entretanto, a circunferência externa informada sobre o
enrolamento, de 326 mm, indica um diâmetro próximo de 103,8 mm, superior aos
aproximadamente 100,9 mm esperados a partir de um tubo de 100 mm acrescido do
passo local. Essa divergência impede adotar um único diâmetro construído
definitivo; além disso, embora a telemetria do dispositivo enrolador apresentada
na seção de construção forneça uma estimativa independente baseada nos comandos
do motor, nenhum dos dois registros equivale a uma contagem física integral das
espiras. A @fig-prototipo-secundario mostra o enrolamento acabado.

#abnt-figure(
  image("assets/fotos/secundario.jpg", height: 7cm,
    alt: "Enrolamento secundário acabado sobre o tubo de PVC, com suporte superior e base."),
  title: [Enrolamento secundário após a fabricação],
  source: [Elaboração própria (2026)],
) <fig-prototipo-secundario>

=== Indutância e autocapacitância

Com base nas dimensões nominais definidas anteriormente, estimaram-se a
indutância e a autocapacitância do solenoide de camada única empregando a
expressão de Wheeler reproduzida por #cite(<denicolai2001>, form: "prose",
supplement: [p. 25]) e o coeficiente empírico de
#cite(<medhurst1947b>, form: "prose", supplement: [p. 84]), dados por

$
  L_W ["µH"] = frac(r_("pol")^2 N^2, 9 r_("pol") + 10 h_("pol")),
  quad C_M ["pF"] = K D_("cm"),
$ <eq-prototipo-secundario-nominal>

em que $N$ designa o número de espiras, $r_("pol")$ e $h_("pol")$ correspondem,
respectivamente, ao raio médio da trajetória e à altura enrolada em polegadas,
$D_("cm")$ é o diâmetro médio em centímetros e o fator $K$ é interpolado a
partir da razão altura/diâmetro. Aplicadas à geometria nominal, essas expressões
forneceram $L_W = 22","04$ mH e $C_M = 8","12$ pF; como o diâmetro e o número
de espiras do protótipo excedem as faixas experimentais investigadas por
Medhurst, o valor de 8,12 pF deve ser interpretado como uma extrapolação
empírica.

Em bancada, dispõe-se ainda de uma leitura preliminar de indutância igual a
22,392 mH, obtida com o medidor FNIRSI LC1020E a 1 kHz e 0,3 V eficaz. Convém
notar que a diferença entre essa indicação e a estimativa de Wheeler não define
a indutância efetiva em ressonância, assim como o fator de qualidade medido a
1 kHz não se confunde com o obtido pelo decaimento livre do secundário. Os
valores de capacitância inferida e de amortecimento em alta frequência são
analisados no Capítulo 6, enquanto o Apêndice C reúne as parcelas de incerteza
que puderam ser quantificadas com os registros disponíveis.

== Terminal capacitivo e ponto de descarga

Sobre o topo do secundário instala-se o terminal capacitivo, composto por um
anel de duto corrugado de alumínio associado a uma peça central metálica. Na
geometria nominal, o anel possui diâmetro externo de 500 mm e seção transversal
de 100 mm; a peça central de 300 mm, adotada em substituição à versão anterior
de 250 mm, coincide nominalmente com o diâmetro da abertura interna do toroide
ideal, embora o encaixe mecânico e a continuidade elétrica dependam da
conformação real do duto e do método de fixação.

Para o anel liso isolado, a expressão empírica reproduzida por
#cite(<denicolai2001>, form: "prose", supplement: [p. 26]) fornece cerca de
21,06 pF, valor que, somado aos 8,12 pF da autocapacitância do enrolamento,
origina a estimativa concentrada de 29,18 pF empregada no Capítulo 4. Como a
peça central foi concebida para integrar o mesmo corpo condutor, a capacitância
de um disco isolado não representa o efeito de sua instalação no interior do
toroide; ademais, essa estimativa analítica não contempla a altura do terminal
em relação ao enrolamento, as ligações internas nem a presença de objetos no
entorno.

De modo complementar, o ponto de descarga tem a função de estabelecer uma
região preferencial de intensificação do campo elétrico para o início das
descargas no terminal. Como sua instalação altera a geometria eletrostática do
topo, a presença ou ausência desse elemento precisa ser registrada também na
caracterização em baixa energia. A @fig-prototipo-terminal mostra o duto
corrugado e a peça metálica central que compõem o terminal construído.

#abnt-figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 6pt,
    align: center + horizon,
    image("assets/fotos/toroide-1.jpg", width: 100%,
      alt: "Vista superior do terminal toroidal com a peça metálica central."),
    image("assets/fotos/toroide-2.jpg", width: 100%,
      alt: "Vista oblíqua do duto corrugado e da junção com a peça central."),
  ),
  title: [Terminal capacitivo construído: duto toroidal e peça central],
  source: [Elaboração própria (2026)],
) <fig-prototipo-terminal>

== Dimensionamento do primário e faixa de sintonia

// Geometria, cálculo e orçamento: docs/previsoes-mod31.md;
// leituras preliminares: docs/registro-sintonia-2026-11-27.md.
O enrolamento primário de referência adota uma espiral plana de tubo de cobre
com diâmetro externo de 6,35 mm, abertura interna livre de 180 mm, vão de
6,35 mm entre espiras adjacentes e passo radial de 12,70 mm. Em relação ao
suporte do secundário de 100 mm, essa abertura proporciona um afastamento radial
nominal de 40 mm, observando-se que a suportabilidade dielétrica efetiva da
montagem depende também do acabamento superficial, da disposição dos condutores
e das condições elétricas de operação.

Fixada essa geometria, a indutância primária necessária para cada associação de
$C_p$ decorre diretamente da condição de sintonia estabelecida na
@eq-frequencias-desacopladas:

$
  L_(p "," "alvo") = frac(1, (2 pi f_(0 s))^2 C_p).
$ <eq-prototipo-indutancia-sintonia>

Para traduzir cada indutância-alvo em posição de tomada ao longo da espiral
contínua, empregou-se a aproximação para espiral plana apresentada por
#cite(<denicolai2001>, form: "prose", supplement: [p. 27-28]). A
@tab-prototipo-tomadas consolida as tomadas calculadas para a frequência
secundária nominal de aproximadamente 198,44 kHz, indicando os comprimentos
medidos ao longo da linha central do tubo. Caso todos os cerca de 9 m bobinados
fossem utilizados como trecho ativo, a indutância prevista alcançaria cerca de
31 µH, valor superior ao requerido em qualquer uma das quatro associações, o
que confirma que a sintonia nominal emprega apenas uma fração da espiral.

#[
  #set text(size: 10pt)
  #set table(inset: 4pt)
  #abnt-tabela(
    title: [Tomadas e comprimentos estimados para a sintonia nominal],
    source: [Elaboração própria a partir dos cálculos de dimensionamento (2026).],
    columns: (1.1fr, 1fr, 1fr, 1fr, 1.25fr, 1.25fr),
    table.hline(),
    table.header([Associação], [$C_p$ (nF)], [$L_p$ (µH)], [Voltas ativas], [Tubo ativo (m)], [Tubo após tomada (m)]),
    table.hline(),
    [16S × 2P], [41,25], [15,59], [6,71], [5,72], [3,28],
    [16S × 3P], [61,875], [10,40], [5,47], [4,40], [4,60],
    [16S × 4P], [82,5], [7,80], [4,73], [3,66], [5,34],
    [16S × 5P], [103,125], [6,24], [4,22], [3,18], [5,82],
    table.hline(),
  ) <tab-prototipo-tomadas>
]

O comprimento remanescente após cada tomada atua como margem geométrica de
sintonia e já se encontra incluído nos cerca de 9 m bobinados. Com 1 m para
conexões e reserva e mais 3 m de reserva adicional, o orçamento do primário
considera 13 m de tubo, estimados em R\$ 263,90. O anel de guarda acrescenta
cerca de 1,46 m curvados, sem incluir suas conexões. A @tab-apendice-bom
registra o custo do tubo pela metragem, sem frete nem acessórios.

Na caracterização preliminar por tomada, as leituras indicaram 3,7 µH em três
voltas, 6,1 µH em quatro voltas e 30,9 µH em 9,375 voltas, sem registro da
frequência de teste nem da compensação dos cabos nessa série. Posteriormente,
adotou-se a tomada de 3,5 voltas como referência de bancada para ensaiar o
primário com o banco capacitivo completo, posição que corresponde, na espiral
nominal, a cerca de 2,54 m de tubo ativo e 6,46 m bobinados restantes, com
indutância de 4,9 µH estimada por interpolação linear das leituras vizinhas e
não por medição direta.

Em contrapartida, a tomada de 4,22 voltas listada na @tab-prototipo-tomadas
corresponde à previsão analítica nominal para o banco completo. Na prática, a
posição efetiva de sintonia depende tanto da capacitância real do banco
interligado quanto da indutância total da malha primária, incluídas as
conexões. Na @fig-prototipo-primario, a tomada aparece sobre uma das espiras
internas, cercadas pelo anel de guarda.

#abnt-figure(
  image("assets/fotos/espiral-e-tomada.jpg", width: 76%,
    alt: "Vista oblíqua da espiral primária montada, com tomada, apoios brancos e anel de guarda externo."),
  title: [Espiral primária instalada, tomada de sintonia e anel de guarda],
  source: [Elaboração própria (2026)],
) <fig-prototipo-primario>

== Capacitor primário e centelhador rotativo

// Banco físico: mmc/agrupamento-capacitores.md e mmc/medicoes-placas-montadas.csv.
Para permitir a variação da capacitância do tanque sem substituir a espiral
primária de referência, projetou-se um banco de múltiplos capacitores,
denominado MMC, do inglês _multi-mini capacitor_. As 80 unidades CBB81, com
capacitância nominal anunciada de 0,33 µF, foram distribuídas em cinco placas
idênticas de 16 capacitores em série, resultando em uma capacitância nominal de
20,625 nF por placa; a associação de duas a cinco placas em paralelo gera
diretamente as quatro configurações listadas na @tab-prototipo-tomadas.

Na distribuição das peças entre as cinco placas, empregaram-se as medições
individuais dos capacitores para reduzir a dispersão entre os ramos. Como a
capacitância equivalente de uma associação em série é inversamente proporcional
à soma dos inversos das capacitâncias individuais, buscou-se equalizar essa
soma entre as cadeias. Após a montagem mecânica, as leituras das cinco placas
situaram-se entre 20,588 e 20,596 nF, registradas sem correspondência individual
por placa porque a ordem das medições não pôde ser vinculada à identificação
física de cada unidade.

A soma dessas cinco leituras, igual a 102,963 nF, fornece uma estimativa para a
capacitância do banco completo em paralelo, permanecendo pendente a medição
direta do conjunto já interligado. Ademais, a proximidade entre os valores
capacitivos das placas não assegura por si só perdas equivalentes nem divisão
uniforme de tensão entre os componentes durante os transitórios.

// Concepção mecânica: freecad/README.md, seção Rotative Spark Gap com motor 795.
O chaveamento da descarga do MMC sobre o enrolamento primário é realizado pelo
centelhador rotativo, cujo projeto mecânico prevê um motor de carcaça tipo 795
com eixo vertical e admite dois, quatro ou oito eletrodos fixos dispostos em
pares diametralmente opostos. Embora a velocidade de rotação determine o
intervalo mecânico entre aproximações dos eletrodos, a ocorrência efetiva de
ruptura depende também da tensão disponível no capacitor em cada passagem
@burnett-rotary. Por essa razão, quantificar a taxa real de disparos exige
medir as rupturas ocorridas em operação, além de identificar a geometria de
eletrodos adotada e a frequência de alinhamentos. A @fig-prototipo-mmc-rotativo
mostra duas vistas do centelhador construído.

#abnt-figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 6pt,
    align: center + horizon,
    image("assets/fotos/centelhador-superior.jpg", width: 100%,
      alt: "Vista dos eletrodos fixos e da haste móvel no centro do centelhador."),
    image("assets/fotos/centelhador-lateral.jpg", width: 100%,
      alt: "Vista lateral da placa, dos eletrodos e dos apoios do centelhador."),
  ),
  title: [Vistas da montagem do centelhador rotativo],
  source: [Elaboração própria (2026)],
) <fig-prototipo-mmc-rotativo>

== Dimensionamento no JavaTC

// Origem das entradas e das saídas:
// docs/calculos/resultados-sim1/javatc-13.6-campanha-awg26/README.md.
Como segunda referência de cálculo para as quatro associações do MMC, executou-se
uma campanha no JavaTC 13.6 empregando o secundário nominal de 1.100 espiras em
fio AWG 26, o terminal toroidal de 50 cm de diâmetro externo e seção de 10 cm e
a posição de referência entre os enrolamentos. O cenário simulou o ambiente a
25 °C sobre um plano condutor de 100 cm de raio, sem paredes nem teto, deixando
de fora a peça central metálica do terminal, o anel de guarda e as conexões
reais.

Nos quatro casos arquivados, alteraram-se apenas a capacitância primária, o
número de voltas ativas e o raio final correspondente à tomada. Além disso,
manteve-se desativado o ajuste automático de acoplamento sem informar valor-alvo,
o que preserva o coeficiente calculado para a geometria real inserida sem impor
$k$ nulo @javatc-surroundings @javatc-coupling-adjustment.

Na @tab-prototipo-javatc, conservaram-se exatamente as tomadas oriundas do
dimensionamento analítico, sem aplicar ressintonia automática para a frequência
secundária estimada pelo programa. Dessa maneira, os comprimentos ativos
coincidem com os da espiral e do orçamento apresentados na seção de
dimensionamento do primário, enquanto as indutâncias listadas correspondem aos
parâmetros equivalentes fornecidos pelo JavaTC.

#[
  #set text(size: 10pt)
  #set table(inset: 4pt)
  #abnt-tabela(
    title: [Frequências desacopladas e acoplamento estimados no JavaTC],
    source: [Elaboração própria a partir das quatro saídas arquivadas do JavaTC 13.6 (2026).],
    columns: (1.2fr, 1fr, 1fr, 1.2fr, 1.2fr, 0.8fr),
    table.hline(),
    table.header([Associação], [$L_p$ (µH)], [Tubo ativo (m)], [$f_(0 p)$ (kHz)], [$f_(0 s)$ (kHz)], [$k$]),
    table.hline(),
    [16S × 2P], [15,812], [5,72], [197,07], [221,13], [0,109],
    [16S × 3P], [10,593], [4,40], [196,58], [221,35], [0,108],
    [16S × 4P], [7,983], [3,66], [196,11], [221,63], [0,108],
    [16S × 5P], [6,416], [3,18], [195,67], [221,76], [0,107],
    table.hline(),
  ) <tab-prototipo-javatc>
]

Ao considerar a distribuição espacial de corrente e potencial ao longo do
enrolamento, o JavaTC estimou a capacitância secundária efetiva entre 23,20 e
23,49 pF, parâmetro que deve ser pareado exclusivamente com a indutância efetiva
em ressonância calculada pela ferramenta, e não com a indutância de baixa
frequência @javatc-ces @javatc-les. Em decorrência dessa capacitância menor, a
frequência secundária prevista superou os 198,44 kHz do modelo analítico
concentrado; consequentemente, mantendo as tomadas sintonizadas no cálculo
analítico, o JavaTC indicou frequências primárias inferiores às secundárias
para a geometria nominal.

Em separado da campanha geométrica, arquivou-se um cenário exploratório para a
fonte e o centelhador. Como os campos de alimentação foram preenchidos com um
equivalente auxiliar, os valores de tensão e comprimento de descarga ali
exibidos não descrevem a dinâmica do dobrador nem representam o desempenho
observado no protótipo.

== Consolidação dos parâmetros e previsões nominais

A referência analítica adotada no Capítulo 4 combina a indutância de 22,04 mH
com a autocapacitância de 8,12 pF para prever aproximadamente 376,2 kHz sem
terminal capacitivo; acrescentado o terminal de referência, a capacitância sobe
para 29,18 pF e a frequência prevista cai para 198,44 kHz, ao passo que o JavaTC
situou essa mesma configuração entre 221,13 e 221,76 kHz. Ainda que a referência
analítica tenha sido consolidada após o relato inicial de montagem do
secundário, seus parâmetros nominais foram preservados intactos nas comparações
posteriores, sem ajuste às medições elétricas.

// Caracterização preliminar: docs/caracterizacao-secundario-2026-11-22.md
// e docs/registro-sintonia-2026-11-27.md.
Em bancada, as frequências preliminares do secundário foram obtidas sob dois
arranjos distintos de medição. No registro de 22 de novembro de 2026, as
varreduras com a ponta de prova em contato direto com o topo indicaram picos de
206 kHz sem terminal e 165 kHz com terminal, configuração na qual a
capacitância de entrada da sonda integra o circuito medido.

Já na campanha de sintonia iniciada em 27 de novembro de 2026, as frequências
determinadas pelo mínimo de tensão na base atingiram 371 kHz sem terminal e
204 kHz com terminal. Embora o pesquisador tenha confirmado esses valores em
dias distintos, as datas exatas de cada repetição e as condições de retorno não
constam integralmente nos registros. Como os dois métodos impõem condições
diferentes de carregamento, suas séries permanecem separadas no Apêndice D, sem
alterar as previsões nominais arquivadas.

No levantamento da indutância mútua, as leituras obtidas por associação em
série oscilaram durante os ensaios e divergiram entre rodadas, chegando em uma
delas a produzir resultado incompatível com o limite físico do modelo passivo
para o coeficiente de acoplamento. As estimativas consolidadas na rodada de
dezembro, tanto por associação em série quanto pelo método aberto/curto,
encontram-se na @tab-resultados-acoplamento-altura; como a posição de
referência adotada na bancada não foi vinculada à geometria do simulador, os
valores obtidos no JavaTC e os valores exploratórios do Capítulo 4 são
apresentados separadamente.

== Construção e integração dos subconjuntos

A concretização do projeto descrito nas seções anteriores envolveu a fabricação
e a montagem coordenada dos principais subconjuntos eletromecânicos do
protótipo. A seguir, documentam-se o processo de enrolamento do secundário com
dispositivo automatizado, a montagem das placas do banco capacitivo junto à
impressão dos suportes estruturais e a integração mecânica dos compartimentos
no chassi de madeira.

=== Construção e uso do enrolador do secundário

// Fontes: coil-winding/README.md, coil-winding/mechanical/README.md
// e coil-winding/out/coil-winding.csv (SHA-256:
// 339b75ad2d187cc46a32a5aea7de931aaae95f998f0d21bf6f8e93badb12f9fb).
Para fabricar o secundário, desenvolveu-se o enrolador motorizado
_coil-winding_. Os suportes foram modelados no FreeCAD, impressos em 3D e
montados sobre uma base de madeira. O tubo de PVC apoia-se sobre rolamentos e
recebe a rotação de um motor de passo por meio de um acoplamento ao mandril.
A @fig-prototipo-enrolador mostra o dispositivo em uso, com o carretel de fio
ao lado da base e o enrolamento parcialmente concluído.

O motor foi comandado por um ESP32-S3 com firmware em Rust, que permitia
ajustar a velocidade, pausar o movimento e inverter o sentido de giro. A guia
do fio avançava manualmente ao longo do tubo. O registro em vídeo reúne
quatro trechos do enrolamento e omite as pausas e os ajustes intermediários.

Ao término do processo, a última amostra do arquivo de telemetria indicou
aproximadamente 1.100,10 voltas líquidas comandadas e 3.545 s de movimento
acumulado. A estimativa de voltas foi obtida dividindo o saldo de pulsos de
comando por 6.400 pulsos por volta, em acionamento direto. Como essa contagem
não detecta eventuais perdas de passo ou escorregamento entre o motor e o
tubo, o registro é compatível com a meta de 1.100 espiras, mas não resolve a
diferença em relação às 1.111 espiras extrapoladas da densidade local.

#abnt-figure(
  image("assets/fotos/enrolador-secundario.jpg", width: 84%,
    alt: "Enrolador construído para o projeto, com motor de passo, mandril, apoios do tubo, carretel de cobre e computador."),
  title: [Enrolador motorizado construído para a fabricação do secundário],
  source: [Elaboração própria (2026)],
) <fig-prototipo-enrolador>

=== Montagem das placas e fabricação dos suportes

// Fontes: mmc/agrupamento-capacitores.md, mmc/medicoes-placas-montadas.csv,
// freecad/mmc-cinco-suportes.md e freecad/primario-fdm.md.
As cinco placas do banco capacitivo foram montadas agrupando os 80 capacitores
segundo o mapa detalhado no Apêndice B e registrando individualmente a
capacitância de cada placa após a fixação com parafusos. Essa verificação
intermediária permitiu conferir o equilíbrio entre os ramos antes de tratar o
banco como uma única capacitância equivalente no projeto.

A @fig-prototipo-fabricacao-mmc mostra as placas de circuito impresso
durante a fabricação e o banco montado com os capacitores.

#abnt-figure(
  grid(
    columns: (auto, auto),
    column-gutter: 6pt,
    foto-painel(image("assets/fotos/fabricacao-placas-mmc.jpg", height: 6.7cm,
      alt: "Placas de circuito impresso do MMC durante a fabricação, antes da instalação dos capacitores."), [(a) Fabricação das placas]),
    foto-painel(image("assets/fotos/mmc-montado.jpg", height: 6.7cm,
      alt: "Cinco placas com os capacitores instalados, distribuídas sobre o piso circular."), [(b) Banco montado]),
  ),
  title: [Fabricação das placas de circuito impresso e montagem do MMC],
  source: [Elaboração própria (2026)],
) <fig-prototipo-fabricacao-mmc>

Para alojar o MMC na estrutura, a revisão mecânica de 18 de novembro de 2026
introduziu um suporte central e quatro periféricos, modelados para fabricação
por deposição fundida (FDM) em dimensões compatíveis com uma mesa de impressão
de 220 × 220 mm e preservando o contorno curvo junto à base sem necessidade de
emendas. Na região superior do chassi, o modelo do primário prevê apoios
independentes para a espiral de cobre e para o anel de guarda. Cabe observar
que esses registros documentam a geometria de fabricação, permanecendo sujeitos
à confirmação o material empregado, a identificação e os parâmetros de
impressão das peças efetivamente instaladas.

=== Integração mecânica

// Fontes: freecad/README.md, docs/registro-caracterizacao-2026-12-06.md
// e planejamento/acompanhamento.yml (CON.2.6).
O conjunto mecânico foi modelado no FreeCAD por projeto assistido por
computador (CAD), organizando a fonte de alimentação, o centelhador rotativo e
o banco capacitivo em compartimentos sobrepostos abaixo dos enrolamentos. A
revisão documentada utiliza quatro discos circulares interligados por colunas
de madeira de 28 mm de diâmetro e 150 mm de comprimento nos três vãos, enquanto
a seção superior posiciona o primário em torno do secundário sobre apoios que
permitem variar sua altura mediante calços.

A @fig-prototipo-integracao registra a montagem do secundário sobre o piso
superior, ainda sem a espiral, e a distribuição dos subconjuntos com a
estrutura montada. As vistas permitem localizar a fonte, o centelhador e o
MMC, embora não mostrem todo o percurso das ligações elétricas.

#abnt-figure(
  grid(
    columns: (auto, auto),
    column-gutter: 6pt,
    foto-painel(image("assets/fotos/secundario-base-primario.jpg", height: 7cm,
      alt: "Secundário instalado no piso superior com os apoios, ainda sem a espiral de cobre."), [(a) Piso superior antes da espiral]),
    foto-painel(image("assets/fotos/montagem-1.jpg", height: 7cm,
      alt: "Protótipo montado mostrando os compartimentos empilhados, o primário e o toroide."), [(b) Subconjuntos instalados]),
  ),
  title: [Etapa intermediária e integração mecânica dos subconjuntos],
  source: [Elaboração própria (2026)],
) <fig-prototipo-integracao>

== Proteções, estrutura e aterramento de radiofrequência

// Referência elétrica: eletrica/README-svg.md;
// proteção: docs/safety-gap-canais-2026-11-13.md e docs/disjuntor-caixa-controle-2026-11-13.md.
// Retorno RF: docs/aterramento-secundario-referencias-2026-11-12.md;
// reconsulta dirigida de Denicolai, De Queiroz e Lau em 08/12/2026.
Em complemento ao arranjo mecânico, a revisão elétrica define as interfaces de
proteção e as referências de aterramento do protótipo, separando o centelhador
rotativo principal dos dois canais de proteção vinculados à referência local do
circuito de alta tensão. Como essa topologia suprimiu o canal diferencial único
presente em versão anterior, a coordenação entre os dois canais precisa ser
verificada experimentalmente, uma vez que a simples alteração no desenho não
assegura equivalência de proteção.

No que se refere às malhas de aterramento, o condutor de proteção (PE) destina-se
à proteção das massas metálicas, enquanto a referência local de alta tensão
(`G_AT`) e o retorno de RF da base do secundário atendem,
respectivamente, às correntes do circuito de alta tensão e às correntes do
ressonador. No modelo de #cite(<denicolai2001>, form: "prose", supplement: [p. 61-62]),
a corrente na base do secundário corresponde à soma das correntes de
deslocamento pelas capacitâncias externas distribuídas do enrolamento ao plano
de terra. Essa descrição explicita o fechamento do circuito pelo acoplamento
capacitivo com o ambiente, mesmo na ausência de uma descarga que alcance um
alvo.

O retorno pode utilizar um contrapeso condutor, cuja capacitância distribuída
ao ambiente fornece um caminho para a corrente de alta frequência.
#cite(<queiroz2006>, form: "prose", supplement: [p. 1, 5]) descreve essa solução e
relata o compartilhamento do contrapeso com o aterramento do transformador de
neon e do circuito primário. Outro precedente de retorno comum encontra-se em
#cite(<wasatonic2013>, form: "prose", supplement: [p. 61-62]), que conecta a base do
secundário e o anel de guarda a um bloco central de terra. Esses relatos
documentam arranjos de construção, sem estabelecer a conformidade da proteção
elétrica da instalação utilizada neste trabalho.

Quanto às conexões, #cite(<lau-design>, form: "prose", supplement: [item 9])
recomenda reduzir o comprimento do condutor de retorno para limitar sua
indutância e discute o uso de um trajeto RF próprio para reduzir a circulação
dessas correntes pela fiação da rede. O autor também apresenta o contrapeso
como alternativa à haste. A recomendação de terra dedicado nesse relato não
é adotada como justificativa para remover o PE das massas ou manter eletrodos
isolados da equipotencialização da instalação.

Na montagem final ensaiada, adotou-se um ponto de terra comum reunindo o terra
de proteção, a referência local de alta tensão e o retorno de RF da base do
secundário, com uma haste de aterramento associada a uma escada metálica
empregada como contrapeso (@fig-prototipo-esquema-eletrico). A ligação de
aterramento foi feita com condutor de cobre nu. A escada também constituiu o
alvo das descargas, conforme discutido no Capítulo 6. Assim, o ensaio
operacional corresponde à configuração conjunta de haste e contrapeso; o
funcionamento observado não permite quantificar separadamente a contribuição
de cada elemento para o retorno RF.

Mesmo com essas funções reunidas em um ponto comum, as impedâncias dos trajetos
dependem da frequência e da geometria das conexões. A continuidade elétrica em
corrente contínua, por si só, não caracteriza a impedância do retorno RF nem
comprova a proteção contra faltas. Como em uma das condições de alimentação
relatadas havia 220 V entre fases sem condutor PE da rede predial, permanece
necessário registrar a ligação executada em cada ensaio e verificar sua
integração com as proteções da instalação. A descrição da haste e do contrapeso
não substitui essa verificação.

Na fiação de alta tensão da fonte de recarga, utilizou-se cabo de 10 mm² com
dupla isolação. O projeto distingue essa fiação, as derivações dos centelhadores
de proteção e a malha de alta frequência que interliga o MMC, o enrolamento
primário e o centelhador rotativo. Os condutores dessa malha estão sujeitos à
corrente pulsada e às perdas em radiofrequência.

== Montagem final conforme construída e alterações de projeto

A transição do projeto nominal à montagem física incorporou modificações tanto
elétricas quanto mecânicas. No acionamento do tanque primário, o centelhador
estático inicial foi substituído pelo centelhador rotativo; na fonte de
recarga, o arranjo original em corrente alternada direta deu lugar ao dobrador
de tensão. No plano mecânico, a substituição da peça central
alterou a geometria do terminal capacitivo, enquanto a adoção dos cinco
suportes independentes redefiniu o alojamento das placas do MMC. A ficha final
conforme construída deverá vincular integralmente essas revisões aos
componentes instalados e aos desenhos correspondentes.

A @fig-prototipo-as-built registra a montagem final em ambiente interno e
externo. Os alcances das descargas dirigidas ao alvo são discutidos no
Capítulo 6. As fotografias documentam a configuração mecânica visível; o
regime de alimentação e as ligações executadas durante o ensaio não estão
integralmente identificados nesses registros.

#abnt-figure(
  grid(
    columns: (auto, auto),
    column-gutter: 6pt,
    foto-painel(image("assets/fotos/montagem-2.jpg", height: 8cm,
      alt: "Vista do protótipo concluído em ambiente interno."), [(a) Vista em ambiente interno]),
    foto-painel(image("assets/fotos/montagem-3.jpg", height: 8cm,
      alt: "Vista do protótipo concluído em ambiente externo, com cabos visíveis junto à base."), [(b) Vista em ambiente externo]),
  ),
  title: [Montagem final do protótipo em duas vistas],
  source: [Elaboração própria (2026)],
) <fig-prototipo-as-built>

= Resultados e discussão

Este capítulo confronta as previsões nominais e os recálculos baseados em
entradas medidas com os registros obtidos em bancada, abrangendo os parâmetros
passivos, o dimensionamento no JavaTC, as varreduras de ressonância sob
diferentes condições de carregamento, as estimativas de acoplamento por altura
e o decaimento livre do secundário. Apresentam-se ainda o registro exploratório
do conjunto acoplado em baixa energia e, separadamente, os resultados do ensaio
operacional com o centelhador rotativo, encerrando-se a discussão com a análise
dos erros relativos, das limitações do orçamento de incerteza e do domínio de
adequação do modelo linear.

== Parâmetros previstos, construídos e medidos

// Fontes: docs/memoria-calculo-mod21.md, docs/caracterizacao-secundario-2026-11-22.md,
// mmc/agrupamento-capacitores.md e docs/registro-sintonia-2026-11-27.md.
No ressonador secundário, a expressão nominal de Wheeler forneceu 22,04 mH para
o suporte de 100 mm, altura enrolada de 500 mm e 1.100 espiras de fio AWG 26.
Na caracterização preliminar com o medidor FNIRSI LC1020E a 1 kHz em
representação série @fnirsi-lc1020e-product, as indicações variaram entre
22,366 mH a 0,1 V eficaz e 22,399 mH a 0,6 V eficaz, adotando-se 22,392 mH a
0,3 V eficaz como leitura preliminar de referência. Nessa mesma frequência, a
resistência série indicada situou-se entre 47,34 e 47,65 Ω, valor próximo dos
cerca de 46 Ω estimados em corrente contínua a 20 °C, ao passo que o fator de
qualidade indicado de 2,95 decorreu simplesmente da baixa reatância indutiva de
140,7 Ω a 1 kHz, sem representar o amortecimento em radiofrequência.

Parte da diferença entre os 22,04 mH previstos e os 22,392 mH medidos pode ser
atribuída às dimensões reais do enrolamento construído, cujo levantamento
preliminar registrou 505 mm de altura ocupada, densidade local de 22 espiras
por centímetro (aproximadamente 1.111 espiras por extrapolação) e circunferência
externa de 326 mm, ainda pendente de reconciliação com o diâmetro do suporte.
Embora uma leitura posterior isolada tenha indicado 24,7 mH, a ausência de
confirmação quanto à presença do terminal, à frequência de teste e ao
isolamento de caminhos paralelos levou a preservá-la apenas no registro de
campanha, mantendo-se 22,392 mH como referência.

No banco capacitivo primário (MMC), cada placa com 16 capacitores CBB81 de
0,33 µF em série possui capacitância nominal de 20,625 nF, o que origina as
quatro associações nominais de 41,25; 61,875; 82,5 e 103,125 nF. O agrupamento
baseado nas medições individuais das 80 peças conduziu a 20,5765 nF calculados
por placa e 102,883 nF para as cinco cadeias em paralelo ideal. Após a montagem
mecânica com parafusos, as leituras das cinco placas ficaram entre 20,588 e
20,596 nF, apresentando média de 20,5926 nF e amplitude total de apenas 8 pF
(0,039% da média). Somando essas leituras individuais das placas, obtêm-se
102,963 nF para a associação 16S × 5P, valor 0,16% abaixo do nominal de
103,125 nF, sem medição direta do banco já interligado.

Para o enrolamento primário, mantém-se como referência geométrica comum a
espiral plana de Arquimedes com abertura interna livre de 180 mm, tubo de cobre
de 6,35 mm de diâmetro externo, vão livre de 6,35 mm entre espiras, passo
radial de 12,70 mm e folga radial nominal de 40 mm em relação ao secundário de
100 mm. Nessa geometria, as tomadas nominais de 6,71; 5,47; 4,73 e 4,22 voltas
(correspondentes a 15,59; 10,40; 7,80 e 6,24 µH) empregam cerca de 5,72; 4,40;
3,66 e 3,18 m de tubo ativo, restando de 3,28 a 5,82 m como margem geométrica
de sintonia. A extensão nominal de 9 m bobinados corresponde a 9,378 voltas
e 31,04 µH por Wheeler. A última tomada da série de bancada, de 9,375 voltas,
corresponde a 8,996 m na espiral nominal. O orçamento do primário considera
1 m para conexões e reserva e mais 3 m de reserva adicional, totalizando
13 m (R\$ 263,90), além dos 1,46 m curvados do anel de guarda, sem suas
conexões. Essas metragens são estimativas para orçamento.

Na série preliminar levantada por tomadas com o FNIRSI LC1020E, na qual não
foram registradas a frequência de teste nem a compensação dos cabos, as
indicações evoluíram de 0,3 µH em uma volta e 1,9 µH em duas voltas até 3,7 µH
em três voltas, 6,1 µH em quatro voltas e 30,9 µH em 9,375 voltas. Quando
confrontadas com a aproximação contínua de Wheeler (3,22 µH em três voltas,
5,62 µH em quatro voltas e 31,02 µH em 9,375 voltas), as leituras das tomadas
intermediárias situaram-se cerca de 0,1 a 0,5 µH acima do cálculo. Esse desvio
assume maior peso relativo nas tomadas curtas, como na referência posterior de
bancada de 3,5 voltas, em que a interpolação linear das leituras fornece
4,9 µH ante 4,33 µH por Wheeler. Nessa posição, a integral de arco da espiral
nominal fornece cerca de 2,54 m de tubo ativo e 6,46 m bobinados restantes.
Sem registro da compensação dos cabos, não foi possível separar a indutância
residual das garras e conexões do erro próprio da fórmula empírica de
Wheeler, distinção considerada na
@fig-resultados-indutancia-tomadas ao separar o ponto interpolado das leituras
diretas e das tomadas simuladas.

Nas primeiras tentativas de estimar $M$ e $k$ pela associação em série
(@eq-k-serie), adotou-se a tomada de 3,5 voltas como referência de cálculo.
Como $L_p$ é alguns milhares de vezes menor que $L_s$, a determinação de $M$
depende de resolver uma diferença muito pequena entre as duas ligações. Em uma
primeira rodada a 1 kHz, marcada por forte oscilação do mostrador, as leituras
de 22,5 e 22,8 mH forneceriam formalmente $abs(M) =$ 75 µH e $k approx$ 0,23,
mas a soma $L_"conc" + L_"op" =$ 45,3 mH superou $2(L_p + L_s) approx$ 44,79 mH
em 0,51 mH, produzindo um resíduo maior do que a própria diferença de 0,3 mH
usada no numerador. Em verificação posterior, as leituras informadas (22,45 a
22,50 mH e 22,35 mH) inverteram a ordem entre as ligações, conduzindo a $k$
condicional entre 0,075 e 0,113; já na rodada em que se registraram
$L_s =$ 24,7 mH, $L_p =$ 6,8 µH e associações de 31,2 a 31,4 mH e de 25,6 a
25,7 mH, a média afastou-se de $L_p + L_s$ e a razão formal resultou em $k > 1$,
valor incompatível com indutores lineares passivos.

// Leituras 09 a 13 em docs/registro-sintonia-2026-11-27.md.
Na retomada das medições em dezembro, as quatro leituras na posição inicial
resultaram em $abs(M) approx$ 40 µH e $k approx$ 0,10. Elevando-se o primário
em 6 mm e 20 mm a partir dessa referência, as diferenças entre as ligações em
série corresponderam a 39 µH e cerca de 46 µH, resultando em coeficientes
calculados de 0,099 e 0,117 quando empregada a indutância primária da posição
inicial; contudo, a cota absoluta, as condições exatas de medição e a dispersão
entre repetições não foram confirmadas nessa etapa.

// Leituras 15 a 18 e revisão 2026-12-06-r01 da CAR.4.
Por fim, na rodada consolidada em dezembro, obtiveram-se estimativas de $k$ nas
alturas relativas de 0, +20 e +30 mm tanto pela associação em série quanto pelo
método aberto/curto (@tab-resultados-acoplamento-altura), cujas leituras brutas
constam na @tab-apendice-leituras-acoplamento. Ambos os métodos indicaram
crescimento monotônico do acoplamento com a elevação do primário; entretanto, a
falta de identificação da tomada utilizada e de um registro separado do retorno
à posição inicial limita a avaliação de repetibilidade, além de impedir o
vínculo direto dessas alturas à geometria nominal do JavaTC. A
@tab-resultados-parametros sintetiza o conjunto de parâmetros passivos
previstos e medidos.

#[
  #set text(size: 10pt)
  #set par(justify: false)
  #set table(inset: 4pt)
  #abnt-tabela(
    title: [Síntese dos parâmetros passivos previstos e das leituras preliminares de bancada],
    source: [Elaboração própria a partir dos registros de projeto e de caracterização preliminar (2026).],
    columns: (1.1fr, 1fr, 1.15fr, 1.25fr, 1.3fr),
    table.hline(),
    table.header([Grandeza], [Referência analítica], [JavaTC 13.6], [Registro preliminar], [Situação]),
    table.hline(),
    [$L_s$ (mH)], [22,04], [22,202 ($L_"dc"$); 22,056 ($L_"es"$, 2P)], [22,392 (1 kHz, 0,3 V)], [Valor de referência; avaliação parcial no Apêndice C],
    [$C_s$ sem terminal (pF)], [8,12], [Não avaliado na grade 2P a 5P], [8,22 (ajustada a 371 kHz)], [Inferida a partir da frequência e de $L_s$],
    [$C_s$ com terminal (pF)], [29,18], [23,20 a 23,49 ($C_"es"$)], [27,18 (ajustada a 204 kHz)], [Parâmetro ajustado; falta peça central no modelo],
    [$C_p$ em 16S × 5P (nF)], [103,125], [103,125 (entrada)], [102,963 (soma das 5 placas)], [Sem medição direta do banco interligado],
    [$L_p$ por tomada (µH)], [15,59 a 6,24 (2P a 5P)], [15,812 a 6,416 (2P a 5P)], [3,7 (3 v.); 6,1 (4 v.); 30,9 (9,375 v.)], [Compensação não registrada; 3,5 v. por interpolação],
    [$k$ (adimensional)], [0 a 0,30 (exploratório)], [0,107 a 0,109 (geometria nominal)], [0,066 a 0,133 (série); 0,089 a 0,115 (aberto/curto)], [Sem correspondência com a geometria nominal],
    table.hline(),
  ) <tab-resultados-parametros>
]

#abnt-figure(
  image("assets/resultados/indutancia-primaria.svg", width: 100%,
    alt: "Indutância primária por tomada: curva de Wheeler, leituras do medidor, quatro pontos do JavaTC e interpolação a 3,5 voltas."),
  title: [Indutância primária prevista por Wheeler, calculada no JavaTC e medida por tomada],
  source: [Elaboração própria (2026)],
) <fig-resultados-indutancia-tomadas>

#abnt-tabela(
  title: [Estimativas de acoplamento por altura relativa do primário],
  source: [Elaboração própria a partir das leituras 15 a 18 da revisão CAR.4 r01 (2026).],
  columns: (1.1fr, 1.3fr, 1fr, 1.2fr),
  table.hline(),
  table.header([Altura (mm)], [$abs(M)$ por série (µH)], [$k$ por série], [$k$ por aberto/curto]),
  table.hline(),
  [0], [25,75], [0,066], [0,089],
  [+20], [47,25], [0,121], [0,105],
  [+30], [52,50], [0,133], [0,115],
  table.hline(),
) <tab-resultados-acoplamento-altura>

== Comparação do dimensionamento analítico com JavaTC

// Fontes: docs/registro-projeto-referencia-sim3.md e
// docs/calculos/resultados-sim1/javatc-13.6-campanha-awg26/comparacao-quatro-configuracoes.md.
A comparação controlada entre o dimensionamento analítico e o JavaTC 13.6
manteve fixas as tomadas de 6,71; 5,47; 4,73 e 4,22 voltas nas quatro
associações do MMC, todas pertencentes à mesma espiral plana de 180 mm de
abertura livre, tubo de cobre de 6,35 mm de diâmetro externo, vão livre de
6,35 mm e folga radial de 40 mm. Aos cerca de 9 m bobinados somam-se, para
orçamento, 1 m para conexões e reserva e mais 3 m de reserva adicional,
totalizando 13 m (R\$ 263,90) antes do anel de guarda. Para os mesmos trechos
ativos de cerca de 5,72; 4,40;
3,66 e 3,18 m, aos quais restam margens bobinadas de 3,28 a 5,82 m, o JavaTC
calculou indutâncias primárias de 15,812; 10,593; 7,983 e 6,416 µH, valores de
1,40% a 2,86% superiores aos obtidos pela adaptação contínua de Wheeler
(15,593; 10,396; 7,797 e 6,237 µH). Como a ferramenta não foi configurada para
ressintonizar automaticamente o primário, esse pequeno aumento de indutância
reduziu as frequências desacopladas primárias de 198,44 kHz para a faixa de
197,07 a 195,67 kHz.

No secundário, a boa concordância entre as indutâncias contrastou com uma
diferença acentuada na capacitância equivalente. Enquanto a indutância de baixa
frequência do JavaTC ($L_"dc" =$ 22,202 mH) ficou apenas 0,72% acima da
previsão de Wheeler (22,043 mH) @javatc-ldc e a indutância série efetiva em
ressonância no caso 16S × 2P ($L_"es" =$ 22,056 mH) diferiu em somente +0,06%
@javatc-les, a capacitância secundária efetiva calculada pelo programa situou-se
entre 23,20 e 23,49 pF @javatc-ces, de 19,51% a 20,49% abaixo da soma
concentrada de 29,18 pF resultante da autocapacitância de Medhurst (8,12 pF) e
do anel isolado (21,06 pF). Pela @eq-frequencias-desacopladas, essa capacitância
efetiva menor elevou a frequência secundária prevista de 198,44 kHz para o
intervalo de 221,13 a 221,76 kHz (+11,43% a +11,75%), fazendo com que as
tomadas sintonizadas no modelo analítico passassem a apresentar $f_(0 p) < f_(0 s)$
no JavaTC, com dessintonia entre 10,88% e 11,77% em relação à própria $f_(0 s)$
da ferramenta. A @fig-resultados-analitico-javatc reúne essas frequências e
capacitâncias para as quatro associações.

Essa divergência origina-se do modo como cada formulação trata a distribuição
de carga e potencial ao longo do ressonador. Ao somar duas expressões empíricas
deduzidas para corpos isolados, o cálculo analítico ignora a blindagem
eletrostática mútua entre o topo do enrolamento e o toroide, a influência do
plano condutor de 100 cm de raio e o perfil não uniforme de tensão nas espiras.
Com efeito, mesmo substituindo os 21,06 pF do anel livre pela capacitância
efetiva atribuída ao terminal no caso 2P pelo JavaTC (19,31 pF)
@javatc-topload-effective e preservando os 8,12 pF de Medhurst, a soma de
27,43 pF ainda excederia os 23,49 pF de $C_"es"$, evidenciando que a interação
eletrostática altera conjuntamente as contribuições do enrolamento e do
terminal.

A formulação distribuída explica igualmente a discreta variação de $f_(0 s)$
(de 221,13 para 221,76 kHz) e de $k$ (de 0,109 para 0,107) entre 2P e 5P à
medida que muda o trecho ativo do primário. Em captura visual complementar do
perfil axial produzida na ferramenta, a corrente reduziu-se de cerca de 16,9 A
na base para 14,9 A no topo, sem anular-se na extremidade carregada pelo
terminal; esse gráfico permanece apenas como evidência qualitativa por falta do
arquivo de entrada e da normalização correspondente. Por fim, como ambos os
modelos nominais omitiram a peça central metálica de 300 mm, o anel de guarda e
as conexões reais, a comparação restringe-se estritamente às geometrias nominais
arquivadas.

#abnt-figure(
  image("assets/resultados/analitico-javatc.svg", width: 100%,
    alt: "Frequências e capacitâncias nominais das quatro associações do MMC. O JavaTC prevê frequência secundária maior e capacitância secundária menor que o modelo LC."),
  title: [Frequências desacopladas e capacitância do secundário nos modelos nominais],
  source: [Elaboração própria (2026)],
) <fig-resultados-analitico-javatc>

== Comparação das frequências analíticas, simuladas e medidas

// Fontes: docs/previsoes-mod31.md, simulador-rs/resultados/sim2-consolidado-r2/relatorio.md,
// docs/caracterizacao-secundario-2026-11-22.md e docs/registro-sintonia-2026-11-27.md.
Antes de confrontar o modelo com os dados de bancada, a verificação cruzada
entre as soluções analíticas e as simulações numéricas confirmou que a
integração temporal não introduz desvios apreciáveis nas frequências do
equivalente de quatro estados. Nos 732 pontos sem perdas avaliados na varredura
paramétrica, as raízes fechadas da @eq-rlc-modos-gerais coincidiram com os
autovalores da matriz de estados com erro relativo máximo de 2,22 × 10⁻¹⁵; de
forma consistente, na campanha transitória de 48 casos, a regressão da matriz de
transição discreta aplicada às trajetórias em Rust e no ngspice recuperou as
frequências amortecidas dos polos da @eq-rlc-polinomio-polos com erro relativo
máximo de 5,54 × 10⁻⁸, sob erro normalizado de estado inferior a 6,46 × 10⁻⁵.
Verificada a exatidão numérica do equivalente, as diferenças observadas frente
à bancada passam a depender da correspondência entre a montagem física, a
instrumentação e as hipóteses do modelo.

As medições de ressonância do secundário, sintetizadas na
@tab-resultados-frequencias, foram conduzidas por dois métodos distintos de
varredura, cuja diferença reflete o efeito do carregamento instrumental
@voitkans2014 @craven2014 aliado às particularidades de cada arranjo de
captação. Na campanha de 22 de novembro de 2026, com a ponta 10× conectada
diretamente ao topo do secundário, os picos de tensão localizaram-se em 206 kHz
sem terminal e 165 kHz com terminal. Ensaios auxiliares com um divisor
resistivo de 99,5 kΩ entre 100 e 300 kHz estimaram em cerca de 14 pF (faixa de
sensibilidade de 13 a 15 pF) a capacitância acrescentada por esse arranjo de
sonda. Somando 14 pF aos 29,18 pF nominais com $L_s =$ 22,4 mH, o modelo LC
prevê 161,8 kHz para o conjunto com terminal, resultado próximo dos 165 kHz
medidos em contato, enquanto a subtração desses 14 pF da capacitância
equivalente inferida do pico fornece cerca de 203 kHz (de 199 a 206 kHz). Sem
o terminal, entretanto, adicionar 14 pF aos 8,17 pF estimados por Medhurst
prevê 225,9 kHz diante dos 206 kHz observados, e a subtração simples conduz a
aproximadamente 299 kHz (de 288 a 312 kHz), sinalizando que um único capacitor
em paralelo não capta integralmente os efeitos distribuídos e de retorno quando
a capacitância própria do ressonador é pequena. Na mesma etapa, leituras
exploratórias com a ponta atuando como antena sem contato oscilaram entre 395 e
415 kHz conforme o afastamento, sem estabilização.

Na campanha iniciada em 27 de novembro de 2026, a varredura baseada no mínimo
de tensão na base, executada sem sonda ligada ao topo @wasatonic2013
@evr-secondary-resonant-frequency, indicou 371 kHz sem terminal e 204 kHz com
terminal. Sem terminal, essa leitura aproximou-se tanto da previsão analítica
nominal de 376,2 kHz quanto do recálculo atualizado de 372,1 kHz obtido com
$L_s =$ 22,4 mH e altura de 505 mm. Com o terminal instalado, os 204 kHz
situaram-se muito próximos da estimativa corrigida da sonda (cerca de 203 kHz)
e em posição intermediária entre o cálculo analítico nominal (198,44 kHz) e a
faixa prevista pelo JavaTC sem a peça central metálica (221,13 a 221,76 kHz).
As imagens da @fig-apendice-bancada-instrumentos ilustram a redução da
amplitude do sinal observado perto do mínimo de tensão.
Embora o pesquisador tenha confirmado essas frequências em dias distintos, a
distorção relatada na localização do mínimo e o registro incompleto da
amplitude e do resistor de excitação restringem a quantificação de sua
incerteza.

De forma separada, com o secundário removido e o MMC completo ligado à tomada
de 3,5 voltas, relatou-se uma ressonância de 204 kHz para o tanque primário.
Considerando a soma de 102,963 nF das cinco placas montadas, o modelo LC
requer uma indutância efetiva próxima de 5,91 µH para produzir essa frequência,
valor que constitui uma inferência a partir da própria ressonância medida; por
outro lado, a estimativa de 200,8 kHz calculada com 6,1 µH refere-se à tomada
de 4 voltas e, portanto, não foi empregada no cálculo do erro relativo da
leitura a 3,5 voltas (cujos comprimentos e folgas na espiral nominal constam na
seção de parâmetros passivos). Para evitar confusão entre os circuitos, a
@fig-resultados-frequencias apresenta separadamente os dois registros de
204 kHz, acompanhados das previsões LC do secundário sob as condições de
captação analisadas.

#[
  #set text(size: 10pt)
  #set par(justify: false)
  #set table(inset: 4pt)
  #abnt-tabela(
    title: [Frequências do secundário previstas, corrigidas e medidas em caráter preliminar],
    source: [Elaboração própria a partir dos cálculos nominais e dos registros de 22/11/2026 e 27/11/2026.],
    columns: (1.1fr, 1fr, 1.1fr, 1.05fr, 1.2fr, 1.05fr),
    table.hline(),
    table.header([Configuração], [Analítico nominal (kHz)], [Atualizado com $L_s =$ 22,4 mH (kHz)], [JavaTC 13.6 (kHz)], [Pico com sonda no topo / corrigido (kHz)], [Mínimo na base (kHz)]),
    table.hline(),
    [Sem terminal], [376,2], [372,1], [Não arquivado], [206 / ≈299], [371],
    [Com terminal], [198,44], [196,9], [221,13 a 221,76], [165 / ≈203], [204],
    table.hline(),
  ) <tab-resultados-frequencias>
]

#abnt-figure(
  image("assets/resultados/frequencias-desacopladas.svg", width: 100%,
    alt: "Frequências por circuito e condição de medição. Os 204 kHz do secundário com terminal e do tanque primário aparecem em linhas distintas."),
  title: [Frequências dos circuitos desacoplados por condição de medição],
  source: [Elaboração própria (2026)],
) <fig-resultados-frequencias>

== Separação modal prevista e tentativa de caracterização experimental

// Fontes: docs/previsoes-mod31.md, docs/registro-sintonia-2026-11-27.md e
// docs/revisao-caracterizacao-impacto-car3-2026-11-27.md.
No modelo sintonizado sem perdas ($f_0 =$ 198,44 kHz), a referência analítica e
numérica comum às quatro associações do MMC evidencia o afastamento progressivo
e assimétrico dos ramos modais à medida que $k$ varia de 0 a 0,30
(@fig-rlc-modos-dessintonia). Nessa faixa, a separação $Delta f = f_+ - f_-$
evolui de 0 kHz em $k = 0$ para 9,94 kHz em $k =$ 0,05, alcança 30,19 kHz em
$k =$ 0,15 (185,05 e 215,24 kHz) e atinge 63,14 kHz em $k =$ 0,30 (174,05 e
237,19 kHz), com deslocamento mais pronunciado no ramo superior, conforme
previsto pela @eq-rlc-sensibilidade-acoplamento. Em cenários sem ressintonia,
como na grade do JavaTC ou na variação de $C_p$ com tomada fixa, os dois ramos
já partem afastados em $k = 0$, o que torna indispensável medir $k$ de maneira
independente em cada altura de calço antes de atribuir a separação experimental
entre picos ou polos ao acoplamento magnético.

Nos ensaios exploratórios em bancada, montou-se um arranjo de baixa tensão com
pré-carga do MMC e chaveamento por MOSFET IRLZ44N para tentar observar a
resposta livre do conjunto acoplado sem acionar o centelhador. Na
@fig-resultados-transitorio-acoplado, o primeiro canal
mostrou uma oscilação de radiofrequência com amplitude inicialmente elevada
seguida de decaimento, enquanto o segundo canal cresceu ao longo dos ciclos
iniciais até atingir um máximo e decair mais lentamente. Embora esse padrão
seja qualitativamente compatível com a excitação primária e a transferência
inicial de energia ao secundário, a ausência de escalas legíveis de tempo e
tensão, de exportação numérica dos pontos e de confirmação simultânea do sinal
de porta do MOSFET impediu o ajuste das senoides amortecidas e a comprovação de
que a resposta registrada fosse estritamente livre.

#abnt-figure(
  image("assets/fotos/transitorio-acoplado.jpg", width: 77%,
    alt: "Tela do osciloscópio no ensaio acoplado: o traço amarelo decai após o início, enquanto o azul cresce nos primeiros ciclos e depois decai."),
  title: [Registros dos dois canais na tentativa de medir a resposta do conjunto acoplado],
  source: [Elaboração própria (2026)],
) <fig-resultados-transitorio-acoplado>

Por sua vez, a varredura de frequência do sistema acoplado não pôde ser
executada porque o retorno de RF previsto para a base do secundário não estava
disponível no local do ensaio. Assim, embora a campanha tenha produzido as
estimativas preliminares de $k$ por altura por associação em série e pelo
método aberto/curto, a ausência de medição experimental das duas frequências
manteve a curva de separação modal em função de $k$ restrita às previsões
analíticas e numéricas.

== Decaimento livre, amortecimento e fator de qualidade

// Fontes: docs/sensibilidade-mod33.md, docs/q-entalhe-e-medicao-mk-2026-11-27.md e
// docs/caracterizacao-metodos-referencias-2026-11-27.md.
A interpretação das perdas do protótipo parte da distinção entre grandezas
medidas em baixa frequência e parâmetros de amortecimento em ressonância. Os
valores de $R approx$ 47,5 Ω e $Q approx$ 2,95 indicados a 1 kHz pelo LC1020E
resultam apenas da razão entre uma reatância de 140,7 Ω e uma resistência ainda
próxima daquela em corrente contínua, não representando o comportamento próximo
de 200 kHz. Na ressonância do secundário, a reatância indutiva excede 27 kΩ,
enquanto os efeitos pelicular e de proximidade, as perdas dielétricas no
suporte de PVC, a radiação e o acoplamento com estruturas vizinhas elevam a
resistência efetiva acima do valor em corrente contínua @craven2014; como
referência estritamente computacional para a bobina idealizada ao ar livre, o
JavaTC estimou $Q_s$ entre 255 e 257 @javatc-q.

Nas simulações do conjunto acoplado apresentadas no Capítulo 4 em $k =$ 0,15,
observou-se também que o amortecimento dos modos depende de como as resistências
variam entre as associações do MMC. Ao manter fixos os fatores de qualidade
isolados hipotéticos ($Q_p = 20$ e $Q_s = 100$) com ressintonia, as quatro
configurações compartilharam as mesmas taxas de decaimento, $alpha_- =$
16,26 × 10³ s⁻¹ e $alpha_+ =$ 22,00 × 10³ s⁻¹. Em contraste, ao conservar fixas
as resistências em ohms derivadas de 16S × 2P, a menor indutância $L_p$ exigida
em 16S × 5P elevou a razão $R_p / L_p$ e deslocou essas taxas para
36,57 × 10³ s⁻¹ e 49,53 × 10³ s⁻¹, reduzindo de 56,7% para 31,9% a fração
máxima da energia inicial transferida para $W_s$.

// Registro e fotos: docs/calculos/resultados-car4/2026-12-06-r01/.
No registro de decaimento do secundário (@fig-resultados-ringdown), seis
ciclos entre os cursores de pico forneceram uma frequência amortecida de
199,3 kHz. Ao combinar os picos e vales da @tab-apendice-cursores-ringdown,
obtiveram-se amplitudes pico a pico de 432 e 220 mV. Admitindo que representem
o mesmo decaimento exponencial, o cálculo detalhado no Apêndice D resultou
em $alpha approx 2","23 times 10^4$ s⁻¹ e $Q approx 28$.

A estimativa é exploratória: os dois vales registraram 34 mV, apesar da queda
dos picos, e não se confirmou que as duas capturas correspondessem à mesma
aquisição. Sem a forma de onda digital, não foi possível verificar a validade
do modelo de decaimento de um único modo. O resistor de excitação permaneceu
conectado, e seu valor e a configuração exata do terminal durante a captura
não foram confirmados. Essas limitações impedem o confronto direto com o $Q_s$
calculado no JavaTC. Na tentativa com o conjunto acoplado, os registros também
não permitiram extrair $alpha_-$ e $alpha_+$ pela @eq-q-modal.

Avaliou-se ainda a extração de $Q_s$ do secundário isolado no domínio da
frequência como alternativa complementar. Embora #cite(<denicolai2001>, form:
"prose", supplement: [p. 63-64]) estime $Q_s$ a partir da largura em meia
amplitude de um pico isolado ($sqrt(3) f_0 / Delta f$), descontando a
impedância do gerador em seu modelo série, essa fórmula não se aplica
diretamente ao mínimo de tensão na base adotado por #cite(<wasatonic2013>,
form: "prose", supplement: [p. 28-30]). Nesse entalhe de tensão, a largura da
curva reflete o circuito carregado pela resistência externa de excitação
($R_s + R_e$) e exige definir o corte quadrático entre o patamar fora da
ressonância e o mínimo, sob excitação senoidal livre de distorção. Além disso,
em qualquer método baseado na largura de banda de uma ressonância isolada, as
frequências de corte $f_L$ e $f_H$ delimitam um único modo e não se confundem
com os modos acoplados $f_-$ e $f_+$.

#abnt-figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 6pt,
    foto-painel(image("assets/fotos/decaimento-picos.jpg", width: 100%,
      alt: "Captura do decaimento com cursores nos picos de 466 e 254 mV."), [(a) Cursores nos picos]),
    foto-painel(image("assets/fotos/decaimento-vales.jpg", width: 100%,
      alt: "Captura do decaimento com cursores nos vales a 10,02 e 40,33 microssegundos."), [(b) Cursores nos vales]),
  ),
  title: [Registros oscilográficos para estimar o decaimento do secundário],
  source: [Elaboração própria (2026)],
) <fig-resultados-ringdown>

== Efeitos do terminal capacitivo e do ponto de descarga

// Fontes: docs/caracterizacao-secundario-2026-11-22.md, docs/registro-sintonia-2026-11-27.md
// e docs/calculos/resultados-sim1/javatc-13.6-campanha-awg26/comparacao-quatro-configuracoes.md.
As duas séries preliminares de varredura confirmaram a queda acentuada da
frequência de ressonância provocada pela instalação do terminal de duto
corrugado de alumínio com peça central metálica. Na série obtida pelo mínimo de
tensão na base, a inclusão do terminal reduziu a frequência de 371 kHz para
204 kHz (−167 kHz, ou −45,0%), retração próxima da queda relativa de 47,3%
prevista pela referência analítica nominal (de 376,2 para 198,44 kHz).
Convertendo essas duas leituras em capacitâncias equivalentes mediante
$C_s = 1 / ((2 pi f)^2 L_s)$ com $L_s =$ 22,392 mH, obtêm-se parâmetros
ajustados de 8,22 pF sem terminal e 27,18 pF com terminal, o que equivale a um
acréscimo efetivo de 18,96 pF. Na série por contato direto no topo, por sua
vez, o pico deslocou-se de 206 kHz para 165 kHz (−19,9%), variação relativa
menor porque a capacitância da ponta de prova já se encontrava em paralelo com
o enrolamento; descontados os 14 pF estimados para a sonda com $L_s =$ 22,4 mH,
a capacitância corrigida com terminal (27,54 pF, correspondente a cerca de
203 kHz) aproximou-se estreitamente dos 27,18 pF inferidos pelo mínimo na base.

O acréscimo efetivo de cerca de 19,0 pF atribuído ao terminal montado situou-se
abaixo dos 21,06 pF previstos para um toroide liso isolado de 500 × 100 mm,
mesmo na presença da peça central metálica de 300 mm. Esse comportamento é
coerente com a blindagem eletrostática parcial entre a face inferior do
terminal e as espiras superiores de alto potencial, efeito que também se
manifestou na capacitância efetiva de 19,31 pF calculada pelo JavaTC para o
anel sem peça central @javatc-topload-effective. Conforme estabelecido no
Capítulo 3, todavia, os valores de 8,22 e 27,18 pF representam parâmetros
ajustados a partir das frequências medidas e não constituem validação
independente dessas mesmas leituras, além de permanecerem condicionados à
verificação da continuidade elétrica entre o fio superior, a peça central e o
duto corrugado.

// Frequências da revisão 2026-12-06-r01 da CAR.4.
Na comparação realizada em dezembro (@fig-resultados-terminal-breakout), a
ressonância medida passou de 204 kHz com o toroide isolado para 203 kHz após a
instalação do ponto de descarga (_breakout_) e para 188 kHz com a adição de um
fio longo. Embora a redução de 1 kHz (0,49% frente ao toroide sozinho) tenha
sido observada na instalação do ponto de descarga, os registros não permitem
determinar se essa diferença supera a incerteza do ensaio. Já a queda de 16 kHz
(7,84%) produzida pelo fio longo é coerente com o aumento da capacitância
efetiva introduzido por uma extensão condutora, fenômeno descrito por
#cite(<wasatonic2013>, form: "prose", supplement: [p. 28-30]); como o
comprimento exposto e a orientação do fio não foram registrados, não se
quantificou a contribuição de cada fator. Cabe notar ainda que o fio metálico
não reproduz o carregamento elétrico de uma descarga ativa no ar e que não se
realizou comparação de amortecimento entre essas configurações.

#abnt-figure(
  image("assets/resultados/terminal-breakout.svg", width: 100%,
    alt: "Toroide sozinho: 204 kHz. Com ponto de descarga: 203 kHz. Com fio longo: 188 kHz, 7,84% abaixo da referência."),
  title: [Variação da frequência do secundário com ponto de descarga e com fio longo],
  source: [Elaboração própria (2026)],
) <fig-resultados-terminal-breakout>

== Erros relativos, incertezas e análise das discrepâncias

// Fontes: docs/comparacao-ana1.md e docs/sensibilidade-mod33.md.
A @tab-resultados-discrepancias sintetiza as diferenças absolutas e os erros
relativos calculados segundo a @eq-erro-relativo-metodos, adotando
$Delta x = x_"prev" - x_"med"$ e a leitura de bancada no denominador. Para a
indutância do secundário em baixa frequência, tomando como referência a leitura
de 22,392 mH a 1 kHz, os erros relativos alcançaram −1,56% para a estimativa
nominal de Wheeler e −0,85% para $L_"dc"$ do JavaTC, confronto que mantém a
mesma definição de baixa frequência nas três abordagens.

Nas varreduras do secundário pelo mínimo de tensão na base, as previsões
nominais do modelo LC apresentaram desvios de +1,41% sem terminal e −2,72% com
terminal. Ao atualizar o cálculo sem terminal com $L_s =$ 22,4 mH e altura de
505 mm, o desvio reduziu-se para +0,30%; com terminal, porém, atualizar apenas
a indutância mantendo os 29,18 pF nominais ampliou o módulo do erro para 3,50%.
Nos ensaios por contato direto no topo, a inclusão dos 14 pF estimados para a
sonda no modelo LC resultou em erros de +9,64% sem terminal e −1,92% com
terminal, reforçando que a representação do carregamento por uma única
capacitância concentrada em paralelo deteriora-se justamente na condição sem
terminal, quando a capacitância da sonda supera a autocapacitância estimada do
enrolamento.

Por sua vez, a faixa de 221,13 a 221,76 kHz prevista pelo JavaTC situou-se de
17,13 a 17,76 kHz acima dos 204 kHz medidos com terminal (+8,40% a +8,71%
tomando a varredura pela base como referência). Essa diferença compara cenários
geometricamente distintos, já que o modelo nominal do simulador não contempla a
peça central metálica de 300 mm nem reproduz a disposição exata do primário e
do ambiente da bancada. No caso do MMC, tanto o valor nominal de 103,125 nF
quanto os 102,883 nF calculados pelo agrupamento individual dos capacitores
ficaram próximos da soma das cinco placas montadas (102,963 nF), com desvios de
+0,16% e −0,08%, respectivamente, ressaltando-se que essa soma não substitui a
medição direta do banco interligado.

Os dados reunidos na @tab-resultados-discrepancias não permitiram aplicar o
critério formal de compatibilidade $abs(Delta x) <= U_(Delta x)$, razão pela
qual o Apêndice C limita-se a documentar as parcelas quantificáveis conforme o
GUM @jcgm100-2008. Com efeito, nem a variação de 0,033 mH observada entre
níveis de tensão no LC1020E nem a amplitude de 8 pF entre as placas do MMC
substituem a propagação combinada pela @eq-incerteza-combinada das parcelas do
tipo A (repetibilidade sob configuração fixa) e do tipo B (exatidão
especificada, resolução, compensação de cabos e carregamento residual). Pelo
mesmo motivo, os deslocamentos obtidos no Capítulo 4 caracterizam a
sensibilidade do modelo. Nas perturbações individuais de ±5% em $L_p$, $L_s$
e $C_p$ ou de ±20% em $C_s$, os máximos em módulo foram de 7,75% na frequência
modal e de 49,47% em $alpha$, ambos para uma redução de 20% em $C_s$, sem
ressintonia. No cenário geométrico, um deslocamento de ±1/8 de volta na tomada
produziu variação máxima de 1,62% na frequência modal. Essas variações não
equivalem à incerteza expandida das medições. Além disso, sempre que uma previsão
atualizada compartilha entradas medidas como $L_s$ ou $C_p$, o cálculo de
$U_(Delta x) = k_"abr" u_c(Delta x)$ precisa incorporar a covariância entre
previsão e medição; diante da ausência dos dados necessários para completar
esse orçamento, os erros relativos são apresentados sem barras de incerteza
expandida.

Em particular, no recálculo atualizado do secundário, a propagação isolada da
parcela instrumental condicional de $L_s$ contribui com cerca de 0,33 kHz sem
terminal e 0,18 kHz com terminal para a incerteza-padrão das frequências
previstas. Embora a comparação entre os desvios obtidos com e sem a sonda no
topo evidencie o peso das condições de captação, esses valores parciais não
quantificam o carregamento residual, a incerteza na localização do mínimo na
varredura nem as diferenças construtivas entre a geometria nominal e a montada.

#[
  #set text(size: 10pt)
  #set par(justify: false)
  #set table(inset: 4pt)
  #abnt-tabela(
    title: [Diferenças e erros relativos preliminares por grandeza e condição de ensaio],
    source: [Elaboração própria a partir dos registros de projeto e das leituras de caracterização (2026).],
    columns: (1.4fr, 1.35fr, 0.85fr, 0.85fr, 0.75fr, 0.75fr),
    table.hline(),
    table.header([Grandeza e condição], [Origem da previsão], [$x_"prev"$], [$x_"med"$], [$Delta x$], [$e_x$ (%)]),
    table.hline(),
    table.cell(rowspan: 2)[$L_s$ série a 1 kHz (mH)], [Wheeler nominal], [22,043], [22,392], [−0,349], [−1,56],
    [JavaTC nominal ($L_"dc"$)], [22,202], [22,392], [−0,190], [−0,85],
    table.cell(rowspan: 2)[Mínimo na base, sem terminal (kHz)], [LC nominal], [376,22], [371], [+5,22], [+1,41],
    [LC atualizado], [372,11], [371], [+1,11], [+0,30],
    table.cell(rowspan: 2)[Mínimo na base, com terminal (kHz)], [LC nominal], [198,44], [204], [−5,56], [−2,72],
    [LC atualizado], [196,86], [204], [−7,14], [−3,50],
    [Pico no topo, sem terminal (kHz)], [LC atualizado com sonda], [225,86], [206], [+19,86], [+9,64],
    [Pico no topo, com terminal (kHz)], [LC atualizado com sonda], [161,83], [165], [−3,17], [−1,92],
    table.hline(),
  ) <tab-resultados-discrepancias>
]

== Influência do centelhador rotativo e desempenho de descarga

// Fontes: docs/calculos/resultados-sim1/cenario-exploratorio-fonte-rotativo-6000rpm.md,
// docs/registro-sintonia-2026-11-27.md e docs/registro-taxa-disrupcao-ope22.md.
Na operação em alta tensão, a atenção desloca-se das frequências naturais dos
ressonadores para a cadência de excitação imposta pelo centelhador rotativo. Na
geometria nominal dotada de quatro pares diametrais de eletrodos fixos e duas
pontas móveis, cada alinhamento de par fecha o circuito por dois vãos de ar em
série, produzindo oito oportunidades de disparo por volta. Para a referência
exploratória de 6.000 rpm, obtêm-se 800 oportunidades por segundo, espaçadas de
1,25 ms entre si, com uma janela geométrica de aproximação estimada em
509,3 µs; convém ressaltar que essa janela representa apenas o intervalo de
proximidade mecânica, e não a duração efetiva da condução, além de basear-se em
uma rotação não confirmada sob carga.

O intervalo decorrido entre disparos efetivos limita o tempo disponível para a
recarga do capacitor, ao passo que a tensão alcançada no instante da ruptura
fixa a energia inicial do tanque segundo a @eq-energia-inicial. No cenário
exploratório registrado no JavaTC, adotou-se uma alimentação auxiliar de
9.600 V eficazes e 250 mA para representar um teto ideal próximo de 13,6 kV de
pico e potência aparente hipotética de 2.400 VA. Para a associação de 41,25 nF,
o programa estimou tensão de disparo de 7.409 V (54,58% do teto de referência),
equivalente a 1,13 J, ou cerca de 29,8% dos 3,80 J correspondentes à carga
plena, acompanhada de uma estimativa empírica de 188,9 cm de comprimento de
descarga. Por derivarem de um equivalente auxiliar de alimentação, esses
números não representam a dinâmica real do dobrador de tensão nem o desempenho
efetivo do protótipo.

No ensaio operacional em alta tensão, conduzido exclusivamente com o banco
capacitivo completo (associação 16S × 5P, de 103,125 nF nominais e 102,963 nF
pela soma das cinco placas, na faixa de 100 nF) no dia seguinte à ocorrência de
chuvas sob temperatura ambiente relatada de 21 °C e umidade relativa de 94%, o
retorno de RF do secundário foi ligado ao mesmo ponto de terra de proteção,
constituído por uma haste aterrada associada à escada metálica usada como
contrapeso e alvo. Após o ajuste da tomada do primário, obtiveram-se descargas
recorrentes contra a escada a 110 cm e descargas ocasionais até 115 cm, maior
distância observada. A @fig-resultados-descargas-escada reúne registros
visuais desse ensaio, incluindo quadros em que a descarga atinge a escada e
quadros em que se ramifica sem contato visível com o alvo.

#abnt-figure(
  grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 5pt,
    image("assets/fotos/descarga-escada-02.jpg", width: 100%,
      alt: "Quadro com descarga que alcança a escada."),
    image("assets/fotos/descarga-escada-03.jpg", width: 100%,
      alt: "Quadro com canal luminoso intenso junto à escada."),
    image("assets/fotos/descarga-escada-06.jpg", width: 100%,
      alt: "Quadro com descarga curvada entre o terminal e a escada."),
    image("assets/fotos/descarga-escada-04.jpg", width: 100%,
      alt: "Descarga com ramificações e sem contato visível com a escada."),
    image("assets/fotos/descarga-escada-05.jpg", width: 100%,
      alt: "Ramificações da descarga acima e abaixo do canal principal."),
    image("assets/fotos/descarga-escada-07.jpg", width: 100%,
      alt: "Descarga ramificada que se estende em direção à escada."),
  ),
  title: [Descargas no ensaio operacional com escada metálica como alvo],
  source: [Elaboração própria (2026)],
) <fig-resultados-descargas-escada>

Não foram realizados ensaios operacionais com associações reduzidas do MMC
(duas a quatro placas em paralelo), de modo que o efeito prático de diminuir
$C_p$ sobre a recarga, as perdas no centelhador e o alcance das descargas não
foi avaliado em bancada. Embora o alcance recorrente tenha superado a meta
complementar de cerca de 1 m na configuração com alvo, esses números expressam
apenas a distância horizontal até a escada. As imagens não têm escala
aferida para confirmar a distância de cada quadro, medir o trajeto luminoso
ou estimar o alcance de descargas livres ao ar. Como as repetições por
distância não foram contabilizadas, a frequência das ocorrências foi
descrita qualitativamente.

Nos registros de áudio amostrados a 48 kHz, o espectro de energia revelou as
componentes dominantes de repetição listadas na
@tab-resultados-cadencia-rotativo, acompanhadas por uma modulação próxima de
60 Hz nos dois ajustes do controlador de velocidade (dimmer). A frequência
observada no ajuste de 50% correspondeu a 52,5% da registrada em 100%; caso
essas componentes reflitam diretamente a cadência de alinhamento de oito
oportunidades por volta, elas equivaleriam a cerca de 2.990 e 5.690 rpm,
valores próximos das referências de 3.000 e 6.000 rpm, embora a velocidade do
eixo não tenha sido medida diretamente durante as gravações.

#[
  #set text(size: 10pt)
  #set table(inset: 4pt)
  #abnt-tabela(
    title: [Cadência acústica e taxa de janelas ativas nos dois ajustes do dimmer],
    source: [Elaboração própria a partir dos áudios do ensaio operacional (2026).],
    columns: (0.8fr, 1fr, 1.2fr, 1.4fr),
    align: (left, center, center, center),
    table.hline(),
    table.header([Ajuste], [Pico acústico (Hz)], [Mediana (janelas ativas/s)], [Faixa a ±3 dB (janelas ativas/s)]),
    table.hline(),
    [50%], [398,44], [161,2], [104 a 226],
    [100%], [759,06], [351,6], [194 a 512],
    table.hline(),
  ) <tab-resultados-cadencia-rotativo>
]

A classificação dos períodos de áudio como ativos forneceu estimativas
exploratórias da ordem de 160 disparos por segundo a 50% e de 350 disparos por
segundo a 100%, sob a hipótese de ocorrência de exatamente um disparo por
janela ativa e nenhum nas demais. O deslocamento dos limiares em ±3 dB avalia a
sensibilidade desse critério sem configurar um intervalo de confiança formal,
pois reflexões acústicas podem classificar erroneamente a janela seguinte como
ativa, enquanto rupturas de menor intensidade podem permanecer abaixo do limiar.

De modo complementar, os vídeos em câmera lenta apresentaram 22 grupos de
clarões a 50% e 23 grupos a 100% ao longo de 6,13 s de reprodução sob o limiar
de brilho adotado, resultando em uma componente óptica dominante de 3,75 Hz no
tempo de reprodução em ambos os ajustes. O modo _Super Slow-mo_ da Samsung pode
reproduzir o registro 32 vezes mais devagar e, dependendo da configuração,
aplicar interpolação digital de 480 para 960 quadros por segundo
@samsung2018-galaxy-s9-super-slow-mo @samsung-galaxy-s10-super-slow-mo; caso o
fator 32 se aplique a essas gravações, a periodicidade óptica de 3,75 Hz
corresponderia a cerca de 120 Hz no tempo real. Entretanto, como a taxa efetiva
de captura não foi confirmada e os quadros não permitiram separar rupturas
individuais dentro de cada grupo, a estimativa acústica permaneceu sem
validação por contagem direta dos eventos.

A @fig-resultados-funcionamento ilustra o funcionamento da bobina em
outros registros de operação. Os quadros mostram descargas no terminal
superior em diferentes direções e não foram usados para estimar alcance.

#abnt-figure(
  grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    gutter: 5pt,
    align: center + horizon,
    image("assets/fotos/descarga-operacao-01.jpg", width: 100%,
      alt: "Descarga curva que parte da esquerda do toroide e desce em direção ao piso superior do protótipo."),
    image("assets/fotos/descarga-operacao-02.jpg", width: 100%,
      alt: "Descarga que se estende para a direita do toroide, com ramificações no trajeto."),
    image("assets/fotos/descarga-operacao-03.jpg", width: 100%,
      alt: "Descarga com ramificações acima e abaixo do terminal toroidal, à direita."),
    image("assets/fotos/descarga-operacao-04.jpg", width: 100%,
      alt: "Vista frontal da bobina com descarga luminosa na região entre o toroide e o piso superior."),
    image("assets/fotos/descarga-externa-01.jpg", width: 100%,
      alt: "Quadro externo com ramificações da descarga em torno do terminal."),
    image("assets/fotos/descarga-externa-02.jpg", width: 100%,
      alt: "Quadro externo com descarga voltada para a direita."),
    image("assets/fotos/descarga-externa-03.jpg", width: 100%,
      alt: "Quadro externo com descarga luminosa voltada para a esquerda."),
    image("assets/fotos/descarga-externa-04.jpg", width: 100%,
      alt: "Quadro externo com descarga ramificada em direção lateral."),
  ),
  title: [Registros de funcionamento do protótipo e descargas no terminal superior],
  source: [Elaboração própria (2026)],
) <fig-resultados-funcionamento>

== Adequação e limites do modelo nas condições investigadas

Os ensaios de bancada permitem avaliar a aproximação RLC para a ressonância
do secundário. Para o conjunto acoplado, a avaliação restringe-se à
verificação analítica e numérica. Confirmaram-se a
consistência dimensional da formulação e o atendimento, nos 48 casos
simulados, aos critérios de 10⁻⁴ para o erro normalizado de estado e de 10⁻⁵
para o resíduo energético; além disso, o modelo separa de maneira rigorosa a
abertura modal induzida por dessintonia daquela causada pelo acoplamento
magnético, assim como distingue os batimentos de troca entre $W_p$ e $W_s$ da
dissipação resistiva. Em bancada, os menores desvios ocorreram no recálculo LC
atualizado diante da varredura pela base sem terminal e na comparação com a
varredura por contato com terminal ao incorporar a capacitância estimada da
ponta de prova.

Em contrapartida, essas mesmas comparações evidenciaram quatro limites
principais ao alcance preditivo do equivalente concentrado. O primeiro reside
na determinação prévia de $C_s$: tanto a diferença de 11,43% a 11,75% em
frequência entre as previsões concentrada e distribuída quanto o erro acentuado
na varredura por contato sem terminal refletem a sensibilidade da capacitância
equivalente à distribuição do campo, ao entorno e aos sensores, somada ao fato
de a influência isolada da peça central metálica não ter sido quantificada. O
segundo limite diz respeito às perdas e à independência da validação, pois
resistências e fatores de qualidade medidos a 1 kHz não representam o
amortecimento em radiofrequência, o $Q_s$ obtido com a malha primária aberta
difere dos fatores modais $Q_-$ e $Q_+$ em malha fechada, e capacitâncias $C_s$
inferidas a partir de $f_(0 s)$ não podem validar independentemente essa mesma
frequência. O terceiro limite tem natureza experimental e manifestou-se na
forte sensibilidade da estimativa de $M$ e $k$ em série diante da elevada razão
$L_s / L_p$, bem como na necessidade de escalas calibradas e confirmação do
chaveamento para isolar o decaimento livre do conjunto acoplado. Por fim, a
recarga pelo dobrador de tensão, a ruptura e a extinção do centelhador rotativo
e o desenvolvimento não linear das descargas no ar situam a operação funcional
fora do domínio do modelo linear autônomo, balizando diretamente o alcance das
conclusões apresentadas no capítulo seguinte.

= Conclusões

Este capítulo sintetiza os principais achados obtidos ao longo do projeto, da
modelagem e da caracterização experimental da bobina de Tesla com centelhador
rotativo. Inicialmente, responde-se de forma direta às duas partes do problema
de pesquisa; em seguida, avalia-se o grau de atendimento dos objetivos
específicos, consolidam-se as limitações experimentais e de modelagem
identificadas e propõem-se encaminhamentos para trabalhos futuros.

== Resposta ao problema de pesquisa e principais resultados

Na caracterização em baixa energia, o modelo linear de dois circuitos RLC
acoplados produziu estimativas próximas das frequências de ressonância do
secundário medidas pelo mínimo de tensão na base: as previsões nominais
diferiram em +1,41% da leitura de 371 kHz sem terminal e em −2,72% da leitura
de 204 kHz com terminal. Em varredura independente com o secundário removido,
o tanque primário exibiu igualmente ressonância em 204 kHz. Embora esse
confronto sustente o uso do equivalente concentrado como primeira aproximação
para a ressonância do secundário sob o arranjo de medição pela base, o
orçamento parcial de incerteza não permitiu estabelecer compatibilidade formal
para os desvios observados.

No tocante ao conjunto acoplado, as soluções analíticas e as simulações
transitórias em Rust e no ngspice concordaram dentro de critérios estritos nos
48 casos avaliados, mas tanto as frequências quanto o amortecimento dos dois
modos acoplados permaneceram sem confronto experimental em bancada. As leituras
de decaimento do secundário resultaram em $Q approx 28$ para a montagem de
medição com o resistor de excitação conectado, sob a hipótese de decaimento
exponencial de um único modo, que não pôde ser confirmada.

Na operação, a rotação do centelhador estabelece a cadência das oportunidades
de disparo. O tempo disponível para a recarga do capacitor primário depende
do intervalo entre as rupturas efetivas, que iniciam as oscilações do tanque.
Nos registros de áudio, o pico de repetição passou de cerca de 398 Hz no
ajuste de 50% para 759 Hz no ajuste de 100% do dimmer. A classificação das
janelas ativas forneceu estimativas exploratórias de cerca de 160 e 350
disparos por segundo, respectivamente, sem validação por contagem individual.
No ensaio com alvo, relataram-se descargas recorrentes a 110 cm e ocasionais
até 115 cm. Como a tensão do capacitor no instante do disparo não foi medida
e não se registrou uma série de alcances por ajuste do dimmer, os resultados
não permitem quantificar o efeito da cadência sobre a recarga ou o alcance.

Como contribuição central, o trabalho reúne para o mesmo protótipo previsões
nominais preservadas sem ajuste, simulações numéricas verificadas e registros
experimentais documentados. Manter separadas essas previsões, os recálculos com
parâmetros medidos e as grandezas inferidas por ajuste permite distinguir com
clareza quais confrontos constituem evidência experimental independente.

== Atendimento dos objetivos específicos

Dos 11 objetivos específicos, cinco foram atendidos (1 a 5), cinco foram
atendidos parcialmente (6, 7, 9, 10 e 11) e um não foi atendido (8).
O Capítulo 2 descreveu o princípio de funcionamento da bobina de Tesla e
comparou as topologias SGTC, SSTC e DRSSTC (objetivo 1). O Capítulo 4
apresentou o modelo RLC acoplado com indutância mútua, perdas e energia
inicial (objetivo 2). O dimensionamento analítico foi documentado no
Capítulo 5 e comparado com quatro configurações nominais do JavaTC no
Capítulo 6 (objetivos 3 e 4). As simulações do transitório acoplado foram
verificadas em 48 casos (objetivo 5).

As fotografias da montagem e das descargas documentam o funcionamento do
protótipo com centelhador rotativo (objetivo 6). O atendimento é parcial
porque a ficha conforme construída ainda precisa vincular a configuração
ensaiada à revisão final dos desenhos. Para a caracterização passiva
(objetivo 7), mediram-se as indutâncias dos enrolamentos e as capacitâncias
das cinco placas do MMC. Estimou-se $k$ por dois métodos em três alturas
relativas (@tab-resultados-acoplamento-altura), sem estabelecer a
repetibilidade das estimativas. A capacitância do banco interligado foi
calculada pela soma das leituras das placas, e a capacitância equivalente
do secundário foi inferida das frequências de ressonância.

A curva experimental de separação modal (objetivo 8) não foi obtida,
pois as duas frequências modais não foram medidas em cada posição do
primário. No estudo do decaimento livre e da geometria do topo
(objetivo 9), obteve-se uma estimativa exploratória do fator de qualidade da
montagem de medição e registraram-se as frequências para diferentes
configurações do terminal.
Os registros não permitem determinar se a diferença de 1 kHz observada
com o ponto de descarga supera a incerteza do ensaio. O amortecimento
não foi comparado entre as configurações.

A caracterização das descargas (objetivo 10) reuniu os alcances relatados
contra o alvo e as estimativas acústicas da taxa média de disparos. As
imagens não têm escala aferida para medir o comprimento do canal, e as
estimativas de taxa não foram validadas por contagem individual. Para o
objetivo 11, calcularam-se oito erros relativos
(@tab-resultados-discrepancias), e o orçamento conforme o GUM quantificou
as parcelas de incerteza para as quais havia dados suficientes
(Apêndice C). A incerteza expandida total da diferença e a compatibilidade
formal entre resultados previstos e medidos não puderam ser estabelecidas.

== Limitações experimentais e de modelagem

No plano experimental, a principal restrição foi a impossibilidade de executar
a varredura do conjunto acoplado em razão da indisponibilidade, na bancada, do
retorno de RF previsto para a base do secundário. Soma-se a isso o fato de a
captura exploratória do decaimento acoplado não ter fornecido escalas
calibradas nem dados exportados suficientes para separar os modos e extrair
suas taxas de amortecimento e fatores de qualidade.

No estudo do secundário isolado, não foi possível quantificar o carregamento
introduzido pela montagem de medição durante o decaimento nem exportar a forma
de onda completa para ajuste da envoltória. Nas varreduras de frequência, por
sua vez, a carga capacitiva da sonda por contato e as diferenças geométricas
entre o projeto nominal e o protótipo montado limitaram o confronto direto com
os modelos. A dispersão das indicações de indutância do secundário a 0,6 V
foi estimada, mas os registros não permitiram quantificar a repetibilidade
da leitura de referência a 0,3 V nem a das varreduras de frequência. Embora
o banco capacitivo modular tenha sido projetado e simulado para
quatro associações entre 41,25 e 103,125 nF, os ensaios práticos do tanque
primário e de operação em alta tensão restringiram-se à configuração completa
16S × 5P (cerca de 100 nF) e foram executados sem um estágio de filtro de
proteção de RF entre a fonte de recarga e a malha primária, deixando sem
avaliação experimental tanto o desempenho com capacitâncias primárias menores
quanto a atenuação de transitórios de alta frequência sobre os transformadores.

Do ponto de vista da modelagem, a representação do secundário por uma única
malha RLC concentra os parâmetros em torno de uma única ressonância e não
captura a distribuição espacial de tensão e corrente ao longo do enrolamento.
Ademais, a dinâmica de recarga pelo dobrador de tensão, a comutação não linear
do centelhador rotativo e o desenvolvimento das descargas no ar situam-se fora
do escopo da formulação linear adotada.

== Recomendações para trabalhos futuros

Para completar a validação experimental do modelo acoplado, recomenda-se
executar uma varredura senoidal de baixa amplitude com o sistema acoplado em
ambiente dotado de retorno de RF bem definido para o secundário. Repetir essa
varredura em diferentes alturas registradas do primário, acompanhadas de
medição independente de $k$ em cada posição, permitirá confrontar diretamente a
separação entre os dois picos com as previsões da resposta forçada sob a mesma
configuração de excitação e captação.

No aprofundamento do estudo de amortecimento e incertezas, recomenda-se
exportar integralmente as formas de onda digitais do decaimento livre,
documentar detalhadamente a configuração do terminal e quantificar o
carregamento imposto pelos sensores. A obtenção de séries documentadas de
medições repetidas sob condições controladas possibilitará, por fim, estimar a
parcela do tipo A e concluir o orçamento de incerteza expandida conforme o GUM.

Por fim, no plano operacional, recomendam-se duas melhorias complementares para
a continuidade do protótipo. A primeira consiste em avaliar experimentalmente a
influência de reduzir a capacitância do MMC, ensaiando associações menores do
banco modular (como 16S × 3P e 16S × 4P) acompanhadas da respectiva
ressintonia da tomada do primário (@tab-prototipo-tomadas) e de medições
controladas em diferentes cadências do centelhador rotativo. Como a redução de
$C_p$ diminui a exigência de corrente na fonte de recarga em taxas elevadas e
requer maior indutância primária para manter a sintonia, o que tende a reduzir
a razão $R_p/L_p$ e as perdas associadas às altas correntes de pico no
centelhador, essa investigação permitirá verificar na prática se configurações
com capacitância menor oferecem compromisso mais favorável entre recarga,
eficiência do tanque e comprimento das descargas, sobretudo em taxas próximas
de 350 disparos por segundo. A segunda melhoria consiste em projetar, construir
e integrar um filtro de proteção de RF entre o dobrador de tensão e a malha
primária, de modo a atenuar os transitórios de alta frequência refletidos para
os transformadores e os diodos da fonte, verificando experimentalmente tanto a
atenuação obtida quanto a coordenação com os canais de proteção de alta tensão.

// O banco pode conter obras ainda não usadas: apenas as citadas entram no PDF.
#titulo-sem-numero("Referências", sumario: true)
#[
  #set par(
    leading: 1.15em - 0.693em,
    spacing: 1.6em,
    justify: false,
    first-line-indent: 0em,
  )
  #bibliography(
    "referencias.yml",
    title: none,
    full: false,
    // Ajuste local: exibir a data mesmo quando a editora não foi informada.
    style: "template/abnt-datas.csl",
  )
]

#let subtitulo-apendice(corpo) = heading(
  level: 2,
  numbering: none,
  outlined: false,
  corpo,
)

#apendice("A", "Entradas, parâmetros e verificação das ferramentas computacionais", [
  // Fontes: docs/calculos/resultados-sim1/javatc-13.6-campanha-awg26/README.md,
  // docs/registro-projeto-referencia-sim3.md e simulador-rs/resultados/sim2-consolidado-r2/relatorio.md.
  Este apêndice apresenta as entradas das simulações, as tolerâncias de
  integração e os resultados da verificação numérica que complementam os
  Capítulos 4, 5 e 6. As simulações aqui descritas usaram as dimensões nominais
  do projeto. Os recálculos com as dimensões do protótipo construído são
  identificados separadamente. O Apêndice D resume as verificações realizadas
  para conferir os resultados computacionais.

  #subtitulo-apendice[Campanha nominal de quatro configurações no JavaTC 13.6]

  Os quatro arquivos de carga padronizados em AWG 26 contêm 51 chaves de
  configuração, das quais 48 permanecem idênticas entre os casos e apenas três
  variam conforme a associação do banco capacitivo: a capacitância primária
  (`Cp_uF`), o número de voltas ativas (`p_turn`) e o raio final da linha
  central da tomada (`p_radius2`), vinculado ao raio inicial por
  $r_2 = r_1 + p N$. Nos quatro casos, mantiveram-se unidades em centímetros,
  temperatura ambiente de 25 °C, plano condutor inferior de 100 cm de raio,
  ausência de paredes e teto (`w_radius = 0` e `ceil_height = 0`), conexões
  externas nulas (`Lead_Length = 0`) e ajuste automático de acoplamento
  desativado (`desired_k = 0`), com campos de transformador e centelhador
  zerados na campanha geométrica.

  O secundário foi informado com raios médios inferior e superior de
  5,022727 cm, alturas de 61,322727 a 111,277273 cm e 1.100 espiras de cobre
  AWG 26 (`s_ws = 0`, `s_wd = 26`), encimado por um toroide de 50 cm de
  diâmetro externo e 10 cm de seção centrado a 121,4 cm, sem representação da
  peça central metálica de 300 mm nem do anel de guarda. O primário plano a
  60,2 cm de altura partiu de raio inicial de centro de 9,3175 cm (abertura
  interna livre de 180 mm e folga radial de 40 mm ao suporte de 100 mm), tubo
  de cobre de 0,635 cm e passo radial de 1,27 cm (vão livre de 0,635 cm). Como
  nos capítulos anteriores, todas as tomadas pertencem à mesma espiral nominal
  de cerca de 9 m bobinados. O orçamento do primário considera ainda 1 m para
  conexões e reserva e mais 3 m de reserva adicional, totalizando 13 m
  (R\$ 263,90), além de 1,46 m para o anel de guarda. A
  @tab-apendice-javatc-entradas sintetiza os campos
  variáveis e as saídas complementares verificadas.

  #[
    #set text(size: 10pt)
    #set par(justify: false)
    #set table(inset: 4pt)
    #abnt-tabela(
      title: [Campos variáveis de entrada e saídas complementares da campanha JavaTC 13.6 em AWG 26],
      source: [Elaboração própria (2026)],
      columns: (1.05fr, 0.95fr, 0.95fr, 1.05fr, 0.95fr, 0.95fr, 0.85fr),
      table.hline(),
      table.header([Associação], [`Cp_uF` (µF)], [`p_turn` (voltas)], [`p_radius2` (cm)], [$L_"dc"$ / $L_"es"$ (mH)], [$C_"es"$ (pF)], [$Q_s$ prev.]),
      table.hline(),
      [16S × 2P], [0,04125], [6,706214], [17,834392], [22,202 / 22,056], [23,487], [255],
      [16S × 3P], [0,061875], [5,474944], [16,270679], [22,202 / 22,140], [23,351], [256],
      [16S × 4P], [0,0825], [4,731776], [15,326855], [22,202 / 22,167], [23,264], [256],
      [16S × 5P], [0,103125], [4,221673], [14,679025], [22,202 / 22,201], [23,201], [257],
      table.hline(),
    ) <tab-apendice-javatc-entradas>
  ]

  A verificação dos resultados do JavaTC está resumida no Apêndice D. Para o
  caso 16S × 3P, a verificação utilizou a saída anterior preservada com as
  mesmas entradas numéricas. Já o perfil axial de tensão e corrente disponível
  constitui um registro visual isolado, sem o respectivo arquivo de entrada que
  permita vinculá-lo a uma das quatro configurações.

  #subtitulo-apendice[Parâmetros de integração e piloto de convergência em Rust e ngspice]

  A simulação da resposta transitória com o modelo de quatro estados incluiu
  48 casos. Combinaram-se os quatro bancos do MMC (energias iniciais
  normalizadas de 20,625; 30,9375; 41,25 e 51,5625 nJ para $V_0 =$ 1 V), quatro
  valores exploratórios de acoplamento ($k =$ 0; 0,05; 0,15 e 0,30) e três
  condições dissipativas (sem perdas, mesmos fatores de qualidade isolados
  $Q_p = 20$ e $Q_s = 100$ e mesmas resistências em ohms derivadas de 16S × 2P),
  em janelas de 1 ms. Na resolução fina aceita, o integrador trapezoidal
  implícito em Rust operou com 8.192 passos por período do modo mais rápido
  (refinamento $h/4$ sobre a base $h$ de 2.048 passos), enquanto o ngspice v47
  @vogt2026-ngspice-manual-v47 operou com método trapezoidal adaptativo,
  `reltol = 10⁻⁹`, `abstol = 10⁻¹⁵ A`, `vntol = 10⁻¹² V` e limite de passo
  interno igual ao passo fixo correspondente.

  No caso 16S × 5P sem perdas, com $k =$ 0,30, o arredondamento numérico
  impediu o avanço da iteração no solucionador em Rust. Para corrigir esse
  comportamento, adotou-se um limite mínimo proporcional à precisão de
  máquina na avaliação do resíduo do sistema linear. Após o ajuste, repetiu-se
  o teste de convergência com 27 trajetórias. A
  @tab-apendice-convergencia-sim2 resume os resultados.

  #[
    #set text(size: 10pt)
    #set par(justify: false)
    #set table(inset: 4pt)
    #abnt-tabela(
      title: [Razões de redução do erro de estado nas três resoluções temporais do piloto de convergência],
      source: [Elaboração própria (2026)],
      columns: (1.6fr, 1.2fr, 1.2fr, 0.9fr),
      table.hline(),
      table.header([Caso selecionado do piloto], [Reduções Rust ($h -> h/2$, $h/2 -> h/4$)], [Reduções ngspice ($h -> h/2$, $h/2 -> h/4$)], [Critério fino ($<= 10^(-4)$)]),
      table.hline(),
      [`MMC-16S2P-k000-lossless`], [4,0000 ; 4,0000], [3,9024 ; 3,9867], [Atendido],
      [`MMC-16S2P-k005-lossless`], [4,0000 ; 4,0000], [3,8636 ; 3,9755], [Atendido],
      [`MMC-16S2P-k015-lossless`], [4,0000 ; 4,0000], [3,8506 ; 3,9775], [Atendido],
      [`MMC-16S2P-k030-lossless`], [4,0000 ; 4,0000], [3,8544 ; 3,9829], [Atendido],
      [`MMC-16S3P-k015-same-q`], [4,0000 ; 4,0000], [3,8594 ; 3,9753], [Atendido],
      [`MMC-16S4P-k015-same-ohms`], [4,0000 ; 4,0000], [3,8390 ; 3,9675], [Atendido],
      [`MMC-16S5P-k005-same-q`], [4,0000 ; 4,0000], [3,8259 ; 3,9706], [Atendido],
      [`MMC-16S5P-k030-lossless`], [4,0000 ; 4,0000], [3,8543 ; 3,9829], [Atendido],
      [`MMC-16S5P-k030-same-ohms`], [4,0000 ; 4,0000], [3,8911 ; 3,9770], [Atendido],
      table.hline(),
    ) <tab-apendice-convergencia-sim2>
  ]
])

#apendice("B", "Fiação, montagem mecânica e lista de materiais", [
  Este apêndice complementa a descrição do protótipo com detalhes da fiação,
  resultados dos ensaios preliminares dos transformadores, uma vista da montagem
  mecânica e a distribuição dos capacitores nas cinco placas do MMC. A lista
  de materiais reúne os custos registrados e estimados.

  #subtitulo-apendice[Fiação e caracterização dos transformadores]

  O projeto previu condutores de 4 mm² para a alimentação primária dos dois
  MOTs e condutores de 2,5 mm² para o circuito independente que liga a fonte
  em corrente contínua, o controlador PWM e o motor 795.
  Para a malha entre o MMC, o centelhador rotativo `SG1` e a espiral primária,
  estudou-se uma seção de 6 mm², sujeita à verificação das perdas em
  radiofrequência. Na montagem, empregou-se cabo de 10 mm² com dupla isolação
  na fiação de alta tensão da fonte de recarga e condutor de cobre nu na
  ligação de aterramento.

  Os parâmetros medidos individualmente nos exemplares `T1` e `T2`,
  atribuídos ao modelo LG/DPC EBJ38621128, constam na @tab-apendice-mots. O
  esquema funcional de referência é apresentado na @fig-prototipo-esquema-eletrico,
  no Capítulo 5.

  #[
    #set text(size: 10pt)
    #set par(justify: false)
    #set table(inset: 4pt)
    #abnt-tabela(
      title: [Parâmetros preliminares medidos nos transformadores T1 e T2 a 60 Hz],
      source: [Elaboração própria (2026)],
      columns: (1.7fr, 1fr, 1fr, 1.5fr),
      table.hline(),
      table.header([Ensaio / grandeza], [Exemplar T1], [Exemplar T2], [Condição e observação]),
      table.hline(),
      [Resistência CC lado 220 V, $R_(220)$ (Ω)], [1,7], [1,7], [Multímetro; sem compensação 4 fios],
      [Resistência CC lado AT, $R_"AT"$ (Ω)], [116,5], [117,4], [Marcação Al-Al lida em etiqueta],
      [Relação $a$ ajustada (100, 200 e 220 V)], [10,93], [10,98], [Alimentação invertida pelo lado AT],
      [Vazio a 221 V: $I_0$ (A) / $P_0$ (W)], [4,70 / 78], [4,60 / 65], [Leitura após estabilização inicial],
      [Curto a 1,0 A: $V_"cc"$ (V) / $P_"cc"$ (W)], [10,85 / 3,8], [10,84 / 4,0], [Alimentação reduzida pelo lado 220 V],
      [Curto a 1,5 A: $V_"cc"$ (V) / $P_"cc"$ (W)], [16,24 / 5,0], [16,18 / 6,0], [Frequência da rede de 60 Hz],
      [Curto a 2,0 A: $V_"cc"$ (V) / $P_"cc"$ (W)], [21,6 / 11,0], [21,7 / 11,0], [Não define corrente nominal contínua],
      [$Z_"eq"$ a 2,0 A referido a 220 V (Ω)], [$2","75 + j 10","444$], [$2","75 + j 10","496$], [$L_sigma$: 27,704 mH (T1) e 27,841 mH (T2)],
      table.hline(),
    ) <tab-apendice-mots>
  ]

  #subtitulo-apendice[Modelo da montagem mecânica e agrupamento dos capacitores do MMC]

  No modelo tridimensional da montagem, os quatro discos de madeira de
  500 mm de diâmetro são separados
  por três grupos de quatro colunas padronizadas em 28 mm de diâmetro e 150 mm
  de comprimento, alojadas em sapatas impressas com bolsa de 28,6 mm e fundo de
  6 mm (vão livre de 162 mm por andar e faces superiores dos pisos nas cotas
  nominais Z68, Z248, Z428 e Z608 mm). O terceiro compartimento aloja cinco
  suportes independentes em impressão FDM para as placas do MMC (um suporte
  central de 208,6 × 108,6 × 32 mm e quatro periféricos de
  208,6 × 134,3 × 32 mm), enquanto o conjunto do centelhador rotativo reúne
  placa de polietileno de 250 mm, até oito cantoneiras fixas em quatro pares
  diametrais, cubo isolante de poliamida de 25 × 25 × 28,5 mm, mini flange para
  eixo de 5 mm e haste rotativa M6 com trajetória nominal de 100 mm. A
  distribuição das 80 peças CBB81 medidas entre as cinco placas de 16 unidades
  em série encontra-se na @tab-apendice-agrupamento-mmc. A vista isométrica da
  @fig-apendice-desenhos-cad mostra a disposição dos subconjuntos no modelo.

  #[
    #set text(size: 10pt)
    #set par(justify: false)
    #set table(inset: 4pt)
    #abnt-tabela(
      title: [Distribuição heurística das 80 unidades CBB81 nas cinco placas de 16 capacitores em série],
      source: [Elaboração própria (2026)],
      columns: (0.7fr, 3.3fr, 1.2fr),
      table.hline(),
      table.header([Placa], [Índices originais das peças no lote medido], [$C_"série"$ calc. (nF)]),
      table.hline(),
      [1], [1, 2, 15, 17, 18, 30, 32, 45, 51, 57, 60, 61, 62, 69, 75, 80], [20,5765],
      [2], [3, 6, 9, 10, 19, 21, 34, 37, 39, 40, 44, 47, 56, 58, 73, 79], [20,5765],
      [3], [4, 8, 11, 12, 23, 25, 33, 35, 52, 53, 59, 67, 68, 74, 77, 78], [20,5765],
      [4], [5, 13, 16, 24, 27, 29, 36, 38, 48, 50, 54, 55, 64, 65, 66, 70], [20,5765],
      [5], [7, 14, 20, 22, 26, 28, 31, 41, 42, 43, 46, 49, 63, 71, 72, 76], [20,5765],
      table.hline(),
    ) <tab-apendice-agrupamento-mmc>
  ]

  #abnt-figure(
    image("assets/fotos/montagem-freecad.jpg", height: 8.5cm,
      alt: "Vista isométrica do modelo da bobina no FreeCAD, com os quatro pisos, os subconjuntos internos e o terminal toroidal."),
    title: [Vista isométrica dos subconjuntos da montagem no FreeCAD],
    source: [Elaboração própria (2026)],
  ) <fig-apendice-desenhos-cad>

  #subtitulo-apendice[Lista de materiais e estimativa de custos registrada]

  #[
    #set text(size: 9.5pt)
    #set par(justify: false)
    #set table(inset: 3.5pt)
    #abnt-tabela(
      title: [Lista consolidada de materiais, quantidades e valores registrados no projeto],
      source: [Elaboração própria (2026)],
      columns: (3.3fr, 0.9fr, 1.3fr),
      table.hline(),
      table.header([Descrição], [Quantidade], [Valor]),
      table.hline(),
      [Tubo Equation 100 mm × 1 m], [1 un.], [R\$ 35,00],
      [Fio de cobre esmaltado Corfio AWG 26], [1 kg], [R\$ 187,62],
      [Verniz isolante WEG 1333 e fita aluminizada], [2 itens], [R\$ 64,00],
      [Duto semiflexível de alumínio 100 mm × 2 m], [1 un.], [R\$ 72,00],
      [Transformadores usados LG/DPC EBJ38621128, 220 V], [2 un.], [R\$ 133,29],
      [Capacitores de micro-ondas de 0,90 µF], [4 un.], [≈ R\$ 105,76],
      [Diodos de alta tensão CL01], [20 un.], [R\$ 42,41],
      [Capacitores CBB81 0,33 µF ±5%, 2.000 V, P30], [80 un.], [R\$ 220,93],
      [Resistores Vishay HVR25 10 MΩ, 1/4 W, ±5%], [100 un.], [R\$ 19,95],
      [Forma central do toroide, Ø300 mm], [1 un.], [R\$ 29,90],
      [Disjuntor WEG bipolar de 63 A], [1 un.], [R\$ 38,90],
      [Fonte chaveada de 12 V / 10 A], [1 un.], [R\$ 24,78],
      [Cabo de 10 mm² com dupla isolação], [5 m], [R\$ 59,95],
      [Cabo de 6 mm²], [15 m], [R\$ 119,85],
      [Cabo de cobre nu de 10 mm²], [3 m], [R\$ 32,97],
      [Conjuntos de terminais ilhós], [6 conj.], [R\$ 80,94],
      [Cantoneiras 2020 M6 (kit com 12) e miniflange Ø5 mm], [1 kit + 1 un.], [R\$ 79,92],
      [Motor 795 de 12/24 V e controlador PWM de 10 A], [2 itens], [R\$ 124,90],
      [Tarugo de nylon 25 × 25 × 500 mm e placa de polietileno Ø250 mm], [2 itens], [R\$ 83,21],
      [Rodízios de 35 mm e barra roscada de 1/4" × 1 m], [5 itens], [R\$ 34,98],
      [Discos de pinus], [4 un.], [≈ R\$ 199,60],
      [Parafusos, arruelas e brocas da montagem], [A discriminar], [≈ R\$ 150,00],
      [Cilindros de madeira Ø28 mm × 2 m e Ø16 mm × 1 m, com cortes], [2 un.], [≈ R\$ 70,00],
      [Materiais do enrolador: PLA (500 g), rolamentos (6 un.), fixadores e tábua], [4 itens], [R\$ 114,70],
      [Itens emprestados ao enrolador: motor de passo, ESP32-S3 e kit de protoboard], [3 itens], [Sem custo de compra],
      [PLA para peças finais e protótipos, a R\$ 100,00/kg], [1,5 kg], [≈ R\$ 150,00],
      [Tubo de cobre de 6,35 mm: 9 m bobinados com margem de sintonia, 1 m para conexões e reserva, 3 m de reserva adicional e 1,46 m para o anel de guarda], [≈ 14,46 m], [≈ R\$ 293,54],
      table.hline(),
      [*Total pago informado*], [—], [*R\$ 1.802,78*],
      [*Total com estimativas*], [—], [*≈ R\$ 2.569,10*],
      table.hline(),
    ) <tab-apendice-bom>
  ]
])

#apendice("C", "Modelos de medição e orçamentos de incerteza conforme o GUM", [
  // Fontes: tcc/main.typ (Seções 3.7, 3.8 e 6.7) e JCGM 100:2008.
  Este apêndice explicita as equações de medição, os coeficientes de
  sensibilidade de primeira ordem e a estrutura tabular adotada para os
  orçamentos de incerteza conforme o GUM @jcgm100-2008, aos quais remetem o
  Capítulo 3 e a Seção 6.7.

  #subtitulo-apendice[Modelos de medição e propagação de incertezas]

  Para cada leitura passiva direta de indutância ou capacitância
  ($X in {L_s, L_p, C_p}$), representa-se o mensurando corrigido por
  $X = overline(X)_"ind" - X_"cabos" + delta X_"res" + delta X_"escala"$, em que
  $overline(X)_"ind"$ é a média aritmética de $n$ repetições sob configuração fixa,
  com incerteza-padrão do tipo A dada por $u_A = s / sqrt(n)$ quando as
  observações são independentes, $X_"cabos"$ é o
  resíduo associado à compensação em aberto e em curto, $delta X_"res"$ modela
  a resolução finita de passo $Delta$ por distribuição retangular de meia
  largura $a = Delta / 2$ ($u_"res" = Delta / (2 sqrt(3))$) e
  $delta X_"escala"$ incorpora a exatidão especificada pelo fabricante para a
  faixa e a frequência de teste utilizadas. A resolução é incluída
  separadamente quando sua contribuição não está contemplada na
  especificação adotada ou na dispersão das indicações.

  Para a associação em série, sejam $L_a$ e $L_b$ as leituras nas duas
  polaridades e $D = L_a - L_b$. Para $D != 0$, o gradiente de
  $abs(M) = abs(D) / 4$ em $(L_a, L_b)$ é $op("sgn")(D) (1, -1) / 4$.
  Para $k = abs(M) / sqrt(L_p L_s)$, com $bold(X) = (L_a, L_b, L_p, L_s)$
  e todas as indutâncias na mesma unidade, a @eq-incerteza-combinada
  admite a forma

  $
    u_c^2(k) = sum_(i,j) c_i c_j op("cov")(X_i, X_j),
    quad bold(c) = k lr((frac(1,D), -frac(1,D), -frac(1,2 L_p), -frac(1,2 L_s))).
  $ <eq-apendice-incerteza-k>

  Nessa formulação, um eventual erro aditivo comum às duas ligações em série
  cancela-se em $D$, mas ainda pode afetar as leituras individuais de $L_p$ e
  $L_s$. De forma complementar, no método aberto/curto calcula-se
  $k = sqrt(1 - S/O)$, em que $O$ e $S$ representam as indutâncias do
  secundário com o primário aberto e em curto-circuito, com coeficientes de
  sensibilidade iguais a $S/(2 k O^2)$ e $-1/(2 k O)$, respectivamente; nesse
  caso, um fator de escala multiplicativo comum cancela-se no quociente $S/O$.
  Para ambos os métodos, todavia, as leituras disponíveis por altura não
  permitem estimar as covariâncias residuais.

  Nos ajustes de decaimento livre baseados na @eq-parametros-decaimento e na
  @eq-q-amortecimento, em que $omega_0 = sqrt(omega_d^2 + alpha^2)$ e
  $Q = omega_0 / (2 alpha)$, um ajuste multiponto requer incluir tanto a
  covariância entre as estimativas de $omega_d$ e $alpha$ quanto a
  sensibilidade à escolha da janela temporal. No registro de dezembro, porém,
  a estimativa foi extraída de dois pares de cursores, sem regressão.
  Calculou-se $omega_d$ a partir do intervalo entre picos e $alpha$ a partir
  da média dos intervalos entre picos e entre vales. Um erro de escala
  temporal multiplicativo comum aos dois intervalos se cancela no quociente
  $omega_d/alpha$; erros de posicionamento dos cursores não se cancelam em
  geral. No teste de compatibilidade de $Delta x = x_"prev" - x_"med"$,
  emprega-se

  $
    u_c^2(Delta x) = u_c^2(x_"prev") + u_c^2(x_"med")
      - 2 op("cov")(x_"prev", x_"med"),
    quad U_(Delta x) = k_"abr" u_c(Delta x),
  $ <eq-apendice-incerteza-diferenca>

  em que a covariância depende das entradas compartilhadas entre modelo e
  medição, sem que o cálculo nominal ou atualizado determine por si só se ela
  é nula. Para obter um intervalo de abrangência próximo de 95%, pode-se adotar
  o fator de Student calculado com os graus de liberdade efetivos de
  Welch–Satterthwaite, desde que as contribuições sejam independentes e a
  aproximação se mostre adequada #cite(<jcgm100-2008>, supplement: [Anexo G]).

  #subtitulo-apendice[Contribuições quantificadas e limites das leituras]

  Entre os registros obtidos a 1 kHz e 0,6 V eficaz, dispõe-se de cinco
  indicações diretas de $L_s$, cuja média alcançou 22,3974 mH com desvio-padrão
  amostral de 0,00114 mH; sob a hipótese de independência entre as leituras,
  $s / sqrt(5)$ fornece 0,00051 mH para a incerteza-padrão do tipo A dessa
  média. Embora o pesquisador tenha relatado obter novamente o valor de
  referência de 22,392 mH, as leituras individuais na condição de 0,3 V eficaz
  não foram discriminadas em uma série que permita quantificar a parcela do
  tipo A nessa tensão.

  Para a faixa de 1 mH a 1 H na frequência de teste de 1 kHz, o manual do
  LC1020E especifica o limite de erro de 0,3% da leitura mais dois dígitos
  #cite(<fnirsi-lc1020e-manual-v110>, supplement: [p. 41-42]). Aplicado à
  indicação de 22,392 mH com resolução de 0,001 mH, esse limite corresponde a
  uma meia largura de 0,06918 mH (que já incorpora a parcela de dígitos) e, sob
  distribuição retangular, resulta em uma contribuição instrumental do tipo B
  de 0,040 mH. Considerado isoladamente, esse termo produz um intervalo central
  de 95% com meia largura de 0,066 mH, correspondente a um fator de abrangência
  próximo de 1,645, permanecendo sua aplicabilidade condicionada à confirmação
  da montagem e das condições de referência previstas no manual.

  Quanto aos demais instrumentos, o passo nominal de 1 Hz indicado para o
  gerador 2C23T @fnirsi-2c23t-manual não especifica a exatidão de frequência
  nem o passo efetivamente adotado nas varreduras. No osciloscópio MDO3034, por
  sua vez, a especificação de base de tempo de longo prazo de ±10 ppm aplica-se
  a intervalos a partir de 1 ms, enquanto a exatidão em diferenças temporais
  curtas depende também do ruído, das inclinações locais do sinal e das
  condições de aquisição
  #cite(<tektronix2018-mdo3000-especificacoes>, supplement: [Tabela 3]), motivo
  pelo qual não foi aplicada aos intervalos próximos de 30 µs da estimativa por
  cursores. Encerrada a avaliação com os registros disponíveis, concluiu-se que
  os dados sustentam apenas parcelas parciais para os mensurandos e para as
  diferenças da @tab-resultados-discrepancias, sem possibilitar a estimativa da
  incerteza expandida total.

  A @tab-apendice-modelo-gum separa essas parcelas quantificadas das lacunas
  documentais que impediram concluir o orçamento completo. Ressalta-se que, no
  caso das frequências atualizadas, os valores ali registrados decorrem
  exclusivamente da propagação da parcela instrumental de $L_s$ pela
  @eq-frequencias-desacopladas, não representando a incerteza total das
  varreduras nem da previsão.

  #[
    #set text(size: 9.5pt)
    #set par(justify: false)
    #set table(inset: 3.5pt)
    #abnt-tabela(
      title: [Parcelas disponíveis e limitações do orçamento de incerteza],
      source: [Elaboração própria (2026)],
      columns: (1.25fr, 1.25fr, 2.2fr),
      table.hline(),
      table.header([Grandeza e condição], [Parcela avaliada], [Incerteza-padrão ou limite documental]),
      table.hline(),
      [$L_s$ a 1 kHz e 0,6 V], [Tipo A da média], [0,00051 mH, sob hipótese de independência das cinco indicações. Não se aplica à referência de 0,3 V.],
      [$L_s$ a 1 kHz e 0,3 V], [Tipo B do instrumento], [0,040 mH, condicional à especificação do fabricante e à distribuição retangular adotada.],
      [Frequências LC atualizadas], [Propagação do tipo B de $L_s$], [0,33 kHz sem terminal e 0,18 kHz com terminal. Outras entradas não estão incluídas.],
      [Indutâncias e capacitâncias dos componentes], [Ligação, compensação e repetibilidade], [Sem avaliação para todas as configurações. A dispersão entre placas do MMC não mede repetibilidade.],
      [$M$ e $k$ por altura], [Posição, ligações e covariâncias], [Não quantificadas. A tomada e o retorno a 0 mm não foram identificados.],
      [Varreduras e decaimento], [Extremos do sinal e carregamento], [Não quantificados. Não houve ajuste multiponto nem estimativa experimental dos modos acoplados.],
      table.hline(),
    ) <tab-apendice-modelo-gum>
  ]

])

#apendice("D", "Protocolos de ensaio, registros brutos de bancada e reprodução da análise", [
  Este apêndice descreve os procedimentos de referência dos ensaios de bancada,
  reúne as leituras usadas nos cálculos e resume as verificações dos resultados
  computacionais.

  #subtitulo-apendice[Procedimentos de referência para os ensaios em baixa energia]

  Os ensaios de referência pressupõem a desconexão física da fonte de alta
  tensão e a verificação da ausência de tensão após a descarga dos capacitores.
  O condutor de proteção dos instrumentos ligados à rede permanece conectado.
  Os ramos do circuito que não fazem parte da configuração ensaiada são isolados.

  Na medição de indutância e capacitância, compensa-se a ponte LCR em aberto e
  em curto com as mesmas garras do ensaio. Para medir a indutância de uma
  bobina isoladamente, mantém-se a outra em circuito aberto. Na medição do
  acoplamento pelo método série, inverte-se a ligação de apenas uma bobina
  entre as duas leituras, sem alterar a posição das bobinas.

  Na varredura em frequência, aplica-se o sinal à base do secundário por um
  resistor em série de valor conhecido, sem conectar uma sonda ao topo.
  Registra-se a frequência do mínimo de tensão na base após verificar se o
  sinal está livre de saturação e distorção harmônica. No ensaio de decaimento
  livre, uma antena fracamente acoplada capta o sinal após a interrupção da
  excitação. O procedimento prevê exportar a forma de onda e analisar o trecho
  em que a oscilação ainda se distingue do ruído.

  Esses procedimentos descrevem as condições de referência. Em parte dos
  ensaios, os registros disponíveis não permitiram confirmar a compensação dos
  cabos, as condições da excitação ou a exportação digital das formas de onda.

  #subtitulo-apendice[Registros brutos de bancada arquivados]

  A @tab-apendice-capacitores-individuais apresenta as 80 leituras individuais
  do lote CBB81. A média foi de 329,36 nF, com desvio-padrão amostral de
  6,75 nF, mínimo de 315,53 nF (peça 61) e máximo de 346,91 nF (peça 46).
  Após a montagem com parafusos, as cinco placas apresentaram leituras de
  20,588; 20,592; 20,593; 20,594 e 20,596 nF, sem identificação da placa
  correspondente a cada valor. A soma dessas leituras é 102,963 nF.
  A @tab-apendice-secundario-sonda reúne as leituras a 1 kHz do secundário
  no FNIRSI LC1020E e os pontos do divisor resistivo de 99,5 kΩ usado para
  estimar a capacitância de entrada da sonda 10× em 22 de novembro de 2026.

  #[
    #set text(size: 8.5pt)
    #set par(justify: false)
    #set table(inset: 2.8pt)
    #abnt-tabela(
      title: [Leituras individuais de capacitância das 80 unidades CBB81 do lote do MMC],
      source: [Elaboração própria (2026)],
      columns: (0.6fr, 1fr, 0.6fr, 1fr, 0.6fr, 1fr, 0.6fr, 1fr),
      table.hline(),
      table.header([Nº], [$C$ (nF)], [Nº], [$C$ (nF)], [Nº], [$C$ (nF)], [Nº], [$C$ (nF)]),
      table.hline(),
      [1], [316,86], [21], [334,82], [41], [322,66], [61], [315,53],
      [2], [327,30], [22], [326,54], [42], [322,21], [62], [322,90],
      [3], [336,67], [23], [328,14], [43], [336,15], [63], [332,60],
      [4], [325,08], [24], [323,38], [44], [324,15], [64], [323,00],
      [5], [331,06], [25], [330,22], [45], [333,46], [65], [331,58],
      [6], [323,40], [26], [320,88], [46], [346,91], [66], [334,03],
      [7], [332,21], [27], [330,46], [47], [332,38], [67], [327,77],
      [8], [332,44], [28], [340,19], [48], [326,31], [68], [324,02],
      [9], [324,80], [29], [322,84], [49], [322,94], [69], [332,50],
      [10], [320,90], [30], [324,92], [50], [344,94], [70], [326,94],
      [11], [331,91], [31], [333,59], [51], [339,91], [71], [325,62],
      [12], [325,50], [32], [336,63], [52], [321,42], [72], [335,47],
      [13], [326,52], [33], [339,01], [53], [328,98], [73], [328,22],
      [14], [328,73], [34], [325,92], [54], [336,60], [74], [337,52],
      [15], [324,98], [35], [328,91], [55], [340,91], [75], [329,69],
      [16], [321,46], [36], [324,38], [56], [336,94], [76], [324,56],
      [17], [343,57], [37], [330,19], [57], [332,26], [77], [335,39],
      [18], [336,78], [38], [325,28], [58], [334,34], [78], [325,71],
      [19], [322,68], [39], [326,90], [59], [326,66], [79], [344,12],
      [20], [319,04], [40], [323,11], [60], [320,75], [80], [332,51],
      table.hline(),
    ) <tab-apendice-capacitores-individuais>
  ]

  #[
    #set text(size: 9.5pt)
    #set par(justify: false)
    #set table(inset: 3.5pt)
    #abnt-tabela(
      title: [Leituras preliminares de impedância do secundário a 1 kHz e ensaio do divisor de 99,5 kΩ da sonda 10×],
      source: [Elaboração própria (2026)],
      columns: (1.2fr, 1.35fr, 1.35fr, 1.45fr),
      table.hline(),
      table.header([Etapa / condição], [Entrada aplicada], [Leitura principal], [Leitura / inferência complementar]),
      table.hline(),
      [LC1020E, 1 kHz, modo série], [0,1 V eficaz], [$L =$ 22,366 mH], [$R =$ 47,335 Ω],
      [LC1020E, 1 kHz, modo série], [0,3 V eficaz (ref.)], [$L =$ 22,392 mH], [$R =$ 47,485 Ω],
      [LC1020E, 1 kHz, modo série], [0,6 V eficaz (6 registros)], [$L =$ 22,396 a 22,399 mH], [$R =$ 47,612 a 47,645 Ω; $X =$ 140,71 a 140,72 Ω; $Q =$ 2,9535; $D =$ 0,3386; $theta =$ 71,31°],
      [Divisor RC sonda 10×], [1 kHz / 10 kHz], [$V_0 =$ 3,150 / 3,000 Vpp], [$V_1 =$ 3,150 / 2,940 Vpp (baixa sensibilidade)],
      [Divisor RC sonda 10×], [100 kHz], [$V_0 =$ 3,130 Vpp], [$V_1 =$ 2,430 Vpp; $C_"sonda" approx$ 13,0 pF],
      [Divisor RC sonda 10×], [200 kHz], [$V_0 =$ 3,170 Vpp], [$V_1 =$ 1,580 Vpp; $C_"sonda" approx$ 13,9 pF],
      [Divisor RC sonda 10×], [300 kHz], [$V_0 =$ 3,190 Vpp], [$V_1 =$ 1,130 Vpp; $C_"sonda" approx$ 14,1 pF],
      table.hline(),
    ) <tab-apendice-secundario-sonda>
  ]

  A @tab-apendice-tomadas-primario apresenta as dez leituras preliminares de
  indutância por tomada do primário,
  acompanhadas do comprimento ativo calculado pela integral de arco da espiral
  nominal de 9 m e da estimativa contínua de Wheeler (observando-se que a
  primeira volta isolada não atende à condição geométrica
  $w > 0","2 overline(r)$ adotada na rotina analítica). A última tomada ocupa
  8,996 m na geometria nominal; o trecho restante aparece como 0,00 m pelo
  arredondamento a duas casas decimais. Quanto às duas séries
  de ressonância do secundário da @tab-resultados-frequencias, mantêm-se registrados
  separadamente: em 22 de novembro de 2026, os picos por contato direto da
  sonda 10× no topo (206 kHz sem terminal, com indicação bruta de 233,75 de
  unidade não confirmada, e 165 kHz com terminal, além de leituras
  exploratórias por antena sem contato entre 360 e 415 kHz sem terminal e cerca
  de 280 kHz com terminal); e, na campanha aberta em 27 de novembro de 2026, os
  mínimos de tensão na base (371 kHz sem terminal e 204 kHz com terminal, com
  distorção harmônica relatada). A @fig-apendice-bancada-instrumentos
  compara registros do osciloscópio com o gerador ajustado em 208 e 204 kHz.

  #[
    #set text(size: 9.5pt)
    #set par(justify: false)
    #set table(inset: 3.5pt)
    #abnt-tabela(
      title: [Série preliminar de indutância do primário por tomada e comprimentos na espiral nominal de 9 m],
      source: [Elaboração própria (2026)],
      columns: (1fr, 1.15fr, 1.15fr, 1.25fr, 1.1fr),
      table.hline(),
      table.header([Tomada (voltas)], [Tubo ativo calc. (m)], [Restante dos 9 m (m)], [Wheeler contínuo (µH)], [Leitura LC1020E (µH)]),
      table.hline(),
      [1], [0,63], [8,37], [0,39 (fora de $w > 0","2 overline(r)$)], [0,3],
      [2], [1,33], [7,67], [1,48], [1,9],
      [3], [2,12], [6,88], [3,22], [3,7],
      [4], [2,98], [6,02], [5,62], [6,1],
      [5], [3,93], [5,07], [8,69], [9,1],
      [6], [4,95], [4,05], [12,47], [12,8],
      [7], [6,05], [2,95], [17,00], [17,2],
      [8], [7,24], [1,76], [22,33], [22,5],
      [9], [8,50], [0,50], [28,49], [28,6],
      [9,375], [9,00], [0,00], [31,02], [30,9],
      table.hline(),
    ) <tab-apendice-tomadas-primario>
  ]

  #abnt-figure(
    grid(
      columns: (1fr, 1fr),
      column-gutter: 6pt,
      foto-painel(image("assets/fotos/fora-da-ressonancia.jpg", width: 100%,
        alt: "Osciloscópio com sinal senoidal mais pronunciado e gerador ajustado em 208 kHz."), [(a) Fora do mínimo: 208 kHz]),
      foto-painel(image("assets/fotos/ressonancia-204-khz.jpg", width: 100%,
        alt: "Osciloscópio com sinal de baixa amplitude e gerador ajustado em 204 kHz."), [(b) Próximo ao mínimo: 204 kHz]),
    ),
    title: [Registros da varredura em torno do mínimo de tensão na base],
    source: [Elaboração própria (2026)],
  ) <fig-apendice-bancada-instrumentos>

  #subtitulo-apendice[Leituras de acoplamento e decaimento da campanha de dezembro]

  A @tab-apendice-leituras-acoplamento reúne as leituras da campanha de dezembro
  empregadas nos cálculos de $M$ e $k$, nas quais $L_a$ e $L_b$ designam as
  duas ligações em série, enquanto $O$ e $S$ correspondem às indicações do
  secundário com o primário aberto e em curto-circuito, respectivamente. A cota
  zero representa a posição de referência adotada nessa rodada, cuja tomada
  ativa não foi registrada.

  #[
    #set text(size: 9.5pt)
    #set par(justify: false)
    #set table(inset: 3.5pt)
    #abnt-tabela(
      title: [Indicações usadas nas estimativas de acoplamento por altura],
      source: [Elaboração própria (2026)],
      columns: (0.95fr, 0.65fr, 0.8fr, 0.85fr, 0.85fr, 0.85fr, 0.85fr),
      table.hline(),
      table.header([Altura (mm)], [$L_p$ (µH)], [$L_s$ (mH)], [$L_a$ (mH)], [$L_b$ (mH)], [$O$ (mH)], [$S$ (mH)]),
      table.hline(),
      [0], [6,8], [22,31], [22,255], [22,358], [22,270], [22,095],
      [+20], [6,8], [22,295], [22,203], [22,392], [22,292], [22,047],
      [+30], [7,0], [22,287], [22,390], [22,180], [22,285], [21,990],
      table.hline(),
    ) <tab-apendice-leituras-acoplamento>
  ]

  No ensaio de decaimento do secundário, as coordenadas listadas na
  @tab-apendice-cursores-ringdown foram lidas por cursores no canal 2 do
  Tektronix MDO3034, sob escalas visíveis de 100 mV por divisão e 4 µs por
  divisão, com taxa de aquisição indicada de 250 milhões de amostras por
  segundo. O intervalo de 30,107 µs entre os dois picos abrange seis ciclos.
  Assim, o período amortecido $T_d$ é de aproximadamente 5,018 µs e
  a frequência amortecida é de 199,3 kHz.

  A média dos intervalos entre picos (30,107 µs) e entre vales (30,310 µs)
  fornece a separação temporal $Delta t approx 30","21$ µs entre os centros dos
  pares. Dividindo o logaritmo da razão das amplitudes pico a pico,
  $ln(432/220) approx 0","675$, por $Delta t$, obtém-se
  $alpha approx 2","23 times 10^4$ s⁻¹, que corresponde a uma constante de tempo
  de amplitude de 44,8 µs. O decréscimo por ciclo é
  $delta = alpha T_d approx 0","112$, o que fornece $Q approx 28$ pela
  @eq-q-decremento.

  Os dois vales registraram 34 mV, embora os picos tenham diminuído de 466 mV
  para 254 mV. As capturas não permitem estabelecer a causa dessa assimetria
  nem confirmar que as leituras vieram da mesma aquisição. Assim, o cálculo
  fornece apenas uma estimativa exploratória, condicionada a tratar as
  amplitudes como amostras de um mesmo decaimento exponencial.

  #abnt-tabela(
    title: [Indicações dos cursores usadas na estimativa de decaimento do secundário],
    source: [Elaboração própria (2026)],
    columns: (1.1fr, 1fr, 1fr),
    table.hline(),
    table.header([Cursor], [Tempo (µs)], [Tensão (mV)]),
    table.hline(),
    [Primeiro pico], [7,503], [466],
    [Primeiro vale], [10,020], [34],
    [Segundo pico], [37,610], [254],
    [Segundo vale], [40,330], [34],
    table.hline(),
  ) <tab-apendice-cursores-ringdown>

  A @fig-apendice-decaimento-complementar reúne dois registros adicionais do
  decaimento, em uma janela temporal mais ampla que a das capturas usadas no
  cálculo com os cursores.

  #abnt-figure(
    grid(
      columns: (1fr, 1fr),
      column-gutter: 6pt,
      image("assets/fotos/decaimento-com-excitacao.jpg", width: 100%,
        alt: "Osciloscópio com uma transição no primeiro canal e oscilações amortecidas no segundo."),
      image("assets/fotos/decaimento-janela-ampla.jpg", width: 100%,
        alt: "Registro complementar no osciloscópio mostrando a diminuição da amplitude ao longo de vários ciclos."),
    ),
    title: [Registros complementares do decaimento do secundário],
    source: [Elaboração própria (2026)],
  ) <fig-apendice-decaimento-complementar>

  #subtitulo-apendice[Rastreabilidade dos arquivos e reprodução computacional]

  Os dados e as rotinas usados nas verificações desta seção estarão disponíveis
  no repositório Git do projeto: *[inserir endereço do repositório]*.

  A verificação automatizada do JavaTC conferiu 80 campos das saídas dos quatro
  casos nominais descritos no Apêndice A. Na análise transitória, o
  reprocessamento das formas de onda dos 48 casos reproduziu as 168
  identificações modais de frequência e amortecimento.

  As grandezas derivadas dos ensaios de bancada foram recalculadas a partir das
  leituras transcritas. Quando não houve exportação da curva, a frequência
  permaneceu registrada como leitura do instrumento. Na análise do ensaio
  funcional, o reprocessamento dos quatro vídeos reproduziu o espectro acústico,
  a variação do brilho e a estimativa dos intervalos com atividade. As
  distâncias até a escada vieram do relato do ensaio, sem confirmação por
  escala nas imagens.
])
