#!/usr/bin/env python3
"""Consolidate completed SIM.2 artifacts; never invokes a time integrator."""
import argparse
import csv
import importlib.util
from importlib.metadata import version
from os.path import relpath
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("sim2", HERE / "sim2.py")
sim = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sim)


def write_csv(path, rows):
    with path.open("x", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)


def beat_metrics(row):
    """Frequency separation alone does not establish a beat in an excited signal."""
    separation_period = row.pop("predicted_beat_period_s")
    row["mode_separation_period_s"] = separation_period
    row["predicted_excited_beat_period_s"] = separation_period if row["case"]["k"] > 0 else None
    for engine in ["native", "ngspice"]:
        identification = row["identification"][engine]
        modes = identification["modes"]
        observed = None
        if identification["secondary_modes_observed"] and len(modes) == 2:
            observed = 1 / (modes[1]["fd_hz"] - modes[0]["fd_hz"])
        identification["observed_beat_period_s"] = observed
        identification["beat_period_relative_error"] = None if observed is None or separation_period is None else abs(observed/separation_period-1)


def figures(out, rows, convergence):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    configs = sorted({r["case"]["configuration_id"] for r in rows})
    losses = ["lossless", "same-q", "same-ohms"]
    labels = {"lossless": "Sem perdas", "same-q": "Mesmos Q dos ramos", "same-ohms": "Mesmas resistências (Ω)"}
    fig, axes = plt.subplots(1, 2, figsize=(13, 5), constrained_layout=True)
    for index, series in enumerate(convergence):
        group = series["series"]
        for engine, ax in zip(["native", "ngspice"], axes):
            ax.loglog([r["refinement"] for r in group], [r[f"{engine}_state_error"] for r in group], "o-", label=series["id"])
            ax.axhline(sim.policy()["maximum_scaled_state_error"], color="black", ls=":", lw=0.5)
            ax.set(title=engine, xlabel="Multiplicador de resolução (h, h/2, h/4)", ylabel="Erro de estado / √(2E₀)", xticks=[1, 2, 4])
            ax.grid(alpha=0.2)
    axes[1].legend(fontsize=6, loc="upper left", bbox_to_anchor=(1, 1))
    fig.suptitle("Piloto: comparação com a solução analítica, mesma janela de 1 ms")
    for suffix in ["png", "svg"]:
        fig.savefig(out / f"convergencia.{suffix}", dpi=140)
    plt.close(fig)
    fig, axes = plt.subplots(2, 3, figsize=(14, 8), constrained_layout=True)
    for column, loss in enumerate(losses):
        for config in configs:
            subset = sorted((r for r in rows if r["case"]["configuration_id"] == config and r["case"]["loss_assumption"] == loss), key=lambda r: r["case"]["k"])
            ks = [r["case"]["k"] for r in subset]
            axes[0, column].plot(ks, [r["energy"]["maximum_secondary_own_energy_over_e0"] for r in subset], "o-", label=config)
            axes[1, column].plot(ks, [r["energy"]["reverse_exchange_over_e0"] for r in subset], "o-", label=config)
        axes[0, column].set(title=labels[loss], xlabel="k exploratório", ylabel="Máximo da energia própria secundária / E₀")
        axes[1, column].set(xlabel="k exploratório", ylabel="Troca reversa acumulada / E₀")
        for ax in axes[:, column]:
            ax.grid(alpha=0.2)
    axes[0, 0].legend(fontsize=7)
    fig.suptitle("Transferência e retorno: convenção de fluxo explícita, não eficiência física\nPontos discretos; curvas coincidentes são esperadas em certas normalizações")
    for suffix in ["png", "svg"]:
        fig.savefig(out / f"energia.{suffix}", dpi=140)
    plt.close(fig)
    fig, axes = plt.subplots(1, 3, figsize=(15, 4), constrained_layout=True)
    for column, loss in enumerate(losses):
        for config in configs:
            subset = sorted((r for r in rows if r["case"]["configuration_id"] == config and r["case"]["loss_assumption"] == loss), key=lambda r: r["case"]["k"])
            ks = [r["case"]["k"] for r in subset]
            for modal_index, style in [(0, "o-"), (1, "x--")]:
                axes[column].plot(ks, [r["predicted_modes"][modal_index]["fd_hz"]/1000 for r in subset], style, label=f"{config}, modo {'−' if modal_index==0 else '+'}")
        axes[column].set(title=labels[loss], xlabel="k exploratório", ylabel="Frequência amortecida prevista (kHz)")
        axes[column].grid(alpha=0.2)
    axes[-1].legend(fontsize=6, loc="upper left", bbox_to_anchor=(1, 1))
    fig.suptitle("Polos previstos; identificação nas trajetórias registrada separadamente nos CSVs")
    for suffix in ["png", "svg"]:
        fig.savefig(out / f"modos.{suffix}", dpi=140)
    plt.close(fig)


