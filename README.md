# iHbolLC1_PHB

Modelo metabólico a escala genómica de *Halomonas boliviensis* LC1 (`GCF_000236035.1`) reconstruido con CarveMe y curado para el análisis de producción de polihidroxibutirato (PHB) por la vía canónica dependiente de NADPH (`PhaA`–`PhaB`–`PhaC`).

## Estructura del repositorio

```text
hboliviensis-phb-gem/
├── data/
│   └── proteome_source.md           # Trazabilidad del proteoma de referencia (NCBI PGAP)
├── envs/
│   ├── env_hbol_gem.yml             # Entorno principal (COBRApy, GLPK, pandas, matplotlib)
│   └── env_memote.yml               # Entorno de auditoría (MEMOTE)
├── models/
│   ├── draft_carveme.xml            # Borrador generado con CarveMe 1.6.6
│   └── hboliviensis_phb.xml         # Modelo curado y congelado (iHbolLC1_PHB, SBML L3V1 FBC v2)
├── notebooks/
│   ├── 01_audit_draft.ipynb         # Fase 1: Diagnóstico de solo lectura del borrador
│   ├── 02_curate_model.ipynb        # Fase 2: Curación dirigida y exportación SBML
│   └── 03_validate_and_fba.ipynb    # Fase 4: Validación fisiológica, FBA, pFBA y FVA
├── results/
│   ├── curation_log.csv             # Registro trazable de curaciones
│   ├── memote_draft.html            # Reporte MEMOTE del borrador
│   ├── memote_curated.html          # Reporte MEMOTE del modelo curado (Fase 3)
│   ├── substrate_validation.csv     # Evaluación en 7 fuentes de carbono
│   ├── production_envelope.csv      # Envolvente crecimiento–PHB en D-glucosa (M9)
│   ├── fig_production_envelope.png  # Figura de envolvente crecimiento–PHB
│   ├── nitrogen_limitation.csv      # Efecto de la limitación de NH4+
│   ├── sensitivity_atpm.csv         # Sensibilidad a mantenimiento celular (ATPM)
│   ├── sensitivity_o2.csv           # Sensibilidad a disponibilidad de O2
│   └── flux_distribution_phb.csv    # Distribución pFBA y variabilidad FVA
├── scripts/
│   └── 01_reconstruct.sh            # Script de reconstrucción automatizada en Linux (CarveMe)
├── .gitattributes
├── .gitignore
├── LICENSE
└── README.md
```

## Flujo de trabajo y reproducibilidad

El flujo separa estrictamente la reconstrucción automatizada, el diagnóstico, la curación, el control de calidad independiente y la simulación (Thiele & Palsson, 2010).

### 1. Reconstrucción del borrador (Linux / WSL — CarveMe)

Reconstrucción automatizada a partir del proteoma de referencia de *H. boliviensis* LC1 (`GCF_000236035.1`, NCBI RefSeq PGAP) usando plantilla universal Gram-negativa (`gramneg`) y *gap-filling* en medio mínimo aerobio M9 (Machado et al., 2018):

```bash
# Ejecutar script de reconstrucción
bash scripts/01_reconstruct.sh
```

Comando base equivalente ejecutado en entorno con CarveMe 1.6.6:

```bash
carve data/GCF_000236035.1_protein.faa \
  --universe gramneg \
  --gapfill M9 \
  --output models/draft_carveme.xml
```

### 2. Entornos de análisis (Conda)

```bash
conda env create -f envs/env_hbol_gem.yml
conda env create -f envs/env_memote.yml
```

### 3. Auditoría base del borrador (Fase 1)

```bash
# Auditoría estructural independiente con MEMOTE
conda activate env_memote
export DISABLE_PANDERA_IMPORT_WARNING=True   # En Windows CMD: set DISABLE_PANDERA_IMPORT_WARNING=True
memote report snapshot models/draft_carveme.xml --filename results/memote_draft.html
```

Diagnóstico funcional sin modificaciones sobre el borrador ejecutando `notebooks/01_audit_draft.ipynb` (kernel `env_hbol_gem`).

