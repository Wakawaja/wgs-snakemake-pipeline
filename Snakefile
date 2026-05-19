configfile: "config.yaml"

rule all:
    input:
        expand("results/mapped/{sample}.sorted.bam", sample=config["samples"])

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
