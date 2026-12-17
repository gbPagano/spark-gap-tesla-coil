# Hipóteses, equações e domínio de validade

## 1. Princípio de modelagem

Usar o modelo mais detalhado **cujos parâmetros possam ser declarados**;
separar implementação de uma lei física de identificação dos seus parâmetros.
Uma curva inventada de saturação não é mais realista que um modelo linear
assumido. Todas as saídas continuam condicionais, mesmo com parâmetros
fornecidos posteriormente pelo usuário.

### Inventário das hipóteses do exemplo

| Parte | Origem / tratamento | O que não está identificado |
| --- | --- | --- |
| Rede | 220 V/60 Hz informados; senoide ideal com 1 mΩ série herdado | Impedância real da instalação, distorção e proteção |
| T1/T2 | Relações, resistências e dispersões do snapshot `../eletrica/estudo-dobrador/entrada-mots.json` | Variação térmica, comportamento além dos pontos de ensaio e integridade dielétrica |
| Dispersão | Toda colocada no lado AT, constante | Divisão física entre enrolamentos e saturação dos shunts |
| Magnetização do exemplo | Rc/Lm dos diagnósticos condicionais anteriores | Curva fluxo–corrente, histerese, remanência e perdas dependentes da frequência |
| Nova confirmação de I0 | Usuário informou que repetiu e os valores coincidiram | Não foram fornecidos novos traços, instrumento ou curva de excitação; nenhuma nova precisão foi inferida |
| Associação | Entradas em paralelo; AT aditiva com centro aterrado | Verificação física conjunta, polaridades e isolação não simuladas como aprovadas |
| Limitador | R e/ou L na entrada comum, somente quando explicitamente preenchidos | Saturação, perdas de núcleo e temperatura de um reator real |
| Dobrado opcional | Dois Cm, diodos PWL e capacitância paralela fixa | Recuperação reversa, avalanche, capacitância variável e associação de peças reais |
| Filtro | Duas resistências de 100 Ω e 500 pF diferencial herdados | Valores, dissipação admissível, indutâncias de conexões e coordenação de proteção |
| RF | Ls/Cs nominais do estudo anterior; k=0,15, Rp=0,1 Ω, Rs=200 Ω | Parâmetros modais medidos, perdas dependentes da frequência e efeitos distribuídos |
| MMC | Cp ideal do tanque; Rp é perda série RF agregada | ESR/ESL próprios do banco, partilha entre peças, reversão admissível e temperatura não identificadas |
| Sintonia | Lp obtido de Ls·Cs/Cp e razão de frequência configurada | Sintonia sob carga e indutância real de conexões; nenhum ajuste automático ao melhor arco |
| Rotor | RPM constante e apresentações uniformes | Dinâmica motor/controlador, deriva, folgas e ruptura em função da posição |
| Janela | 2,16° comandados, primeira apresentação a 1/800 s no exemplo | Janela geométrica e extinção reais; duas folgas em série contadas como um evento |
| Gap legado | 1 Ω ligado, 1 GΩ desligado, ruptura de 5 kV | Resistência real, erosão, termodinâmica, reinício e extinção física |
| Mayr opcional | Lei de condutância com parâmetros explícitos | Nenhum parâmetro RF calibrado; não usado como previsão de diâmetro |
| Saída legada | Resistor de 2 MΩ | Não é uma descarga no ar nem uma potência medida no streamer |
| Parasitismos | Capacitores declarados, inclusive os 20/10 pF RF herdados | Rede parasita real e capacitância entre enrolamentos dos MOTs |
| Estado inicial | Zero energia elétrica e zero remanência | Estado de uma máquina já operando; requer transiente de acomodação |
| Proteções | Não modeladas como atuantes | Safety gap, MOVs, fusíveis, disjuntores, seletividade e intertravamentos |

O JSON repete a proveniência nos componentes e inclui uma lista obrigatória
de hipóteses. Não há `gmin` global ou resistor escondido para fazer uma
topologia singular funcionar. Os capacitores e condutâncias de fuga que
regularizam fisicamente os modelos ficam explícitos.

