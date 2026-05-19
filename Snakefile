configfile: "config.yaml"

rule all:
    input:
        "results/variants/raw_variants.vcf.gz"

rule bwa_index:
    input:
        config["reference"]
    output:
        multiext(config["reference"], ".amb", ".ann", ".bwt", ".pac", ".sa")
    shell:
        "bwa index {input}"

rule bwa_mem_sort:
    input:
        r1 = lambda wildcards: config["samples"][wildcards.sample]["r1"],
        r2 = lambda wildcards: config["samples"][wildcards.sample]["r2"],
        ref = config["reference"],
        idx = multiext(config["reference"], ".amb", ".ann", ".bwt", ".pac", ".sa")
    output:
        "results/mapped/{sample}.sorted.bam"
    threads: 4
    shell:
        "bwa mem -t {threads} {input.ref} {input.r1} {input.r2} | "
        "samtools view -bS - | "
        "samtools sort -o {output}"

rule samtools_index:
    input:
        "results/mapped/{sample}.sorted.bam"
    output:
        "results/mapped/{sample}.sorted.bam.bai"
    shell:
        "samtools index {input}"

rule remove_duplicates:
    input:
        bam = "results/mapped/{sample}.sorted.bam",
        bai = "results/mapped/{sample}.sorted.bam.bai"
    output:
        "results/dedup/{sample}.dedup.bam"
    shell:
        "samtools rmdup {input.bam} {output}"

rule samtools_index_dedup:
    input:
        "results/dedup/{sample}.dedup.bam"
    output:
        "results/dedup/{sample}.dedup.bam.bai"
    shell:
        "samtools index {input}"

rule variant_calling:
    input:
        bams = expand("results/dedup/{sample}.dedup.bam", sample=config["samples"]),
        bais = expand("results/dedup/{sample}.dedup.bam.bai", sample=config["samples"]),
        ref = config["reference"]
    output:
        "results/variants/raw_variants.vcf.gz"
    shell:
        "bcftools mpileup -f {input.ref} {input.bams} | "
        "bcftools call -mv -Oz -o {output}"
