# Agrupamento dos 80 capacitores em cinco placas de 16 em série

## Origem e identificação

- Entrada: `medicoes-capacitores.csv`, conferida com `medicoes.raw`.
- Valores interpretados em nF; o índice original identifica a peça física.
- Todas as 80 peças são utilizadas exatamente uma vez, com 16 por placa.
- Saída detalhada: `agrupamento-capacitores.csv`.
- `ordem_lista` é apenas a ordem crescente dos índices dentro de cada grupo;
  não identifica posição física, referência C1–C16 do KiCad ou sequência de
  ligação. Nenhum arquivo do circuito ou da placa foi alterado.
- Foram recomendados na conversa 1 kHz, 0,6 V RMS e bias desligado, mas as
  condições efetivamente usadas, a compensação OPEN/SHORT e a incerteza do
  instrumento não foram confirmadas junto ao envio dos valores.

## Critério de distribuição

Para cada placa, calculou-se a capacitância equivalente em série:

```text
C_placa = 1 / soma(1 / C_i), com 16 capacitores por placa.
```

Foi usada busca heurística com 100 partidas aleatórias (semente 20261117),
refinadas por trocas de uma ou duas peças entre placas, reduzindo a dispersão
das somas dos inversos. Entre as soluções, selecionou-se a de menor diferença
entre a maior e a menor capacitância equivalente. Não há demonstração de ótimo
global. Não se empregou a soma aritmética das capacitâncias como critério.

As capacitâncias finais foram recalculadas com aritmética decimal de 50 dígitos.
Os dígitos adicionais abaixo servem apenas para auditar o cálculo e **não**
representam a exatidão das medições nem a diferença física garantida entre placas.

| Placa | Índices originais dos capacitores | C série calculada (nF) |
| --- | --- | ---: |
| 1 | 1, 2, 15, 17, 18, 30, 32, 45, 51, 57, 60, 61, 62, 69, 75, 80 | 20,576513125 |
| 2 | 3, 6, 9, 10, 19, 21, 34, 37, 39, 40, 44, 47, 56, 58, 73, 79 | 20,576512627 |
| 3 | 4, 8, 11, 12, 23, 25, 33, 35, 52, 53, 59, 67, 68, 74, 77, 78 | 20,576513096 |
| 4 | 5, 13, 16, 24, 27, 29, 36, 38, 48, 50, 54, 55, 64, 65, 66, 70 | 20,576512565 |
| 5 | 7, 14, 20, 22, 26, 28, 31, 41, 42, 43, 46, 49, 63, 71, 72, 76 | 20,576513059 |

- Na precisão útil para apresentação, todas ficam em aproximadamente **20,5765 nF**.
- Diferença máxima calculada: aproximadamente **0,000000560 nF**,
  ou **0,00000272%** da média das placas.
- Cinco placas em paralelo: aproximadamente **102,8826 nF**, no modelo ideal
  baseado nas medições de entrada, não medição do banco montado.

## Ressalvas antes da montagem

- **Remedir a peça nº 46:** 346,91 nF, equivalente a aproximadamente +5,12%
  sobre 330 nF. O limite anunciado de +5% é 346,50 nF. A leitura está 0,41 nF
  acima dele; sem a incerteza de medição não se conclui reprovação definitiva.
  Ela foi mantida na placa 5 para atender à divisão das 80 peças. Se o valor
  mudar ou a peça for substituída, recalcular o agrupamento.
- A diferença numérica entre as placas é muito menor que o passo de 0,01 nF
  registrado para cada leitura; não faz sentido garanti-la fisicamente.
- Conferir a capacitância de cada placa montada, em condições iguais, antes
  de comparar os resultados com o cálculo.
- Igualar capacitância não iguala ESR, perdas, corrente admissível, isolação
  ou divisão dinâmica de tensão. Este agrupamento não qualifica os CBB81 para
  RF/pulsos e não autoriza energização do MMC.

## Medições das cinco placas montadas

O pesquisador informou a montagem das cinco placas e as leituras abaixo,
**já com os parafusos**, em 19/11/2026. Pediu expressamente para não considerar
a ordem: não se atribuem estas leituras às placas numeradas no agrupamento.
Os números de registro do arquivo `medicoes-placas-montadas.csv` identificam
somente as leituras, não as placas físicas.

Valores recebidos: **20,588; 20,592; 20,593; 20,594; 20,596 nF**.

- Média: **20,5926 nF**.
- Diferença entre a maior e a menor leitura: **0,008 nF = 8 pF**,
  aproximadamente **0,03885% da média**.
- Maior desvio absoluto em relação à média: aproximadamente **0,02234%**.
- Soma das leituras: **102,963 nF**. Esta é a estimativa por soma para as cinco
  placas em paralelo, não uma leitura direta do banco completo interligado.
- A soma está aproximadamente **0,07818% acima** dos 102,8825645 nF calculados
  a partir das medições individuais. Não se atribui a diferença aos parafusos:
  não há comparação controlada antes/depois nem incerteza caracterizada.

As leituras indicam bom equilíbrio de capacitância entre placas nas condições
do ensaio informado. Frequência, amplitude, bias, compensação e condições de
medição desta etapa não foram confirmados. Sem esses dados e a incerteza do
instrumento, não se estabelece a significância metrológica das diferenças.
O recebimento destas leituras não confirma uma nova medição da peça nº 46,
nem qualifica isolação, perdas ou operação RF/pulsada do banco.
