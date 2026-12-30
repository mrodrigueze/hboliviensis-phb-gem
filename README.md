# iHbolLC1_PHB — Modelo metabólico a escala genómica de *Halomonas boliviensis* LC1 para producción de PHB

Reconstrucción borrador, curación dirigida y análisis de balance de flujos (FBA) del modelo metabólico a escala genómica de *Halomonas boliviensis* LC1 (`GCF_000236035.1`), orientado a la biosíntesis de polihidroxibutirato (PHB) por la vía canónica dependiente de NADPH (`PhaA`–`PhaB`–`PhaC`).

## Estructura del repositorio

```text
hboliviensis-phb-gem/
├── data/
│   └── proteome_source.md           # Referencia del proteoma utilizado (GCF_000236035.1)
├── envs/
│   ├── env_hbol_gem.yml             # Entorno principal (COBRApy, GLPK, pandas, matplotlib)
│   └── env_memote.yml               # Entorno de auditoría independiente (MEMOTE)
├── models/
│   ├── draft_carveme.xml            # Borrador generado con CarveMe 1.6.6
│   └── hboliviensis_phb.xml         # Modelo curado y congelado (iHbolLC1_PHB, SBML FBC v2)
├── notebooks/
│   ├── 01_audit_draft.ipynb         # Fase 1: Diagnóstico de solo lectura del borrador
│   ├── 02_curate_model.ipynb        # Fase 2: Curación dirigida y verificación funcional
│   └── 03_validate_and_fba.ipynb    # Fase 4: Validación fisiológica, FBA, pFBA y FVA
├── results/
│   ├── curation_log.csv             # Registro trazable de todas las ediciones aplicadas
│   ├── memote_draft.html            # Reporte MEMOTE del borrador
│   ├── memote_curated.html          # Reporte MEMOTE del modelo curado (Fase 3)
│   ├── substrate_validation.csv     # Crecimiento y PHB en 7 fuentes de carbono
│   ├── production_envelope.csv      # Envolvente crecimiento–PHB en D-glucosa (M9)
│   ├── fig_production_envelope.png  # Gráfica de envolvente crecimiento–PHB
│   ├── nitrogen_limitation.csv      # Redirección de carbono a PHB bajo limitación de NH4+
│   ├── sensitivity_atpm.csv         # Sensibilidad a mantenimiento celular (ATPM)
│   ├── sensitivity_o2.csv           # Sensibilidad a disponibilidad de oxígeno
│   └── flux_distribution_phb.csv    # Distribución pFBA y variabilidad FVA (PHB_max)
├── .gitattributes
├── .gitignore
└── README.md
```

## Flujo metodológico

El flujo separa estrictamente el diagnóstico, la curación, el control de calidad independiente y el análisis fisiológico (Thiele & Palsson, 2010):

1. **Auditoría base (`01_audit_draft.ipynb` + `memote_draft.html`):** evaluación de solo lectura del borrador de CarveMe 1.6.6 (Machado et al., 2018) sobre medio mínimo aerobio M9, balance químico, ciclos generadores de energía (EGC) y completitud de la ruta de PHB.
2. **Curación dirigida (`02_curate_model.ipynb`):** intervención mínima y trazable (`results/curation_log.csv`) sobre seis elementos críticos:
   * Eliminación de reacciones duplicadas/sin GPR causantes de EGC y bombeo redox espurio (`GCDH`, `BTS2`, `BTS3r`), conservando las reacciones anotadas `GLUTCOADHc` (`WP_007111527_1`) y `BTS4` (`WP_007111617_1`).
   * Corrección de carga fisiológica del precursor `3hbcoa__R_c` (`0` → `-4`, estándar BiGG).
   * Actualización de regla GPR en `AACOAR_syn` (`WP_007111780_1 or WP_007114078_1`, incorporando `phbB` de NCBI PGAP).
   * Restricción a dirección catabólica en β-oxidación (`HBCE`: `(-1000, 0)`, `HBCHLR`: `(0, 1000)`) para asegurar síntesis vía NADPH en carbohidratos y sustratos simples.
   * Incorporación de `PHB_c` (`C4H6O2`, compartimento citosólico `C_c`), PHB sintasa clase I `PHBS` (`WP_007113284_1`, EC `2.3.1.304`) y reacción de demanda irreversible `DM_PHB_c`.
   * Reexportación en formato SBML L3V1 FBC v2 con el medio M9 fijado vía `model.medium`.
