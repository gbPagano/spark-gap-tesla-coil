# Consolidação de SIM.2

Os integradores continuam na crate Rust: `sim21` e o ngspice que ela inicia.
Estes scripts Python apenas conferem arquivos, avaliam soluções analíticas,
identificam modos, desenham gráficos e coordenam chamadas explícitas ao binário
Rust. Requerem NumPy e Matplotlib, já presentes no ambiente; não usam SciPy.

Os comandos partem da raiz do repositório. Para executar um piloto ou uma
campanha, instale ngspice e compile o binário:

```sh
cargo build --manifest-path simulador-rs/Cargo.toml --locked --release --bin sim21
```

A análise usa `docs/calculos/consistencia-mod32.py` e
`docs/calculos/recarga-mots-rc-xm.py`. A consolidação também confere os hashes
das fontes registradas no manifesto. Esses arquivos ficam na pasta local
`docs/`, ignorada pelo Git. Use diretórios de saída novos nos comandos abaixo.

## 1. Piloto de refinamento

Os critérios estão em `criterios-sim2.json` e são copiados para a saída antes
das integrações novas. A meta é **0,01%** de erro de estado escalonado em 1 ms,
com resíduo energético até `1e-5`, critérios de identificação modal e comparação
entre rotas. Não são incertezas ou tolerâncias físicas.

```sh
python -B simulador-rs/analise/sim2.py pilot --manifest simulador-rs/examples/sim21-four-mmc.json --out simulador-rs/resultados/sim2-piloto-r2
```

Nove casos cobrem k=0, fraco/forte, ausência de perdas, mesmos Q, mesmos ohms e
os extremos dos bancos, incluindo 16S5P/k=0,30 sem perdas, que expôs a estagnação
do resíduo linear. Cada caso usa h, h/2 e h/4. A janela de 1 ms e todos os
parâmetros elétricos ficam fixos. A saída de visualização permanece em resolução
aproximadamente constante; passo máximo interno e saída não são confundidos.
As tolerâncias ngspice ficam fixas: o estudo não demonstra separadamente
independência em relação às tolerâncias.

Os casos preliminares só podem ser reutilizados quando a configuração efetiva
e o hash da implementação coincidem e os dados passam na conferência de hashes.
O piloto r2 usa todas as 27 trajetórias novas, por ter mudado a implementação.
Um critério não cumprido interrompe a promoção à campanha, sem nova tentativa
automática ou mudança dos limites.

## 2. Campanha de 48 casos

```sh
python -B simulador-rs/analise/sim2.py campaign --manifest simulador-rs/examples/sim21-four-mmc.json --pilot simulador-rs/resultados/sim2-piloto-r2 --out simulador-rs/resultados/sim2-campanha-r2
```

Exige um piloto aceito sob os mesmos critérios. Usa o refinamento selecionado
4, isto é, 8192 passos por período rápido. Reutiliza os nove casos finos do
piloto, verificando parâmetros/versão/hashes; os demais são novos destinos.
Cada caso é sequencial, tem limite de 180 s para a chamada Rust (o filho
ngspice mantém seu limite de 60 s) e exige 3 GiB livres antes de iniciar.
Não é a campanha do circuito completo de MOTs/gap.

Para conter o volume, somente os **novos** `native.csv`, `ngspice.csv` e
`reference.dat` são arquivados em gzip sem perda. Comparam-se hashes dos bytes
originais e dos bytes descomprimidos antes de remover essas novas cópias
descomprimidas. `archives.json` registra hashes e tamanhos; a análise lê tanto
arquivos originais quanto comprimidos. Não se eliminam resultados preliminares,
logs, netlists ou configurações. As pastas `resultados/` são ignoradas pelo Git
e precisam de backup local.

## 3. Relatório e gráficos finais

O relatório usa `sim2-inspecao-r1/summary.json` para selecionar os seis casos
dos painéis. Esse resumo foi mantido; os traços preliminares que o originaram
foram arquivados. Os painéis finais são calculados com os traços da campanha r2.

```sh
python -B simulador-rs/analise/relatorio_sim2.py --campaign simulador-rs/resultados/sim2-campanha-r2 --pilot simulador-rs/resultados/sim2-piloto-r2 --inspection simulador-rs/resultados/sim2-inspecao-r1 --manifest simulador-rs/examples/sim21-four-mmc.json --out simulador-rs/resultados/sim2-consolidado-r2
```

Recusa uma grade parcial ou rejeitada. Consolida 48 casos, nove verificações
de refinamento, CSVs de modos/energia/erros, figuras de convergência e comparação
entre bancos, seis painéis finos e relatório Markdown. Não executa integrações.

A identificação modal usa regressão da transição discreta multi-saída e o
logaritmo dos autovalores, sem impor frequências/decaimentos analíticos no ajuste.
Em k=0 com secundário inicialmente nulo, só o modo primário pode ser identificado
na trajetória. Os dois polos previstos não se tornam duas observações por
aparecerem em uma tabela. A envoltória desenhada é modal e pode ter batimentos;
uma única constante de decaimento não descreve necessariamente o sinal total.

O fluxo para a energia própria secundária usa `−M is dip/dt`; a energia mútua
assinada continua no balanço total. Integrais positiva/reversa de trocas repetidas
podem exceder E0 e não são rendimento ou energia de arco. O mesmo V0 entre
bancos não significa a mesma energia inicial. Mantêm-se os quatro Cp e suas
respectivas tomadas, sem perdas ou k apresentados como medidos.

## Testes

```sh
python -B -m unittest discover -s simulador-rs/analise -p 'test_*.py' -v
```

Os testes de análise não iniciam ngspice. O Rust mantém seus testes e o teste
cruzado opt-in descritos em `../SIM21.md`. Nenhum comando acima altera CAD,
bibliografia, ensaios, compras ou autorizações operacionais.

Depois da consolidação, a auditoria independente de exportação confere os 48
casos, os 27 resultados do piloto, os critérios, a observabilidade em k=0,
hashes das execuções e dos arquivos gzip, contagens dos CSVs e as 18 figuras:

```sh
python -B simulador-rs/analise/verificar_entrega.py --consolidated simulador-rs/resultados/sim2-consolidado-r2 --pilot simulador-rs/resultados/sim2-piloto-r2 --campaign simulador-rs/resultados/sim2-campanha-r2 --manifest simulador-rs/examples/sim21-four-mmc.json --output simulador-rs/resultados/sim2-consolidado-r2/auditoria.json
```