### 4. Curación dirigida (Fase 2)

Ejecución secuencial de `notebooks/02_curate_model.ipynb` (kernel `env_hbol_gem`), que aplica seis intervenciones mínimas documentadas en `results/curation_log.csv` y exporta `models/hboliviensis_phb.xml`:

* Eliminación de `GCDH`, `BTS2` y `BTS3r` (duplicados sin GPR/cofactor causantes de ciclos energéticos y bombeo redox; EC `1.3.8.6` y EC `2.8.1.6` conservadas en `GLUTCOADHc` y `BTS4`).
* Corrección de carga fisiológica de `3hbcoa__R_c` (`0` → `-4`, estándar BiGG).
* Actualización de GPR en `AACOAR_syn` (`WP_007111780_1 or WP_007114078_1`, incorporando `phbB` de NCBI PGAP).
* Restricción catabólica en β-oxidación (`HBCE`: `[-1000, 0]`; `HBCHLR`: `[0, 1000]`) para asegurar síntesis de PHB dependiente de NADPH en carbohidratos y sustratos simples.
* Adición de `PHB_c` (`C4H6O2`, compartimento `C_c`), PHB sintasa `PHBS` (`WP_007113284_1`, EC `2.3.1.304`) y demanda irreversible `DM_PHB_c`.
* Reexportación en SBML L3V1 FBC v2 con el medio M9 definido vía `model.medium`.

### 5. Control de calidad independiente (Fase 3)

```bash
conda activate env_memote
export DISABLE_PANDERA_IMPORT_WARNING=True   # En Windows CMD: set DISABLE_PANDERA_IMPORT_WARNING=True
memote report snapshot models/hboliviensis_phb.xml --filename results/memote_curated.html
```

### 6. Validación fisiológica y análisis FBA (Fase 4)

Ejecución de `notebooks/03_validate_and_fba.ipynb` (kernel `env_hbol_gem`). Todas las simulaciones (`pfba`, `production_envelope`, sensibilidad y `flux_variability_analysis` con `fraction_of_optimum=1.0`, `pfba_factor=1.05`) se realizan dentro de contextos temporales (`with model:`) sin modificar el archivo SBML congelado.

## Resumen de resultados

### Borrador vs. modelo curado (M9 aerobio, 10 mmol/gDW/h D-glucosa)

| Indicador | Borrador (`draft_carveme.xml`) | Curado (`iHbolLC1_PHB`) |
| :--- | :---: | :---: |
| Reacciones / Metabolitos / Genes | 2,729 / 1,749 / 1,300 | 2,728 / 1,750 / 1,301 |
| Compartimentos / Intercambios M9 al cargar | 3 / 325 | 3 / 20 |
| `ATPM` máximo sin fuente de carbono | 320.0 mmol/gDW/h | 0.0 mmol/gDW/h |
| $\mu_{\max}$ / $Y_{X/S}$ | 1.4622 h⁻¹ / 0.812 gDW/g | 1.0061 h⁻¹ / 0.558 gDW/g |
| Cociente respiratorio ($\text{RQ} = q_{\text{CO}_2}/q_{\text{O}_2}$) | 0.000 | 1.129 |
| Secreción de $\text{H}_2\text{S}$ | 6.4518 mmol/gDW/h | 0.0000 mmol/gDW/h |
| `PHB_max` en glucosa / Uso de `AACOAR_syn` | Incompleta | 12.7559 mmol/gDW/h (0.610 g/g) / 100% |
| Cierre de C / electrones en `PHB_max` | — | 60.00 / 60.00 C · 240.00 / 240.00 e⁻ |
| MEMOTE Total / Masa / Carga / SBO | — | 74% / 99.9% / 80.1% / 100% |
| MEMOTE EGC en portadores redox (8/8) | Fallos | 0 ciclos |

### Validación en fuentes de carbono (normalizado a 60.0 mmol C/gDW/h)