def consolidate(args):
    campaign = sim.load(Path(args.campaign) / "summary.json")
    pilot = sim.load(Path(args.pilot) / "summary.json")
    if not campaign["passed"] or not pilot["passed"] or campaign["case_count"] != 48:
        raise ValueError("incomplete or rejected campaign; cannot emit completion report")
    for obj in [campaign, pilot]:
        if obj["criteria"] != sim.policy():
            raise ValueError("recorded acceptance policy differs")
        if obj["provenance"]["criteria_sha256"] != sim.digest(sim.POLICY):
            raise ValueError("criteria changed after execution")
        if obj["provenance"]["rust_implementation_sha256"] != sim.implementation_hash():
            raise ValueError("Rust implementation changed after execution")
    manifest = sim.load(args.manifest)
    for name, expected in manifest["source_sha256"].items():
        if sim.digest(sim.REPO / name) != expected:
            raise ValueError(f"reference source changed: {name}")
    original = {c["id"]: c for c in manifest["cases"]}
    rows = campaign["cases"]
    for r in rows:
        expected = sim.refined(original[r["id"]], campaign["criteria"]["selected_resolution"])
        _, source_report = sim.result(r["run_directory"], r["id"], expected)
        r["native_actual_step_s"] = source_report["native"]["actual_step_s"]
        r["native_internal_steps"] = source_report["native"]["internal_steps"]
        r["native_roundoff_limited_linear_acceptances"] = source_report["native"].get("roundoff_limited_linear_acceptances", 0)
        r["ngspice_maximum_internal_step_s"] = source_report["ngspice"]["maximum_internal_step_s"]
        beat_metrics(r)
    out = Path(args.out).resolve()
    out.mkdir()
    modes, energies, errors = [], [], []
    for r in rows:
        base = {"id": r["id"], "configuration": r["case"]["configuration_id"], "cp_nf": r["case"]["cp_f"]*1e9, "k": r["case"]["k"], "loss_assumption": r["case"]["loss_assumption"]}
        energies.append({**base, **r["energy"]})
        errors.append({**base, **{k: r[k] for k in ["native_state_error", "ngspice_state_error", "native_internal_energy_error", "ngspice_energy_error", "maximum_cross_signal_error_over_peak", "native_actual_step_s", "native_internal_steps", "native_roundoff_limited_linear_acceptances", "ngspice_maximum_internal_step_s"]}, "passed": r["passed"]})
        for engine in ["native", "ngspice"]:
            for index, mode in enumerate(r["identification"][engine]["modes"]):
                if r["case"]["k"] == 0:
                    c = r["case"]
                    target_alpha = c["rp_ohm"]/(2*c["lp_h"])
                    target_frequency = float(np.sqrt(1/(c["lp_h"]*c["cp_f"])-target_alpha**2)/(2*np.pi))
                else:
                    target_alpha = r["predicted_modes"][index]["alpha_per_s"]
                    target_frequency = r["predicted_modes"][index]["fd_hz"]
                lossy = target_alpha > 0
                modes.append({**base, "engine": engine, "observable_mode_index": index,
                              "secondary_modes_observed": r["identification"][engine]["secondary_modes_observed"],
                              "reference_fd_hz": target_frequency, "reference_alpha_per_s": target_alpha,
                              "reference_amplitude_tau_s": None if not lossy else 1/target_alpha,
                              "identified_amplitude_tau_s": None if not lossy else 1/mode["alpha_per_s"],
                              "reference_modal_q": None if not lossy else float(np.hypot(2*np.pi*target_frequency, target_alpha)/(2*target_alpha)),
                              "identified_modal_q": None if not lossy else float(np.hypot(2*np.pi*mode["fd_hz"], mode["alpha_per_s"])/(2*mode["alpha_per_s"])),
                              "observed_beat_period_s": r["identification"][engine]["observed_beat_period_s"], **mode})
    convergence = [{**c, "series": [r for r in pilot["cases"] if r["id"] == c["id"]]} for c in pilot["convergence"]]
    write_csv(out / "modos-identificados.csv", modes)
    write_csv(out / "energia.csv", energies)
    write_csv(out / "erros.csv", errors)
    write_csv(out / "convergencia.csv", [{"id": r["id"], "refinement": r["refinement"], "native_state_error": r["native_state_error"], "ngspice_state_error": r["ngspice_state_error"], "run_directory": r["run_directory"], "reused": r["reused"]} for r in pilot["cases"]])
    figures(out, rows, convergence)
    chosen = [r for r in rows if r["id"] in [c["case"]["id"] for c in sim.load(Path(args.inspection) / "summary.json")["cases"]]]
    for r in chosen:
        sim.analyse(r["run_directory"], r["id"], out / r["id"])
    maxima = {key: max(r[key] for r in rows) for key in ["native_state_error", "ngspice_state_error", "native_internal_energy_error", "ngspice_energy_error", "maximum_cross_signal_error_over_peak"]}
    summary = {"status": "completed_conditional_finite_SIM2_campaign_not_physical_validation", "provenance": sim.provenance(),
               "manifest_sha256": sim.digest(args.manifest),
               "reference_python_sha256": {name: sim.digest(sim.REPO / name) for name in ["docs/modelo-rlc-acoplado.md", "docs/calculos/consistencia-mod32.py", "docs/calculos/recarga-mots-rc-xm.py"]},
               "solver_correction_document_sha256": sim.digest(sim.CRATE / "SIM2-CORRECAO-RESIDUO.md"),
               "report_generator_sha256": sim.digest(__file__), "matplotlib_version": version("matplotlib"),
               "case_count": 48, "pilot_cases": len(convergence),
               "pilot_runs": len(pilot["cases"]), "pilot_reused": sum(r["reused"] for r in pilot["cases"]),
               "campaign_reused_pilot": sum(r["reused_pilot"] for r in rows), "maxima": maxima,
               "criteria": campaign["criteria"], "primary_reference": manifest["primary_reference"],
               "source_campaign_summary_sha256": sim.digest(Path(args.campaign) / "summary.json"),
               "source_pilot_summary_sha256": sim.digest(Path(args.pilot) / "summary.json"), "cases": rows}
    report = report_text(summary, convergence, out, args)
    with (out / "relatorio.md").open("x") as f:
        f.write(report)
    # Publish completion metadata only after every report/figure export succeeded.
    sim.save(out / "resultados.json", summary)
    print(out / "relatorio.md")


