# Roteiro da defesa

**Projeto e validação experimental de uma bobina de Tesla com centelhador baseada em circuitos ressonantes acoplados**  
Guilherme Borges Pagano · Engenharia Elétrica, UFU · Orientação: Prof. Luiz Carlos Gomes de Freitas

**Apresentação:** [`defesa.html`](defesa.html) (21 slides).  
**Tempo de ensaio:** 17 min 25 s de exposição, com 2 min 35 s de folga em um bloco de 20 min. O limite oficial da apresentação precisa ser confirmado. As falas abaixo são pontos de apoio para o ensaio; os comentários sobre as figuras e interações completam a exposição.

**Fio da apresentação:** abrir com o sumário, apresentar os objetivos, relacionar o esquema da bobina com os seis subsistemas do protótipo, mostrar a fabricação e a montagem dos componentes, explicar o centelhador, o circuito primário e a ressonância com animações e o GIF contínuo, e encerrar com os resultados de bancada e operação.

## 01. Abertura (0:00 a 0:30)

**Na tela:** título oficial, autoria, orientação e uma [foto do protótipo em operação](assets/fotos/descarga-operacao-04.jpg) ([slide 01](defesa.html#01)).

**Fala de apoio:** “Bom dia. Esta é a bobina de Tesla construída no trabalho. A foto registra uma descarga durante a operação. A seguir apresento o sumário e sigo pelos objetivos, pela construção, pelo funcionamento e pelos ensaios.”

## 02. Sumário (0:30 a 0:55)

**Na tela:** seis blocos clicáveis que estruturam a defesa: objetivos e visão geral, construção do protótipo, princípio de funcionamento, caracterização em bancada, operação em alta tensão e melhorias e conclusões ([slide 02](defesa.html#02)).

**Fala de apoio:** “A apresentação está organizada em seis etapas: primeiro os objetivos e a visão geral do protótipo; depois a construção de cada subsistema; em seguida o princípio de funcionamento com animações; então os ensaios de bancada e a operação em alta tensão; e, por fim, as melhorias sugeridas e o fechamento.”

## 03. Objetivos do trabalho (0:55 a 1:30)

**Na tela:** objetivo geral e síntese dos três blocos de objetivos específicos: projetar e construir, caracterizar em bancada e caracterizar em operação ([slide 03](defesa.html#03)).

**Fala de apoio:** “O objetivo geral deste trabalho foi avaliar até que ponto o modelo de circuitos ressonantes acoplados prevê as frequências do protótipo em baixa energia, e investigar como o centelhador rotativo influencia os disparos, a recarga do capacitor e as descargas. O trabalho se dividiu em projetar e montar a bobina, caracterizá-la em bancada e registrá-la em operação.”

## 04. O que é uma bobina de Tesla? (1:30 a 2:10)

**Na tela:** [esquema fornecido para a apresentação](images.jpg) no lugar do bloco de texto, ao lado da [foto do protótipo](assets/fotos/montagem-2.jpg) ([slide 04](defesa.html#04)).

**Fala de apoio:** “A bobina de Tesla é um transformador ressonante com núcleo de ar. Neste esquema conceitual, a fonte carrega o capacitor de alta tensão. O centelhador fecha a malha com o primário, que transfere energia ao secundário pelo campo magnético. O toroide fica no topo. Vamos localizar esses elementos na montagem real.”

**Cuidado na explicação:** o desenho é um esquema conceitual, não a documentação das ligações completas do protótipo.

## 05. O que foi construído? (2:10 a 3:05)

**Na tela:** [montagem final](assets/fotos/montagem-3.jpg) ampliada, ocupando toda a altura útil ao lado do título e dos seis itens: toroide, secundário, primário, MMC, centelhador e fonte primária ([slide 05](defesa.html#05)).

**Ação na tela:** clicar nos itens 1 a 6 para destacar a bolinha correspondente na fotografia, descendo do topo até a fonte na base.

**Fala de apoio:** “No topo está o toroide; abaixo dele, o secundário e a espiral do primário. Descendo pelos compartimentos, aparece o banco capacitivo modular, ou MMC, que armazena a energia para a oscilação. Depois vem o centelhador rotativo, que chaveia essa energia, e, na base, os dois transformadores da fonte de alta tensão que alimenta a recarga.”

## 06. Um enrolador para o secundário (3:05 a 4:05)

**Na tela:** [enrolador motorizado](assets/fotos/enrolador-secundario.jpg) ao lado do [secundário pronto](assets/fotos/secundario.jpg), com destaque para ≈ 1.100 voltas comandadas ([slide 06](defesa.html#06)).

**Fala de apoio:** “Para fabricar o secundário, montamos um enrolador próprio com motor de passo de velocidade ajustável e guia manual do fio, usando peças estruturais modeladas no FreeCAD e impressas em 3D. A telemetria do motor registrou cerca de 1.100 voltas comandadas, coerentes com a meta de projeto e servindo como referência de fabricação.”

## 07. Como o toroide foi construído? (4:05 a 4:55)

**Na tela:** [vista superior](assets/fotos/toroide-1.jpg) e [vista oblíqua](assets/fotos/toroide-2.jpg) do terminal, com as dimensões nominais indicadas ([slide 07](defesa.html#07)).

**Fala de apoio:** “O toroide foi construído com duto corrugado de alumínio conformado em anel e uma peça central metálica para integrar o terminal. A geometria nominal é de 500 milímetros de diâmetro externo, seção de 100 milímetros e peça central de 300 milímetros. As fotos mostram a junção do duto e a região de fixação. Esse conjunto acrescenta capacitância ao topo, e seu efeito sobre a frequência aparece nos ensaios seguintes.”

**Cuidado na explicação:** as fotos registram o terminal construído, não todas as etapas da fabricação. As dimensões são nominais, conforme a monografia.

## 08. Das placas ao conjunto montado (4:55 a 5:45)

**Na tela:** tríptico com [fabricação das placas](assets/fotos/fabricacao-placas-mmc.jpg), [banco capacitivo montado](assets/fotos/mmc-montado.jpg) e [protótipo integrado](assets/fotos/montagem-1.jpg) ([slide 08](defesa.html#08)).

**Fala de apoio:** “O banco capacitivo primário foi construído de forma modular em cinco placas, com conferência individual da capacitância antes da montagem final. A terceira foto mostra a integração nos compartimentos sobrepostos sob os enrolamentos, com os suportes do primário permitindo ajustar a posição relativa para estudar o acoplamento.”

## 09. Como o primário foi construído? (5:45 a 6:35)

**Na tela:** [foto da espiral e da tomada](assets/fotos/espiral-e-tomada.jpg), com os pontos de construção: tubo de cobre, suportes e ajuste do trecho ativo ([slide 09](defesa.html#09)).

**Fala de apoio:** “O primário foi construído como uma espiral plana de tubo de cobre de um quarto de polegada, com cerca de nove metros bobinados. Os apoios posicionam as espiras ao redor do secundário, com vão nominal de 6,35 milímetros. A tomada móvel permite escolher o trecho ativo para a sintonia sem cortar o tubo, mantendo o restante como margem de ajuste. Na foto também aparece o anel de guarda externo.”

**Cuidado na explicação:** distinguir o comprimento bobinado do trecho ativo e do anel de guarda. As dimensões apresentadas são as nominais documentadas, não uma nova medição da fotografia.

## 10. A fonte primária de alta tensão (6:35 a 7:25)

**Na tela:** [recorte da base do protótipo](assets/fotos/fonte-primaria-detalhe.jpg), derivado de `montagem-2.jpg`, com os transformadores e três pontos sobre alimentação e recarga ([slide 10](defesa.html#10)).

**Fala de apoio:** “Na base ficam os dois transformadores de micro-ondas, ou MOTs, adotados para a alimentação em alta tensão. A função da fonte é recarregar o capacitor primário antes dos disparos. Na configuração de referência descrita na monografia, esse par alimenta um dobrador de dois ramos. Os capacitores da fonte de recarga são distintos do MMC, que pertence ao tanque ressonante. Os transformadores foram caracterizados individualmente, mas não quantificamos a saída em carga nem o desempenho da fonte integrada.”

**Cuidado na explicação:** a fotografia não comprova todas as ligações do esquema de referência; a correspondência integral com a montagem física permanece em aberto na monografia. Não apresentar o estudo de recarga como medição da fonte completa.

## 11. Como funciona o centelhador rotativo? (7:25 a 8:15)

**Na tela:** modelo animado do centelhador ao lado da [fotografia do centelhador fabricado](assets/fotos/centelhador-superior.jpg), sem os gráficos laterais ([slide 11](defesa.html#11)).

**Ação na tela:** a animação roda automaticamente em rotação de 50% (desacelerada para fins didáticos), sem botões de controle. Apontar recarga, alinhamento e extinção.

**Fala de apoio:** “O centelhador rotativo funciona como a chave de alta tensão do primário. Enquanto a haste central está fora de alinhamento, a fonte recarrega o capacitor $C_p$. No alinhamento com um par oposto de eletrodos fixos, o ar rompe simultaneamente em dois arcos em série, fechando a malha $LC$ e liberando um surto de alta frequência. Ao continuar girando, o afastamento ajuda a extinguir o arco. Aumentar a velocidade de 50% para 100% eleva a frequência dessas janelas mecânicas de disparo.”

## 12. Como o circuito primário oscila? (8:15 a 9:10)

**Na tela:** animação do circuito $LC$ primário, sem gráficos, ao lado da [fotografia da espiral e da tomada de sintonia](assets/fotos/espiral-e-tomada.jpg) ([slide 12](defesa.html#12)). O detalhamento da fabricação está no slide 09.

**Ação na tela:** a animação roda automaticamente em oscilação ideal e velocidade normal, sem botões de controle, mostrando cargas, corrente e campos.

**Fala de apoio:** “Quando o centelhador conduz, o capacitor e a bobina primária formam uma malha oscilatória. A energia passa do campo elétrico do capacitor para o campo magnético da bobina e volta ao capacitor com polaridade invertida. A animação mostra essa troca. A espiral construída, mostrada antes, faz parte dessa malha. Com perdas, a oscilação vai diminuindo.”

## 13. Ressonância e campos magnéticos (9:10 a 10:05)

**Na tela:** GIF local de 18 segundos, obtido dos segundos 20 a 38 do recorte anterior, correspondentes a 12:10–12:28 do vídeo original *How a Tesla Coil Works ⚡ How to Make a Tesla Coil ⚡ Nikola Tesla*, do canal VirtualBrain [ENG] ([slide 13](defesa.html#13)).

**Ação na tela:** a animação começa automaticamente e repete em loop, sem áudio ou clique em reproduzir. Comentar durante um ou dois ciclos. O GIF funciona sem internet; com preferência por movimento reduzido, exibe-se um quadro estático.

**Fala de apoio:** “Esta animação do canal VirtualBrain ilustra o reforço em ressonância. A corrente alternada no primário produz um campo magnético variável que excita o secundário. A sintonia entre os circuitos favorece a transferência de energia e a elevação da tensão. As regiões desenhadas representam os campos de forma didática: não são medições do nosso protótipo.”

**Cuidado na explicação:** a analogia do pêndulo ajuda a visualizar a sintonia, mas não significa que o centelhador dispare a cada ciclo de radiofrequência. Cada disparo inicia um transitório com vários ciclos; a cadência mecânica é distinta da frequência ressonante.

## 14. A ressonância no osciloscópio (10:05 a 11:05)

**Na tela:** duas capturas de bancada, [fora da ressonância](assets/fotos/fora-da-ressonancia.jpg) e [perto do mínimo de tensão em 204 kHz](assets/fotos/ressonancia-204-khz.jpg) ([slide 14](defesa.html#14)).

**Fala de apoio:** “Em baixa energia, antes de ligar a alta tensão, varremos a frequência com gerador de sinais observando a tensão na base do secundário. Fora da ressonância, o sinal mantém amplitude maior; ao se aproximar da frequência natural, observa-se um mínimo nítido de tensão — aqui em 204 quilohertz com o terminal instalado.”

## 15. Quanto o terminal mudou a frequência? (11:05 a 12:20)

**Na tela:** gráfico comparativo entre valor medido pela base e previsão do modelo ([slide 15](defesa.html#15)):

- Sem terminal: **376,22 kHz** previstos e **371 kHz** medidos; desvio nominal **+1,41%**.
- Com terminal: **198,44 kHz** previstos e **204 kHz** medidos; desvio nominal **−2,72%**.

**Fala de apoio:** “Sem o terminal, medimos 371 quilohertz contra 376,22 previstos. Com o terminal, a frequência caiu para 204 quilohertz contra 198,44 previstos. O terminal altera fortemente a capacitância do topo e, nas duas condições, o desvio nominal em relação ao modelo ficou abaixo de 3%, o que sustenta o circuito equivalente como boa primeira aproximação nesse arranjo.”

**Se surgir a coincidência dos 204 kHz:** a mesma frequência foi observada em outra varredura, do tanque primário com o secundário removido — foram duas medições independentes.

## 16. A sonda também fez diferença (12:20 a 13:15)

**Na tela:** contraste entre **204 kHz** (mínimo de tensão na base) e **165 kHz** (sonda em contato no topo) ([slide 16](defesa.html#16)).

**Fala de apoio:** “Também testamos a influência da instrumentação. Encostar a sonda diretamente no topo fez a leitura cair de 204 para 165 quilohertz, porque a capacitância da sonda carrega o ressonador e muda o arranjo de medição. Como a repetibilidade da varredura e o carregamento residual não foram quantificados, o orçamento de incerteza ficou parcial — por isso reportamos desvio nominal sem afirmar compatibilidade estatística.”

## 17. O que o áudio indicou? (13:15 a 14:10)

**Na tela:** barras comparativas da taxa exploratória de disparos por segundo: **≈ 160** no ajuste de 50% e **≈ 350** no ajuste de 100% ([slide 17](defesa.html#17)).

**Fala de apoio:** “Passando à operação em alta tensão, investigamos a cadência de disparos pelo registro acústico. Dividindo o áudio em janelas ativas e inativas, sob a hipótese de um disparo por janela ativa, estimamos cerca de 160 disparos por segundo em 50% do controlador e cerca de 350 em 100%. É uma taxa exploratória, sem contagem individual de eventos e sem medição direta da tensão do capacitor no instante de disparo.”

## 18. Descargas contra o alvo (14:10 a 15:20)

**Na tela:** [foto da descarga atingindo a escada](assets/fotos/descarga-escada-02.jpg) (com botão **Carregar vídeo local** para reprodução demonstrativa) e painéis **110 cm** (recorrente) e **115 cm** (ocasional) ([slide 18](defesa.html#18)).

**Ação na tela:** se o vídeo local estiver preparado antes da defesa, reproduzir um trecho curto de 15 a 20 s enquanto comenta o ensaio.

**Fala de apoio:** “Nos ensaios operacionais contra a escada metálica como alvo, registramos descargas atingindo o alvo repetidamente a 110 centímetros e ocasionalmente até 115 centímetros de distância horizontal. Como não houve uma série sistemática de alcances variando o ajuste do controlador, o ensaio não quantificou o efeito da cadência sobre a distância atingida.”

## 19. O que fazer diferente no próximo protótipo? (15:20 a 16:05)

**Na tela:** três frentes de melhoria ao lado do [modelo em FreeCAD](assets/fotos/montagem-freecad.jpg) ([slide 19](defesa.html#19)).

**Fala de apoio:** “Para um próximo ciclo, três ações resolvem essas lacunas: preparar o retorno de RF e exportar todas as formas de onda em bancada; adotar registro capaz de separar disparos individuais e repetir as medições de alcance em cada ajuste do centelhador; e avaliar, em condições controladas, a proteção contra transitórios de RF e o uso modular com menos placas no banco capacitivo.”

## 20. Os objetivos foram atendidos? (16:05 a 16:45)

**Na tela:** barra de síntese dos 11 objetivos específicos: **5 atendidos** (1 a 5), **5 parcialmente atendidos** (6, 7, 9, 10 e 11) e **1 não atendido** (objetivo 8) ([slide 20](defesa.html#20)).

**Fala de apoio:** “Fazendo o balanço dos onze objetivos específicos da monografia: cinco foram plenamente atendidos — revisão, modelagem, dimensionamento, comparação com JavaTC e simulação; cinco foram parcialmente atendidos devido às lacunas de registro e incerteza experimental; e um não foi atendido, justamente a curva experimental de separação modal do conjunto acoplado.”

## 21. O que o protótipo demonstrou (16:45 a 17:25)

**Na tela:** [vídeo em loop automático](assets/videos/descarga-encerramento.mp4) no lugar da fotografia de encerramento e três sínteses finais ([slide 21](defesa.html#21)).

**Fala de apoio:** “Em resumo, o trabalho entregou uma bobina de Tesla funcional e operada, confirmou em bancada o efeito do terminal capacitivo com desvios nominais abaixo de 3% pela base e demonstrou descargas recorrentes contra alvo a 110 centímetros. Muito obrigado pela atenção, fico à disposição da banca.”

## Material de reserva para a arguição

- **“O título diz validação experimental. Qual foi o alcance?”** A bancada sustenta a aproximação da ressonância do secundário no arranjo de varredura pela base. As frequências e o amortecimento dos modos acoplados tiveram verificação analítica e numérica, com confronto de bancada pendente.
- **“Qual foi o papel de cada simulador?”** O JavaTC serviu para comparar o dimensionamento em quatro configurações nominais. Rust e ngspice serviram à verificação numérica de 48 casos do circuito equivalente. Manter o [circuito equivalente](assets/modelagem/rlc-acoplado.svg), um [transitório representativo](assets/modelagem/transitorio-sim2.svg) e o [gráfico dos modos previstos](assets/resultados/modos-calculados.svg) disponíveis.
- **“Se o desvio foi inferior a 3%, por que não afirmar compatibilidade?”** O desvio compara dois valores centrais. A compatibilidade depende da incerteza expandida da diferença, que não pôde ser calculada integralmente. Ter à mão a tabela de discrepâncias e o Apêndice C.
- **“Por que o JavaTC previu cerca de 221 kHz com terminal?”** A configuração nominal do JavaTC resultou em menor capacitância equivalente do secundário. A geometria nominal não incluía a peça central metálica e outros detalhes da montagem; o confronto não isolou o efeito de cada diferença.
- **“O que significa o fator de qualidade próximo de 28?”** É uma estimativa exploratória do decaimento do secundário na montagem de medição, com o resistor de excitação conectado. A forma de onda completa não foi exportada, e o valor não descreve os modos do conjunto acoplado.
- **“A cadência maior produziu descargas mais longas?”** Os registros acústicos forneceram estimativas para dois ajustes. A ausência de uma série de alcances por ajuste e de uma medição da tensão de disparo impede estabelecer essa relação.
- **“Todos os objetivos foram atingidos?”** A monografia classifica cinco como atendidos, cinco como parcialmente atendidos e um como não atendido: a obtenção experimental da curva de separação modal. O [slide 20](defesa.html#20) sintetiza os onze itens.

**Se o limite for 15 min:** reservar 2 min para 01 a 05; 3 min para 06 a 10; 2 min 10 s para 11 a 13; 2 min 30 s para 14 a 16; 2 min 30 s para 17 e 18; 1 min 10 s para 19; e 1 min 40 s para 20 e 21. Total: 15 min. Comentar um ou dois ciclos do GIF, sem pausas extras.

Base: [`main.typ`](main.typ), capítulos “Introdução”, “Modelagem matemática e simulação”, “Projeto, dimensionamento e construção do protótipo”, “Resultados e discussão” e “Conclusões”.
