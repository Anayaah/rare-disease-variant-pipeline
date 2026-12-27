process SUMMARISE_SENSITIVITY {
    container 'ubuntu:24.04'
    publishDir "results/summary", mode: 'copy'

    input:
    path sim_files

    output:
    path "sensitivity.tsv"

    script:
    """
    summarise_sensitivity.sh sensitivity.tsv $sim_files
    """
}