def report_text(summary, convergence, out, args):
    m = summary["maxima"]
    text = ["# SIM.2 — transitórios das quatro configurações do MMC", "",
            "Entrega computacional condicional do tanque livre. Não é validação experimental, previsão de descarga, qualificação de perdas RF ou autorização de operação.", "",
            "## 1. Escopo e reprodução", "",
            "Executados 48 casos: quatro MMCs 16S×2–5P (41,25; 61,875; 82,5; 103,125 nF), k exploratório 0/0,05/0,15/0,30 e três hipóteses de perdas. Todas as trajetórias têm 1 ms, somente Cp inicialmente carregado a 1 V matemático e demais estados nulos. A malha primária está fechada, a fonte desconectada e não há gap dinâmico, carga substituta ou parasitas adicionais.", "",
            "Cada banco mantém sua tomada estimada; não se troca Cp mantendo a mesma bobina ativa. São mantidas as resistências de cada hipótese: `same-q` usa Qp=20/Qs=100; `same-ohms` conserva os ohms derivados do primeiro banco. São cenários hipotéticos, não valores identificados. Mesmos Q não equivalem a mesmos ohms nem a mesmos Q modais.", "",
            "Métodos: trapezoidal implícito nativo por `solver::Stepper` e trapezoidal adaptativo ngspice controlado por Rust. A análise Python não integra o circuito. A referência é a solução modal das equações independentes de MOD.1, confrontada com a exponencial matricial por escalonamento/Taylor e com a solução LC simétrica sem perdas.", "",
            "A execução aceita usa 8192 passos por período rápido (refinamento 4 da base 2048). ngspice mantém `reltol=1e-9`, `abstol=1e-15 A`, `vntol=1e-12 V` e reduz o passo interno máximo junto com o nativo. O intervalo de saída não é confundido com o passo adaptativo. Os parâmetros efetivos e passos estão nos resumos de cada execução.", "",
            "## 2. Inspeção inicial e convergência", "",
            "Os seis casos preliminares foram inspecionados sem novas integrações; suas figuras e métricas continuam no diretório de inspeção. A precisão de estado de 0,01% foi fixada antes dos lotes novos, sem declarar retroativamente que a base preliminar a cumpria. A energia quase conservada do trapezoidal não assegura fase correta.", "",
            f"O piloto abrangeu {len(convergence)} casos e três resoluções (h, h/2, h/4), incluindo k=0, acoplamento fraco/forte, ambas as hipóteses dissipativas e os extremos dos bancos. Foram reaproveitados {summary['pilot_reused']} resultados preliminares após conferir parâmetros, implementação e hashes; os demais permaneceram em destinos novos. Na campanha final, {summary['campaign_reused_pilot']} casos finos do piloto foram reutilizados com as mesmas verificações.", "",
            "| Caso do piloto | Reduções Rust | Reduções ngspice | Fino aceito |", "| --- | --- | --- | --- |"]
    for r in convergence:
        text.append(f"| {r['id']} | {', '.join(f'{v:.4f}' for v in r['error_reduction_ratios']['native'])} | {', '.join(f'{v:.4f}' for v in r['error_reduction_ratios']['ngspice'])} | {r['fine_passed']} |")
    text += ["", "### Interrupção preservada e revisão do solver", "",
             "A campanha r1 parou após 45 casos registrados, no caso 16S5P/k=0,30 sem perdas: a busca de Newton estagnou por arredondamento no resíduo linear. A falha e os dados anteriores foram preservados. Uma regressão de um passo reproduziu o problema antes da correção. A revisão considera, apenas no caminho linear, um limite de avaliação proporcional a ε de ponto flutuante, sem alterar estados, circuito, método, tolerâncias configuradas ou critérios externos de precisão. O novo piloto inclui esse caso e usa 27 trajetórias novas, pois mudou a implementação; somente os casos finos desse novo piloto são reutilizados na campanha atual.", "",
             f"A derivação, regressões, contador de aceitações limitadas por arredondamento e hashes das fontes preservadas estão em [SIM2-CORRECAO-RESIDUO.md]({relpath(sim.CRATE / 'SIM2-CORRECAO-RESIDUO.md', out)}). Os critérios da revisão 2 ampliam de oito para nove casos do piloto, mas mantêm os mesmos limites numéricos e resoluções. A campanha r1 interrompida não foi apresentada como concluída."]
    text += ["", "![Convergência](convergencia.png)", "",
             "A redução de aproximadamente quatro no Rust é compatível com ordem global dois. Os limites previamente definidos para ngspice são mais amplos porque seu passo é adaptativo; a referência analítica continua obrigatória em todos os casos. Este estudo varia o passo máximo mantendo as tolerâncias: não reivindica independência separada em relação às tolerâncias nem precisão para qualquer k próximo de 1.", "",
             "## 3. Aceite numérico da grade finita", "",
             "| Grandeza adimensional | Máximo | Critério |", "| --- | ---: | ---: |",
             f"| Erro de estado Rust / analítica | {m['native_state_error']:.6e} | ≤1e-4 |",
             f"| Erro de estado ngspice / analítica | {m['ngspice_state_error']:.6e} | ≤1e-4 |",
             f"| Resíduo energético Rust, todos os passos internos | {m['native_internal_energy_error']:.6e} | ≤1e-5 |",
             f"| Resíduo energético ngspice, pontos nativos exportados | {m['ngspice_energy_error']:.6e} | ≤1e-5 |",
             f"| Diferença máxima entre rotas / pico do sinal de referência | {m['maximum_cross_signal_error_over_peak']:.6e} | ≤1e-4 |", "",
             "O erro de estado é `max ||diag(√Cp,√Cs,√Lp,√Ls)(x−xref)|| / √(2E0)`, com `x=[Vp,Vs,ip,is]`. No ngspice, a referência foi avaliada em todos os pontos exportados, por blocos; no Rust, nas amostras arquivadas. Não houve ajuste de fase, alinhamento de picos, extrapolação ou troca de janela.", "",
             "## 4. Frequências, envoltória e amortecimento", "",
             "A identificação independente nas trajetórias usa uma regressão multi-saída da transição discreta e `log(eigenvalor)/dt`, sem impor as frequências ou taxas de decaimento analíticas ao ajuste. No ngspice interpola-se para a malha uniforme do nativo apenas para esta identificação; erro de estado e balanço usam os pontos nativos indicados acima. Os CSVs registram a condição da regressão, posto e modos observáveis.", "",
             "Em k=0 com secundário inicialmente nulo, só o ramo primário está excitado: não se afirma ter medido numericamente um modo secundário invisível. Os polos do modelo secundário continuam previsões, não observações daquele traço. Sem perdas, α previsto é zero; a pequena taxa estimada é erro numérico. Com perdas, cada modo tem seu próprio α e τ de amplitude; batimentos não são dissipação e não se atribui uma única exponencial à envoltória total.", "",
             "A frequência identificada é exigida a até 1e-4 relativo dos polos. A taxa de decaimento com perdas é exigida a até 1e-3 relativo; sem perdas, a taxa espúria deve ficar em até 1 s⁻¹ (até aproximadamente 0,1% de amplitude em 1 ms). As constantes τ de amplitude e Q modais previstos/identificados constam do CSV; no caso sem perdas são nulos por serem ilimitados no modelo, e não zero físico ou um Q obtido do ruído numérico. A envoltória desenhada é a magnitude da soma dos modos de frequência positiva da referência, não um ajuste de exponencial único ou uma detecção de arco. O período de batimento observado é calculado da separação das duas frequências identificadas apenas quando ambos os modos estão presentes; em k=0 não é inventado um batimento por haver dois polos previstos com frequências diferentes.", "",
             "![Modos previstos](modos.png)", "",
             "## 5. Transferência, retorno e energia mútua", "",
             "O balanço inclui `M ip is` com seu sinal. A energia própria secundária é `Cs Vs²/2+Ls is²/2`. A convenção de fluxo para esse subsistema é `Pp→s=−M is dip/dt`; sua integral líquida é confrontada com a mudança da energia própria secundária e a perda Rs. O campo mútuo permanece separado no balanço total. Somas de energias próprias ou de picos não simultâneos não fecham o sistema.", "",
             "As integrais positiva e reversa desse fluxo são trocas brutas que podem ultrapassar E0 após transferências repetidas; não são eficiência nem energia de arco. O máximo da energia própria secundária também não é automaticamente uma fração de rendimento. O instante arquivado é o máximo amostrado dessa grandeza na janela, não uma previsão de extinção do gap.", "",
             "![Transferência e retorno](energia.png)", "",
             "As coincidências normalizadas entre bancos com mesmos Q são consequências da sintonia e do modelo. Não demonstram mesmas correntes, perdas físicas ou energia absoluta: com o mesmo V0, E0=Cp V0²/2 cresce com Cp. Alterar para mesmos ohms muda o amortecimento e a troca de energia.", "",
             "## 6. Geometria e orçamento preservados", "",
             "Espiral plana, abertura livre 180 mm, tubo DE 6,35 mm, vão livre 6,35 mm, passo 12,70 mm, folga radial nominal 40 mm ao secundário de 100 mm. São 9 m bobinados + 1 m de conexões/reserva = 10 m para cotação, sem espira extra. O restante após a tomada pertence aos 9 m; a margem de sintonia é a espiral existente, sem faixa elétrica qualificada. Custo ≈10×preço verificado por metro + acessórios/frete; preço pendente. Guarda ≈1,46 m curvados adicionais, sem suas conexões, fora dos 10 m.", "",
             "| Configuração | Cp nF | Lp estimado µH | Tubo ativo m | Restante dos 9 m |", "| --- | ---: | ---: | ---: | ---: |"]
    for r in summary["primary_reference"]["configurations"]:
        text.append(f"| {r['configuration_id']} | {r['cp_f']*1e9:.3f} | {r['tuned_lp_h']*1e6:.6f} | {r['estimated_active_tube_m']:.3f} | {r['remaining_wound_tube_m_not_added_reserve']:.3f} |")
    text += ["", "São estimativas de referência, não dimensões medidas, folgas aprovadas ou autorização de compra. Nenhum CAD foi modificado.", "",
             "## 7. Arquivos, limites e conclusão", "",
             "`resultados.json`, `erros.csv`, `energia.csv`, `modos-identificados.csv` e `convergencia.csv` contêm os números completos. Os subdiretórios selecionados têm sobreposições das três rotas, energias, envoltória, erro de estado e detalhe de fase. A compressão dos novos arquivos é sem perda: hashes dos bytes originais e dos arquivos gzip foram conferidos antes de remover somente as novas cópias descomprimidas. Os seis resultados preliminares não foram alterados.", "",
             "Os caminhos absolutos de execução e os hashes das fontes/critério estão no JSON. As pastas de resultados e docs/planejamento são ignoradas pelo Git e exigem backup local. Esta entrega não faz commit.", "",
             "O recorte computacional finito de SIM.2.1–SIM.2.3 fica documentado e verificado nas hipóteses declaradas. Não identifica Cs instalada, k por posição ou perdas RF; não calcula recarga, gap, potência operacional, streamer, temperatura ou segurança. Não é validação experimental nem aprovação do orientador. SIM.1 e SIM.3 não são concluídas por consequência automática.", "",
             f"Manifesto: `{Path(args.manifest).resolve()}`.",
             f"Piloto: `{Path(args.pilot).resolve()}`.",
             f"Campanha: `{Path(args.campaign).resolve()}`.",
             f"Critérios SHA-256: `{summary['provenance']['criteria_sha256']}`.",
             f"Implementação Rust SHA-256: `{summary['provenance']['rust_implementation_sha256']}`.", ""]
    text += ["## 8. Painéis finos comparativos", ""]
    for identifier in ["MMC-16S2P-k000-lossless", "MMC-16S2P-k015-lossless", "MMC-16S3P-k015-same-q", "MMC-16S4P-k015-same-ohms", "MMC-16S5P-k005-same-q", "MMC-16S5P-k015-lossless"]:
        text += [f"### {identifier}", "", f"![{identifier}]({identifier}/transitorio.png)", ""]
    return "\n".join(text)


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--campaign", required=True)
    p.add_argument("--pilot", required=True)
    p.add_argument("--inspection", required=True)
    p.add_argument("--manifest", required=True)
    p.add_argument("--out", required=True)
    consolidate(p.parse_args())