## 2. Sistema elétrico e conservação

O sistema é montado diretamente como DAE nodal modificada:

\[
C\dot x+f(x,t)=0.
\]

`x` contém tensões nodais, correntes de ramos, fluxos concatenados dos
núcleos e, quando habilitado, o logaritmo da condutância do arco. O terra
não é uma incógnita. Os transformadores ideais impõem `v_AT=a v_prim` e
`i_prim=-a i_AT` na convenção passiva; o segundo tem polaridade AT invertida
em relação ao centro, não alimentação de entrada invertida.

Nos dois indutores RF:

\[
\begin{bmatrix}L_p&M\\M&L_s\end{bmatrix}\dot i
=\begin{bmatrix}v_p-R_pi_p\\v_s-R_si_s\end{bmatrix},
\qquad M=k\sqrt{L_pL_s}.
\]

A energia inclui **M·ip·is**, todas as capacitâncias e os núcleos, não apenas
`Cp V²/2`. Fonte e filtros permanecem conectados. Abertura do gap não apaga
carga de capacitor ou corrente de indutor. O resíduo entre energia de entrada,
perdas e variação armazenada é publicado, não corrigido artificialmente.

## 3. Magnetização por fluxo concatenado

Usa-se `lambda` em **V·s = espira·Wb**, referido ao enrolamento de entrada:

\[
\dot\lambda=v_{núcleo},\qquad i_m=F(\lambda),\qquad
W_m=\int_0^\lambda F(u)\,du.
\]

- `linear`: F(lambda)=lambda/Lm, explicitamente sem saturação.
- `flux_current`: interpolação linear por trechos de pares
  `[lambda_em_Vs, corrente_em_A]`, com coordenadas finitas, crescentes,
  pontos positivos/negativos e origem. Energia integrada exatamente nos
  segmentos. **Valores fora da curva provocam erro**, não extrapolação.
- `missing`: pode ser inspecionado, mas impede construir/executar o circuito.

Não se completa automaticamente a metade negativa de uma curva; fazê-lo
exigiria assumir simetria. Uma curva unívoca não representa histerese.
O resistor Rc é uma aproximação separada de perda; não é uma extração de
perdas reais em todos os regimes. Colocar toda a dispersão na AT modifica a
relação entre excitação e o ensaio de curto: a discrepância histórica dos
modelos lineares não foi resolvida pelo simples porte para Rust.

## 4. Cres e fonte

O diagnóstico `Cres=1/[(2πf)²(Lsigma1+Lsigma2)]` usa dispersão referida à AT,
não soma Lm a ela. Ele corresponde à referência CA linear entre as saídas
externas; **não é a ressonância completa do dobrador**. A excitação entra
nas equações do circuito e na corrente resultante da rede.

Não se usa corrente em vazio subtraída aritmeticamente de uma corrente
permitida. Também não se usa V×I como potência ativa, nem P0 integralmente
como perda de núcleo. O fator de potência calculado usa tensão/corrente RMS
e potência ativa no intervalo observado.

## 5. Dois modelos de gap e três de saída

### Prescrito, para regressão

Dispara somente dentro da apresentação e acima do limiar, mantém condução
até o fim da janela e então troca a condutância. É deliberadamente uma
hipótese de comparação, **não extinção calculada**. Esta versão tem bordas
ideais, diferentemente das rampas de 1 µs do estudo Python antigo.

### Mayr regularizado, para sensibilidade

`g=gmin exp(q)`, i=g·v. A variante implementada é:

\[
\tau\dot q=(1-g/g_{max})\frac{v^2g}{P}-(1-g_{min}/g).
\]

Os fatores nos limites são uma **modificação declarada** da equação clássica
de Mayr, para manter limites finitos. Não se afirma implementação do modelo
híbrido Cassie–Mayr de Tseng et al. Os expoentes são limitados nas tentativas
de Newton; estados aceitos fora dos limites são recusados para reduzir o passo.

