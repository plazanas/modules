// Copyright (c) the nf-core community under an open-source MIT license.
// See https://github.com/nf-core/modules for full license, file patching instructions and upstream contributing.

process BBMAP_INDEX {
    tag "$fasta"
    label 'process_long'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container
        ? 'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/56/5671f8753e132d88fd7f82d421c22cb9665f027d904bdb4ad19711d615d947db/data'
        : 'community.wave.seqera.io/library/bbmap_pigz:5e1b6b53d1deccb4'}"

    input:
    path fasta

    output:
    path 'ref'                    , emit: index
    tuple val("${task.process}"), val('bbmap'), eval('bbversion.sh | grep -v "Duplicate cpuset"'), emit: versions_bbmap, topic: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    bbmap.sh \\
        ref=${fasta} \\
        $args \\
        threads=$task.cpus \\
        -Xmx${task.memory.toGiga()}g
    """
    stub:
    """
    mkdir -p ref
    touch ref/info.txt
    touch ref/summary.txt
    """
}
