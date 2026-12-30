include { QC_CHECK } from './modules/qc.nf'
include { BASIC_STATS } from './modules/stats.nf'
include { INJECT_VAF } from './modules/vaf.nf'
include { SIMULATE_DEPTH } from './modules/depth.nf'
include { SUMMARISE_SENSITIVITY } from './modules/summary.nf'

params {
    input_vcf: String = "data/test/sample.vcf"
    error_rate: Float = 0.005
}

workflow {
    vcf_channel = channel.fromPath(params.input_vcf)
    QC_CHECK(vcf_channel)
    BASIC_STATS(vcf_channel)

    pct_channel = channel.of(0, 1, 2, 5, 10, 15, 30)
    INJECT_VAF(vcf_channel.combine(pct_channel))

    SIMULATE_DEPTH(INJECT_VAF.out.combine(channel.of(100, 500)))
    SUMMARISE_SENSITIVITY(SIMULATE_DEPTH.out.collect())
}