3. **Control de calidad independiente (`memote_curated.html`):** auditoría estandarizada con MEMOTE (Lieven et al., 2020) como compuerta previa a las simulaciones.
4. **Validación y análisis FBA (`03_validate_and_fba.ipynb`):** simulaciones sin ediciones permanentes al archivo SBML congelado (`models/hboliviensis_phb.xml`).

## Resultados principales

### Comparación estructural y fisiológica (M9 aerobio, 10 mmol/gDW/h D-glucosa)

| Indicador | Borrador (`draft_carveme.xml`) | Curado (`iHbolLC1_PHB`) |
| :--- | :---: | :---: |
| Reacciones / Metabolitos / Genes | 2,729 / 1,749 / 1,300 | 2,728 / 1,750 / 1,301 |
| Compartimentos / Intercambios M9 al recargar | 3 / 325 (advertencias) | 3 / 20 (recarga limpia) |
| `ATPM` máximo sin fuente de carbono | 320.0 mmol/gDW/h | 0.0 mmol/gDW/h |
| Tasa de crecimiento (`μ_max`) / `Y_X/S` | 1.4622 h⁻¹ / 0.812 gDW/g | 1.0061 h⁻¹ / 0.558 gDW/g |
| Cociente respiratorio (`RQ = CO2/O2`) | 0.000 | 1.129 |
| Secreción de `H2S` | 6.4518 mmol/gDW/h | 0.0000 mmol/gDW/h |
| `PHB_max` en glucosa / Uso de `AACOAR_syn` | Incompleta | 12.7559 mmol/gDW/h (0.610 g/g) / 100% |
| Cierre de carbono / electrones en `PHB_max` | — | 60.00 / 60.00 C · 240.00 / 240.00 e⁻ |
| MEMOTE Total Score / Mass / Charge / SBO | — | 74% / 99.9% / 80.1% / 100% |
| MEMOTE EGC en portadores redox (8/8) | Fallos | 0 ciclos |

### Validación en fuentes de carbono (normalizado a 60.0 mmol C/gDW/h)

| Sustrato | Intercambio | `μ_max` (h⁻¹) | `PHB_max` (mmol/gDW/h) | `Y_PHB/S` (g/g) | Uso `AACOAR_syn` |
| :--- | :--- | :---: | :---: | :---: | :---: |
| D-Glucosa | `EX_glc__D_e` | 1.0061 | 12.7559 | 0.610 | 100% |
| Sacarosa | `EX_sucr_e` | 1.0007 | 12.7477 | 0.641 | 100% |
| D-Xilosa | `EX_xyl__D_e` | 0.9932 | 12.6486 | 0.604 | 100% |
| Maltosa | `EX_malt_e` | 1.0007 | 12.7477 | 0.641 | 100% |
| Glicerol | `EX_glyc_e` | 1.1416 | 13.8739 | 0.648 | 100% |
| Acetato | `EX_ac_e` | 0.6466 | 11.6667 | 0.567 | 100% |
| Butirato | `EX_but_e` | 0.8025 | 15.0000 | 0.988 | 100% |

* **Limitación de nitrógeno:** la restricción de `EX_nh4_e` (100% → 0% del requerimiento en `μ_max`) redirige progresivamente el exceso de carbono hacia PHB (`0.00` → `6.87` al 50% → `11.62` al 10% → `12.76 mmol/gDW/h` al 0%).
* **Sensibilidad:** `PHB_max` presenta baja demanda de oxígeno (`< 5 mmol/gDW/h`) y variación acotada frente a `ATPM` (`12.76` a `12.49 mmol/gDW/h` para `ATPM` entre `0` y `8.39 mmol/gDW/h`).

