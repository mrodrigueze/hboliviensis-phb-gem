<p align="right"><a href="README.md">English</a> | <strong>Español</strong></p>

# iHbolLC1_PHB — Modelo metabólico a escala genómica de *Halomonas boliviensis* LC1

![SBML](https://img.shields.io/badge/SBML-L3V1%20FBC%20v2-blue)
![MEMOTE](https://img.shields.io/badge/MEMOTE-74%25-brightgreen)
![COBRApy](https://img.shields.io/badge/COBRApy-Compatible-informational)
![Licencia](https://img.shields.io/badge/Licencia-MIT-lightgrey)

Modelo metabólico a escala genómica curado (`models/hboliviensis_phb.xml`) de la bacteria halófila moderada *Halomonas boliviensis* LC1 (`GCF_000236035.1`) orientado a la biosíntesis de polihidroxibutirato (PHB) por la vía canónica dependiente de NADPH (`PhaA`–`PhaB`–`PhaC`).

| Propiedad | Valor |
| :--- | :--- |
| **ID del modelo** | `iHbolLC1_PHB` (`models/hboliviensis_phb.xml`) |
| **Organismo / Ensamblaje** | *Halomonas boliviensis* LC1 (`GCF_000236035.1`, NCBI RefSeq) |
| **Dimensiones** | 2,728 reacciones · 1,750 metabolitos · 1,301 genes · 3 compartimentos |
| **Medio por defecto** | Medio mínimo aerobio M9 (`10.0 mmol/gDW/h` D-glucosa, `20.0 mmol/gDW/h` O₂) |
| **Puntaje MEMOTE** | 74% global · 99.9% balance de masa · 80.1% balance de carga · 100% SBO |

---

## Inicio rápido

```bash
conda env create -f envs/env_hbol_gem.yml
conda activate env_hbol_gem
```

```python
import cobra

model = cobra.io.read_sbml_model("models/hboliviensis_phb.xml")
print("Crecimiento (M9):", round(model.slim_optimize(), 4), "h^-1")

with model:
    model.objective = "DM_PHB_c"
    print("PHB_max (M9):", round(model.slim_optimize(), 4), "mmol/gDW/h")
```

---

## Resultados clave

### Borrador vs. modelo curado (M9 aerobio, 10 mmol/gDW/h D-glucosa)

| Indicador | Borrador (`draft_carveme.xml`) | Curado (`iHbolLC1_PHB`) |
| :--- | :---: | :---: |
| Reacciones / Metabolitos / Genes | 2,729 / 1,749 / 1,300 | 2,728 / 1,750 / 1,301 |
| Intercambios abiertos al recargar SBML | 325 (advertencias) | 20 (recarga limpia) |
| `ATPM` sin fuente de carbono | 320.0 mmol/gDW/h | 0.0 mmol/gDW/h |
| Tasa de crecimiento (`μ_max`) / Rendimiento (`Y_X/S`) | 1.4622 h⁻¹ / 0.812 gDW/g | 1.0061 h⁻¹ / 0.558 gDW/g |
| Cociente respiratorio (`RQ = CO2/O2`) | 0.000 | 1.129 |
| Secreción de `H2S` | 6.4518 mmol/gDW/h | 0.0000 mmol/gDW/h |
| `PHB_max` / Uso de `AACOAR_syn` | Ruta incompleta | 12.7559 mmol/gDW/h (0.610 g/g) / 100% |
| Cierre de carbono / electrones (`PHB_max`) | — | 60.00 / 60.00 C · 240.00 / 240.00 e⁻ |
| Puntaje MEMOTE (Masa / Carga / SBO) | 68% (99.9% / 79.8% / 91%) | 74% (99.9% / 80.1% / 100%) |
| Ciclos redox en MEMOTE (8/8) | Ciclos activos | 0 ciclos |

### Validación fisiológica y sensibilidad

<p align="center">
  <img src="results/fig_production_envelope.png" alt="Envolvente de producción crecimiento–PHB en D-glucosa (M9)" width="620">
</p>

* **Cobertura de sustratos (7/7):** crece y sintetiza PHB (100% vía `AACOAR_syn`) en las siete fuentes de carbono reportadas en literatura, normalizadas a `60.0 mmol C/gDW/h` — D-glucosa (`0.610 g/g`), sacarosa (`0.641 g/g`), D-xilosa (`0.604 g/g`), maltosa (`0.641 g/g`), glicerol (`0.648 g/g`), acetato (`0.567 g/g`) y butirato (`0.988 g/g`) ([`results/substrate_validation.csv`](results/substrate_validation.csv)).
* **Limitación de nitrógeno:** restringir `EX_nh4_e` (100% → 0% del requerimiento en `μ_max`) reduce el crecimiento proporcionalmente (`1.0061` → `0.0000 h⁻¹`). Al maximizar `DM_PHB_c` como objetivo secundario, el carbono excedente puede redirigirse hacia PHB (`0.00` → `12.76 mmol/gDW/h`), coincidiendo con el borde superior de la envolvente mientras `flux_minimum` permanece en `0.0` (capacidad estequiométrica de redirección, sin acoplamiento obligatorio ni inducción espontánea; [`results/nitrogen_limitation.csv`](results/nitrogen_limitation.csv)).
* **Sensibilidad a oxígeno:** reducir `EX_o2_e` de `20.0` a `2.0 mmol/gDW/h` disminuye `μ_max` en `62.1%` (`1.0061` → `0.3818 h⁻¹`), mientras que `PHB_max` permanece constante en `12.7559 mmol/gDW/h` hasta `5.0 mmol/gDW/h` y cae solo `0.9%` en `2.0 mmol/gDW/h` ([`results/sensitivity_o2.csv`](results/sensitivity_o2.csv)).
* **Sensibilidad a mantenimiento (`ATPM`):** aumentar `ATPM` de `0.00` a `8.39 mmol/gDW/h` reduce `μ_max` en `3.6%` (`1.0061` → `0.9702 h⁻¹`) y `PHB_max` en `2.1%` (`12.7559` → `12.4897 mmol/gDW/h`) ([`results/sensitivity_atpm.csv`](results/sensitivity_atpm.csv)).

---

## Resumen de curación

Todas las intervenciones están registradas en [`results/curation_log.csv`](results/curation_log.csv) y auditadas en [`results/memote_curated.html`](results/memote_curated.html):

1. **Eliminación de ciclos energéticos/redox:** remoción de duplicados sin GPR `GCDH`, `BTS2` y `BTS3r`, conservando `GLUTCOADHc` (`WP_007111527_1`) y `BTS4` (`WP_007111617_1`).
2. **Corrección de carga del precursor:** actualización de `3hbcoa__R_c` de `0` a `-4` (estándar BiGG).
3. **Actualización de GPR:** incorporación de `phbB` (NCBI PGAP) en `AACOAR_syn` (`WP_007111780_1 or WP_007114078_1`).
4. **Direccionalidad en β-oxidación:** restricción catabólica de `HBCE` `(-1000, 0)` y `HBCHLR` `(0, 1000)` para síntesis de PHB dependiente de NADPH en carbohidratos y sustratos simples.
5. **Completitud de ruta PHB y exportación:** adición de `PHB_c` (`C4H6O2`), sintasa clase I `PHBS` (`WP_007113284_1`, EC `2.3.1.304`) y demanda irreversible `DM_PHB_c`; exportación en SBML L3V1 FBC v2 con medio M9.

---

## Reproducción del flujo

```bash
# 1. Reconstrucción del borrador en Linux/WSL (CarveMe 1.6.6)
bash scripts/01_reconstruct.sh

# 2. Crear entornos Conda
conda env create -f envs/env_hbol_gem.yml
conda env create -f envs/env_memote.yml

# 3. Ejecutar cuadernos en orden (kernel: env_hbol_gem)
#    notebooks/01_audit_draft.ipynb
#    notebooks/02_curate_model.ipynb
#    notebooks/03_validate_and_fba.ipynb

# 4. Auditoría de calidad con MEMOTE (env_memote)
conda activate env_memote
memote report snapshot models/draft_carveme.xml --filename results/memote_draft.html
memote report snapshot models/hboliviensis_phb.xml --filename results/memote_curated.html
```

---

## Estructura del repositorio

```text
hboliviensis-phb-gem/
├── data/          # Metadatos del proteoma de referencia (GCF_000236035.1)
├── envs/          # Especificaciones de entornos Conda (COBRApy y MEMOTE)
├── models/        # Modelos SBML borrador (draft_carveme.xml) y curado (hboliviensis_phb.xml)
├── notebooks/     # 01_audit_draft, 02_curate_model, 03_validate_and_fba
├── results/       # Registro de curación, reportes HTML de MEMOTE, tablas CSV y figura
├── scripts/       # Script de reconstrucción automática con CarveMe (01_reconstruct.sh)
├── README.md      # Documentación principal (inglés)
└── README.es.md   # Documentación en español
```

---

## Alcance y limitaciones

* **Biomasa y mantenimiento:** se conserva la biomasa universal Gram-negativa de CarveMe y `ATPM = 0.0` por defecto (evaluado por sensibilidad) para evitar parametrizaciones sin datos experimentales propios.
* **Sustratos objetivo:** las restricciones catabólicas en `HBCE`/`HBCHLR` están orientadas a carbohidratos y sustratos simples; simular síntesis de PHA desde ácidos grasos largos requeriría relajar estas cotas.
* **Rutas periféricas:** las reacciones periféricas de la plantilla se mantienen sin cambios (incluida `PYDXO` en vitamina B6 bajo el cierre de bordes de MEMOTE, aunque `ATPM` sin carbono en M9 es `0.0` y los 8 portadores redox en MEMOTE marcan `0` ciclos).
* **Techo estequiométrico sin regulación:** el rendimiento teórico en glucosa (`0.610 g/g`, por debajo del límite por balance de electrones de `0.637 g/g`) supera el clásico `0.48 g/g` (Yamane, 1993) porque FBA sin restricciones cinéticas aprovecha refijación anaplerótica de CO₂ (`PPC`) y un desvío de salvamento de nucleósidos (`RNDR1`–`DRPA`) que no opera como ruta catabólica central *in vivo*.

---

## Referencias

* Fritzemeier, C. J., et al. (2017). Erroneous energy-generating cycles in published genome scale metabolic networks. *PLoS Comput. Biol.*, 13(4), e1005494.
* King, Z. A., et al. (2016). BiGG Models: A platform for integrating, standardizing and sharing genome-scale models. *Nucleic Acids Res.*, 44(D1), D515–D522.
* Lieven, C., et al. (2020). MEMOTE for standardized genome-scale metabolic model testing. *Nat. Biotechnol.*, 38(3), 272–276.
* Machado, D., et al. (2018). Fast automated reconstruction of genome-scale metabolic models for microbial species and communities. *Nucleic Acids Res.*, 46(15), 7542–7553.
* Quillaguamán, J., et al. (2006). Poly(β-hydroxybutyrate) production by a moderate halophile, *Halomonas boliviensis* LC1. *Enzyme Microb. Technol.*, 38(1–2), 148–154.
* Quillaguamán, J., et al. (2010). Synthesis and production of polyhydroxyalkanoates by halophiles. *Appl. Microbiol. Biotechnol.*, 85(6), 1687–1696.
* Thiele, I., & Palsson, B. Ø. (2010). A protocol for generating a high-quality genome-scale metabolic reconstruction. *Nat. Protoc.*, 5(1), 93–121.
* Yamane, T. (1993). Yield of poly-D(-)-3-hydroxybutyrate from various carbon sources: A theoretical study. *Biotechnol. Bioeng.*, 41(1), 165–170.

---

## Autor y licencia

**Manuel Isaias Rodriguez Espejo** — [GitHub](https://github.com/mrodrigueze) · [LinkedIn](https://www.linkedin.com/in/mrodrigueze/)  
Distribuido bajo la [Licencia MIT](LICENSE).