Ruptura usa limiar, apresentação e tempo de recuperação explícitos. Na
ignição, apenas q recebe uma semente de condutância; nenhum estado elétrico
é reinicializado. O desaparecimento do canal é definido por g de extinção,
com recuperação dielétrica por atraso configurado. Após a separação dos
eletrodos, a condução **pode continuar**; o fator de resfriamento externo à
janela é parâmetro fenomenológico, não inferido de RPM automaticamente.

O estado q não é uma medição de temperatura nem uma energia térmica calibrada.
O balanço elétrico contabiliza v·i como energia entregue à carga/gap, mas
não resolve sua divisão em luz, ionização, calor, expansão e eletrodos.
Todos esses parâmetros exigem ajuste às formas de onda; parâmetros de um
disjuntor de potência não foram copiados para o centelhador RF.

Campos do objeto `model` de Mayr, todos obrigatórios:

| Campo JSON | Unidade / significado |
| --- | --- |
| `tau_s` | Segundos; constante de tempo |
| `cooling_w` | Watts; potência de resfriamento de referência |
| `g_min_siemens`, `g_max_siemens` | Siemens; limites declarados da condutância |
| `seed_siemens` | Siemens; semente de ignição, não tempo de atraso |
| `extinction_siemens` | Siemens; limiar de extinção, não duração |
| `recovery_s` | Segundos; atraso de recuperação após extinção |
| `breakdown_v` | Volts; limiar de reinício, não derivado automaticamente da folga |
| `outside_cooling_factor` | Adimensional, maior ou igual a 1; modifica resfriamento fora da janela |
| `provenance` | Origem dos parâmetros, método de ajuste ou hipótese explícita |

Não foi distribuído um exemplo operacional de Mayr com números inventados;
os únicos números desse modelo no pacote são fixtures sintéticas dos testes.

### Saída

- `open`: sem carga de condução adicional.
- `fixed_rc`: resistor e capacitância opcionais, para identificação/comparação.
- `grounded_arc`: o mesmo surrogate Mayr, sem rotor, para **arco até alvo**.

Nenhuma dessas opções calcula crescimento de streamers livres. Cs e as
capacitâncias adicionais são fixas no tempo; não há lei escondida de
comprimento versus energia. A função `optical_fwhm` apenas mede um perfil
fornecido, com saturação e resolução verificadas; não mede imagens sozinha.

## 6. Integração, erro e desempenho

Trapezoidal implícito com Newton e Jacobiano analítico. Inicialização e
mudanças discretas usam Euler implícito para amortecer transientes numéricos;
isso introduz **amortecimento numérico**, exposto no resíduo energético e
testado separadamente. A duplicação de passo compara um passo com dois meios
passos; aceita o resultado dos dois meios passos, sem extrapolação de estados.

Tolerâncias têm escalas próprias para volts, amperes, V·s e log-condutância.
As linhas do Jacobiano são equilibradas antes da fatoração LU; singularidades
e falhas de Newton são erros, não casos de sucesso. Fatorações lineares são
reutilizadas por passo, método e estado discreto. Não há reutilização indevida
da mesma fatoração para um diodo ou núcleo não linear.

O integrador limita passos nas bordas do rotor e no início da observação.
Detecta cruzamentos de ruptura/extinção nos pontos intermediário/final e
reduz o passo até a tolerância de evento. **Não é localização analítica de
todos os zeros:** múltiplos cruzamentos dentro de um passo podem escapar.
Por isso o passo máximo precisa resolver RF e parasitismos e a verificação
com passos menores continua obrigatória. Não foi implementada aceleração
multiescala que pule trens RF ou atribua a eles rendimento fixo.

RMS usa integração do quadrado da interpolação linear entre pontos internos;
potências usam quadratura trapezoidal. Picos são máximos amostrados, não
extremos analíticos. O CSV é reduzido; métricas usam ambos os meios passos
aceitos, não a versão reduzida. Não se alega convergência física por passar
nos testes unitários.