## Alcance y limitaciones

* **Biomasa y mantenimiento:** se conserva la ecuación de biomasa universal Gram-negativa de CarveMe y `ATPM = 0.0` por defecto (evaluado mediante sensibilidad en Fase 4), evitando parametrizaciones sin mediciones experimentales propias.
* **Sustratos objetivo:** la restricción catabólica en β-oxidación (`HBCE`, `HBCHLR`) está diseñada para cultivos en carbohidratos y sustratos simples; simular síntesis de PHA desde ácidos grasos largos requeriría relajar estas cotas.
* **Rutas periféricas:** fuera del metabolismo central y la ruta de PHB se mantienen sin cambios las reacciones de la plantilla universal (incluida `PYDXO` en vitamina B6, que permanece activa bajo el cierre de bordes de MEMOTE, aunque el control `ATPM` en M9 es `0.0` y los 8 portadores redox en MEMOTE marcan `0` ciclos).
* **Techo estequiométrico sin regulación:** el rendimiento teórico en glucosa (`0.610 g/g`, inferior al límite por balance de electrones de `0.637 g/g`) supera el clásico `0.48 g/g` (Yamane, 1993) porque el optimizador utiliza refijación de $\text{CO}_2$ (`PPC`) y un desvío de salvamento de nucleósidos (`RNDR1`–`DRPA`) que no opera como vía catabólica *in vivo*.

## Reproducibilidad

```bash
# 1. Crear entornos Conda
conda env create -f envs/env_hbol_gem.yml
conda env create -f envs/env_memote.yml

# 2. Ejecutar cuadernos en orden (kernel env_hbol_gem)
# notebooks/01_audit_draft.ipynb
# notebooks/02_curate_model.ipynb
# notebooks/03_validate_and_fba.ipynb

# 3. Auditoría MEMOTE (entorno env_memote)
conda activate env_memote
memote report snapshot models/hboliviensis_phb.xml --filename results/memote_curated.html
```

## Referencias

* Fritzemeier, C. J., Hartleb, D., Szappanos, B., Papp, B., & Lercher, M. J. (2017). Erroneous energy-generating cycles in published genome scale metabolic networks: Identification and removal. *PLoS Computational Biology*, 13(4), e1005494.
* King, Z. A., et al. (2016). BiGG Models: A platform for integrating, standardizing and sharing genome-scale models. *Nucleic Acids Research*, 44(D1), D515–D522.
* Lieven, C., et al. (2020). MEMOTE for standardized genome-scale metabolic model testing. *Nature Biotechnology*, 38(3), 272–276.
* Machado, D., Andrejev, S., Tramontano, M., & Patil, K. R. (2018). Fast automated reconstruction of genome-scale metabolic models for microbial species and communities. *Nucleic Acids Research*, 46(15), 7542–7553.
* Quillaguamán, J., Delgado, O., Mattiasson, B., & Hatti-Kaul, R. (2006). Poly(β-hydroxybutyrate) production by a moderate halophile, *Halomonas boliviensis* LC1. *Enzyme and Microbial Technology*, 38(1–2), 148–154.
* Quillaguamán, J., Guzmán, H., Van-Thuoc, D., & Hatti-Kaul, R. (2010). Synthesis and production of polyhydroxyalkanoates by halophiles: current potential and future prospects. *Applied Microbiology and Biotechnology*, 85(6), 1687–1696.
* Thiele, I., & Palsson, B. Ø. (2010). A protocol for generating a high-quality genome-scale metabolic reconstruction. *Nature Protocols*, 5(1), 93–121.
* Yamane, T. (1993). Yield of poly-D(-)-3-hydroxybutyrate from various carbon sources: A theoretical study. *Biotechnology and Bioengineering*, 41(1), 165–170.