| Sustrato | Intercambio | $\mu_{\max}$ (h⁻¹) | `PHB_max` (mmol/gDW/h) | $Y_{\text{PHB}/S}$ (g/g) | Uso `AACOAR_syn` |
| :--- | :--- | :---: | :---: | :---: | :---: |
| D-Glucosa | `EX_glc__D_e` | 1.0061 | 12.7559 | 0.610 | 100% |
| Sacarosa | `EX_sucr_e` | 1.0007 | 12.7477 | 0.641 | 100% |
| D-Xilosa | `EX_xyl__D_e` | 0.9932 | 12.6486 | 0.604 | 100% |
| Maltosa | `EX_malt_e` | 1.0007 | 12.7477 | 0.641 | 100% |
| Glicerol | `EX_glyc_e` | 1.1416 | 13.8739 | 0.648 | 100% |
| Acetato | `EX_ac_e` | 0.6466 | 11.6667 | 0.567 | 100% |
| Butirato | `EX_but_e` | 0.8025 | 15.0000 | 0.988 | 100% |

* **Limitación de nitrógeno:** reducir `EX_nh4_e` de 100% a 0% del óptimo de crecimiento redirige el carbono excedente hacia PHB (`0.00` → `6.87` al 50% → `11.62` al 10% → `12.76 mmol/gDW/h` al 0%).
* **Sensibilidad:** `PHB_max` se mantiene estable a baja aireación (`< 5 mmol O2/gDW/h`) y varía de `12.76` a `12.49 mmol/gDW/h` para `ATPM` entre `0.0` y `8.39 mmol/gDW/h`.

## Alcance y limitaciones

* **Biomasa y mantenimiento:** se conservan la ecuación de biomasa Gram-negativa estándar de CarveMe y `ATPM = 0.0` por defecto (evaluado mediante sensibilidad en Fase 4), evitando parametrizaciones sin datos experimentales propios.
* **Sustratos objetivo:** la restricción catabólica en β-oxidación (`HBCE`, `HBCHLR`) aplica a carbohidratos y sustratos simples; simular síntesis de PHA a partir de ácidos grasos largos requeriría relajar estas cotas.
* **Rutas periféricas:** fuera del metabolismo central y la vía de PHB se mantienen sin intervención manual las reacciones de la plantilla universal (incluida `PYDXO` en vitamina B6, que permanece activa bajo el cierre de bordes de MEMOTE, aunque el control `ATPM` en M9 es `0.0` y los 8 portadores redox en MEMOTE marcan `0` ciclos).
* **Techo estequiométrico sin regulación:** el rendimiento máximo en glucosa (`0.610 g/g`, por debajo del límite por balance de electrones de `0.637 g/g`) supera la referencia descarboxilativa clásica (`0.48 g/g`; Yamane, 1993) debido a la refijación anaplerótica (`PPC`) y al desvío de salvamento de desoxirribonucleótidos (`RNDR1`–`DRPA`) activos en FBA sin restricciones cinéticas.

## Referencias

* Fritzemeier, C. J., et al. (2017). *PLoS Computational Biology*, 13(4), e1005494.
* King, Z. A., et al. (2016). *Nucleic Acids Research*, 44(D1), D515–D522.
* Lieven, C., et al. (2020). *Nature Biotechnology*, 38(3), 272–276.
* Machado, D., et al. (2018). *Nucleic Acids Research*, 46(15), 7542–7553.
* Quillaguamán, J., et al. (2006). *Enzyme and Microbial Technology*, 38(1–2), 148–154.
* Quillaguamán, J., et al. (2010). *Applied Microbiology and Biotechnology*, 85(6), 1687–1696.
* Thiele, I., & Palsson, B. Ø. (2010). *Nature Protocols*, 5(1), 93–121.
* Yamane, T. (1993). *Biotechnology and Bioengineering*, 41(1), 165–170.

## Autor

**Manuel Isaias Rodriguez Espejo** — [GitHub](https://github.com/mrodrigueze) · [LinkedIn](https://www.linkedin.com/in/mrodrigueze/)