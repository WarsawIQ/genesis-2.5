# One detailed morphology, CPU vs CUDA fp32 (inf03, 2026-11-30)

N = 1 cell of 2000 and 8000 compartments, hh_multicompartment_createmap.g,
K = 2000 steps, chanmode 4, five interleaved repetitions per arm, on the A100
of inf03. The measurement behind the "one detailed morphology" row of the
regimes table (claims single_morph_*), asked for by reviewer 3 (item 8) in the
second review round.

## How the checkout was prepared

The binaries are the ones in the v2.6.0 release archive, not a new build. The
archive genesis-v2.6.0-linux-x86_64.tar.gz (sha256 30335ae0..., the value in
../../release/v2.6.0/manifest.txt) was copied to ~/single-morph-setup on the
cluster together with cluster_bringup/campaign/single_morphology_check.sh
(sha256 0562008c..., the committed file). Then, on miranda:

    git clone --branch v2.6.0 --depth 1 https://github.com/WarsawIQ/genesis-2.5 ~/single-morph-v260
    cd ~/single-morph-v260                    # git describe: v2.6.0, clean
    tar xzf ~/single-morph-setup/genesis-v2.6.0-linux-x86_64.tar.gz -C ~/single-morph-setup
    cp ~/single-morph-setup/genesis-v2.6.0-linux-x86_64/bin/nxgenesis \
       ~/single-morph-setup/genesis-v2.6.0-linux-x86_64/bin/nxgenesis_nocl genesis/src/
    cp ~/single-morph-setup/single_morphology_check.sh cluster_bringup/campaign/

    nxgenesis       4c899ad2433c1aa7fa629192fa3134c297e523ba1b60265c778274a3d502bcbd
    nxgenesis_nocl  19d9733bbc00d1d21f06c099775a859402b50403e08412ec7ab72b7d22f02dac

v2.6.0 does not contain the script, hence the copy. The script sources
lib.sh from the checkout, so it ran with v2.6.0's lib.sh; the later changes to
lib.sh do not touch the parts it uses (has_gpu, cuda_env, numa_node,
CAMPAIGN_MEM_MIB).

## How it was run

On inf03, from ~/single-morph-v260. A short check first (smoke_k200/):

    NCOMPS=2000 K=200 SINGLE_OUT=$HOME/single-morph-setup/smoke \
        sh cluster_bringup/campaign/single_morphology_check.sh $HOME/single-morph-v260 1

then the measurement (run.log is its output):

    sh cluster_bringup/campaign/single_morphology_check.sh $HOME/single-morph-v260 5

The A100 held 0 MiB at 0 % before (04:32:38 CET) and after (04:34:09); the
run took 1.5 minutes. The directory was copied back with tar and its sha256
sums compared with the cluster's: identical.

## Result

Means of the five repetitions: end to end the GPU is 10.1x slower at 2000
compartments (CPU 0.344 s, CUDA 3.46 s) and 11.0x at 8000 (1.20 s, 13.17 s);
per step 13x and 19x. Between the arms the soma voltage differs by 4e-8 V and
the far-end voltage by 7e-7 V. The first version of the paper quoted the
kernel as about 20-21x slower per step; that measurement's data file was never
committed.
