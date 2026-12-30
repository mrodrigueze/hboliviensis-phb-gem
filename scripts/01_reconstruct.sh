#!/usr/bin/env bash
# Reconstrucción GEM de Halomonas boliviensis LC1 (RefSeq GCF_000236035.1)
# Requiere: CarveMe 1.6.6, DIAMOND 2.1.11 y CPLEX

carve data/raw/protein.faa \
  -u gramneg \
  -g M9 \
  -i M9 \
  --fbc2 \
  --solver cplex \
  -o models/draft_carveme.xml