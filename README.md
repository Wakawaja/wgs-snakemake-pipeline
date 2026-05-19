# WGS Snakemake Pipeline

Este es un pipeline automatizado de secuenciación de genoma completo (WGS) desarrollado en **Snakemake**, basado en el flujo práctico de *Eric C. Anderson (Practical Computing and Bioinformatics for Conservation and Evolutionary Genomics)*.

## 🧬 Flujo del Análisis
1. **Indexación:** Indexación del genoma de referencia con `bwa index`.
2. **Alineación:** Mapeo de lecturas pareadas FASTQ y conversión a BAM ordenado con `bwa mem` y `samtools`.
3. **Control de Duplicados:** Remoción de duplicados de PCR mediante `samtools rmdup`.
4. **Variant Calling:** Llamado conjunto de variantes genéticas con `bcftools mpileup` y `bcftools call` para generar el archivo VCF final.

## 🚀 Requisitos e Instalación
El entorno bioinformático fue gestionado utilizando **Miniforge/Mamba**:
```bash
mamba create -n wgs_pipeline snakemake bwa samtools bcftools wgsim -c conda-forge -c bioconda -y
conda activate wgs_pipeline
```

## ⚙️ Ejecución
```bash
snakemake --cores 4
```
