<p align="right"><strong>English</strong> | <a href="README.es.md">Español</a></p>

# iHbolLC1_PHB — Genome-Scale Metabolic Model of *Halomonas boliviensis* LC1

![SBML](https://img.shields.io/badge/SBML-L3V1%20FBC%20v2-blue)
![MEMOTE](https://img.shields.io/badge/MEMOTE-74%25-brightgreen)
![COBRApy](https://img.shields.io/badge/COBRApy-Compatible-informational)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

Curated genome-scale metabolic model (`models/hboliviensis_phb.xml`) of the moderate halophile *Halomonas boliviensis* LC1 (`GCF_000236035.1`) for poly(3-hydroxybutyrate) (PHB) biosynthesis via the canonical NADPH-dependent pathway (`PhaA`–`PhaB`–`PhaC`).

| Property | Value |
| :--- | :--- |
| **Model ID** | `iHbolLC1_PHB` (`models/hboliviensis_phb.xml`) |
| **Organism / Assembly** | *Halomonas boliviensis* LC1 (`GCF_000236035.1`, NCBI RefSeq) |
| **Dimensions** | 2,728 reactions · 1,750 metabolites · 1,301 genes · 3 compartments |
| **Default Medium** | Aerobic M9 minimal medium (`10.0 mmol/gDW/h` D-glucose, `20.0 mmol/gDW/h` O₂) |
| **MEMOTE Score** | 74% overall · 99.9% mass balance · 80.1% charge balance · 100% SBO |

---

## Quick Start

```bash
conda env create -f envs/env_hbol_gem.yml
conda activate env_hbol_gem
```

```python
import cobra

model = cobra.io.read_sbml_model("models/hboliviensis_phb.xml")
print("Growth (M9):", round(model.slim_optimize(), 4), "h^-1")

with model:
    model.objective = "DM_PHB_c"
    print("PHB_max (M9):", round(model.slim_optimize(), 4), "mmol/gDW/h")
```

---

## Key Results

### Draft vs. Curated Model (Aerobic M9, 10 mmol/gDW/h D-glucose)

| Metric | Draft (`draft_carveme.xml`) | Curated (`iHbolLC1_PHB`) |
| :--- | :---: | :---: |
| Reactions / Metabolites / Genes | 2,729 / 1,749 / 1,300 | 2,728 / 1,750 / 1,301 |
| Open exchanges on SBML reload | 325 (warnings) | 20 (clean reload) |
| `ATPM` without carbon source | 320.0 mmol/gDW/h | 0.0 mmol/gDW/h |
| Growth rate (`μ_max`) / Yield (`Y_X/S`) | 1.4622 h⁻¹ / 0.812 gDW/g | 1.0061 h⁻¹ / 0.558 gDW/g |
| Respiratory quotient (`RQ = CO2/O2`) | 0.000 | 1.129 |
| `H2S` secretion | 6.4518 mmol/gDW/h | 0.0000 mmol/gDW/h |
| `PHB_max` / `AACOAR_syn` usage | Incomplete pathway | 12.7559 mmol/gDW/h (0.610 g/g) / 100% |
| Carbon / electron balance (`PHB_max`) | — | 60.00 / 60.00 C · 240.00 / 240.00 e⁻ |
| MEMOTE Score (Mass / Charge / SBO) | 68% (99.9% / 79.8% / 91%) | 74% (99.9% / 80.1% / 100%) |
| MEMOTE redox carrier cycles (8/8) | Active cycles | 0 cycles |

### Physiological Validation & Sensitivity

<p align="center">
  <img src="results/fig_production_envelope.png" alt="Growth–PHB production envelope on D-glucose (M9)" width="620">
</p>

* **Carbon source coverage (7/7):** grows and synthesizes PHB (100% via `AACOAR_syn`) on all seven literature-reported substrates normalized to `60.0 mmol C/gDW/h` — D-glucose (`0.610 g/g`), sucrose (`0.641 g/g`), D-xylose (`0.604 g/g`), maltose (`0.641 g/g`), glycerol (`0.648 g/g`), acetate (`0.567 g/g`), and butyrate (`0.988 g/g`) ([`results/substrate_validation.csv`](results/substrate_validation.csv)).
* **Nitrogen limitation:** restricting `EX_nh4_e` (100% → 0% of the `μ_max` requirement) lowers growth proportionally (`1.0061` → `0.0000 h⁻¹`). When maximizing `DM_PHB_c` as a secondary objective, excess carbon can be redirected into PHB (`0.00` → `12.76 mmol/gDW/h`), matching the upper bound of the production envelope while `flux_minimum` remains `0.0` (stoichiometric redirection capacity without mandatory growth coupling or spontaneous induction; [`results/nitrogen_limitation.csv`](results/nitrogen_limitation.csv)).
* **Oxygen sensitivity:** reducing `EX_o2_e` from `20.0` to `2.0 mmol/gDW/h` drops `μ_max` by `62.1%` (`1.0061` → `0.3818 h⁻¹`), whereas `PHB_max` remains constant at `12.7559 mmol/gDW/h` down to `5.0 mmol/gDW/h` and drops only `0.9%` at `2.0 mmol/gDW/h` ([`results/sensitivity_o2.csv`](results/sensitivity_o2.csv)).
* **Maintenance (`ATPM`) sensitivity:** raising `ATPM` from `0.00` to `8.39 mmol/gDW/h` decreases `μ_max` by `3.6%` (`1.0061` → `0.9702 h⁻¹`) and `PHB_max` by `2.1%` (`12.7559` → `12.4897 mmol/gDW/h`) ([`results/sensitivity_atpm.csv`](results/sensitivity_atpm.csv)).

---

## Curation Summary

All edits are logged in [`results/curation_log.csv`](results/curation_log.csv) and audited in [`results/memote_curated.html`](results/memote_curated.html):

1. **Energy/redox cycle removal:** deleted unannotated duplicate reactions `GCDH`, `BTS2`, and `BTS3r`, retaining annotated `GLUTCOADHc` (`WP_007111527_1`) and `BTS4` (`WP_007111617_1`).
2. **Precursor charge fix:** updated `3hbcoa__R_c` charge from `0` to `-4` (BiGG standard).
3. **GPR refinement:** updated `AACOAR_syn` to `WP_007111780_1 or WP_007114078_1` (adding `phbB` from NCBI PGAP).
4. **β-oxidation directionality:** constrained `HBCE` `(-1000, 0)` and `HBCHLR` `(0, 1000)` to the catabolic direction for NADPH-dependent PHB synthesis on carbohydrates and simple substrates.
5. **PHB pathway completion & export:** added `PHB_c` (`C4H6O2`), class I PHB synthase `PHBS` (`WP_007113284_1`, EC `2.3.1.304`), and irreversible demand `DM_PHB_c`; exported as SBML L3V1 FBC v2 with M9 medium.

---

## Reproducing the Workflow

```bash
# 1. Draft reconstruction on Linux/WSL (CarveMe 1.6.6)
bash scripts/01_reconstruct.sh

# 2. Create Conda environments
conda env create -f envs/env_hbol_gem.yml
conda env create -f envs/env_memote.yml

# 3. Run notebooks sequentially (kernel: env_hbol_gem)
#    notebooks/01_audit_draft.ipynb
#    notebooks/02_curate_model.ipynb
#    notebooks/03_validate_and_fba.ipynb

# 4. Run MEMOTE quality control (env_memote)
conda activate env_memote
memote report snapshot models/draft_carveme.xml --filename results/memote_draft.html
memote report snapshot models/hboliviensis_phb.xml --filename results/memote_curated.html
```

---

## Repository Structure

```text
hboliviensis-phb-gem/
├── data/          # Reference proteome metadata (GCF_000236035.1)
├── envs/          # Conda environment specifications (COBRApy & MEMOTE)
├── models/        # Draft (draft_carveme.xml) and curated (hboliviensis_phb.xml) SBML models
├── notebooks/     # 01_audit_draft, 02_curate_model, 03_validate_and_fba
├── results/       # Curation log, MEMOTE HTML reports, CSV tables, and envelope figure
├── scripts/       # Automated CarveMe reconstruction script (01_reconstruct.sh)
├── README.md      # Main documentation (English)
└── README.es.md   # Documentation in Spanish
```

---

## Scope & Limitations

* **Biomass & maintenance:** retains CarveMe's universal Gram-negative biomass equation and default `ATPM = 0.0` (assessed via sensitivity analysis) to avoid unverified manual parameterization.
* **Target substrates:** catabolic constraints on `HBCE`/`HBCHLR` target carbohydrates and simple substrates; simulating PHA synthesis from long-chain fatty acids requires relaxing these bounds.
* **Peripheral pathways:** non-central template reactions remain unmodified (including `PYDXO` in vitamin B6 metabolism under MEMOTE's closed-boundary test, while carbon-free `ATPM` in M9 is `0.0` and all 8 redox carriers in MEMOTE show `0` cycles).
* **Unconstrained stoichiometric ceiling:** the theoretical PHB yield on glucose (`0.610 g/g`, below the `0.637 g/g` electron-balance limit) exceeds the classical decarboxylative yield (`0.48 g/g`; Yamane, 1993) because unconstrained FBA uses anaplerotic CO₂ refixation (`PPC`) and a nucleoside salvage bypass (`RNDR1`–`DRPA`) that does not act as a central catabolic route *in vivo*.

---

## References

* Fritzemeier, C. J., et al. (2017). Erroneous energy-generating cycles in published genome scale metabolic networks. *PLoS Comput. Biol.*, 13(4), e1005494.
* King, Z. A., et al. (2016). BiGG Models: A platform for integrating, standardizing and sharing genome-scale models. *Nucleic Acids Res.*, 44(D1), D515–D522.
* Lieven, C., et al. (2020). MEMOTE for standardized genome-scale metabolic model testing. *Nat. Biotechnol.*, 38(3), 272–276.
* Machado, D., et al. (2018). Fast automated reconstruction of genome-scale metabolic models for microbial species and communities. *Nucleic Acids Res.*, 46(15), 7542–7553.
* Quillaguamán, J., et al. (2006). Poly(β-hydroxybutyrate) production by a moderate halophile, *Halomonas boliviensis* LC1. *Enzyme Microb. Technol.*, 38(1–2), 148–154.
* Quillaguamán, J., et al. (2010). Synthesis and production of polyhydroxyalkanoates by halophiles. *Appl. Microbiol. Biotechnol.*, 85(6), 1687–1696.
* Thiele, I., & Palsson, B. Ø. (2010). A protocol for generating a high-quality genome-scale metabolic reconstruction. *Nat. Protoc.*, 5(1), 93–121.
* Yamane, T. (1993). Yield of poly-D(-)-3-hydroxybutyrate from various carbon sources: A theoretical study. *Biotechnol. Bioeng.*, 41(1), 165–170.

---

## Author & License

**Manuel Isaias Rodriguez Espejo** — [GitHub](https://github.com/mrodrigueze) · [LinkedIn](https://www.linkedin.com/in/mrodrigueze/)  
Released under the [MIT License](LICENSE).
