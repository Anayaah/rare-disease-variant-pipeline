process SIMULATE_DEPTH {
    container 'python:3.12-slim'
    publishDir "results/depth", mode: 'copy'

    input:
    tuple path(vcf_file), val(depth)

    output:
    path "sim_${vcf_file.baseName}_d${depth}.tsv"

    script:
    """
    simulate_depth.py $vcf_file $depth 100 42 sim_${vcf_file.baseName}_d${depth}.tsv ${params.error_rate}
    """
}
