# PG-NMF

Rank-one projector regularization in nonnegative matrix factorization for semi-supervised image clustering.

## Quick start (MATLAB R2019a)

Run from the repository root. The summary uses saved scores and needs no images.

    summary = summarize_pg();

To fit both models on the first COIL20 split, put COIL20.mat in data/ and run:

    [scores,H,J] = run_pg('data','COIL20',1);
    figure; plot(J); xlabel('Sweep'); ylabel('Objective');
    legend('PG-NMF','Spherical smoothing');

The code uses matchpairs for cluster matching. H contains the PG-NMF codes. J contains the two objective histories in separate columns. The objectives use different penalties; compare each trajectory with its own starting value. The two rows of scores contain PG-NMF and the spherical control. Columns give ACC, NMI, mean similarity within classes and mean similarity between classes. Scores in scores.csv are fractions. The summary reports ACC and NMI in percent and their differences in percentage points.

## Data and splits

Use a MAT file named after the dataset, with fea (one image per row) and gnd (one class ID per row). Preserve row and feature order. See the [HLPNMF data collection](https://github.com/ljisxz/HLPNMF) for benchmark versions and [UCI Optical Recognition of Handwritten Digits](https://archive.ics.uci.edu/dataset/80/optical+recognition+of+handwritten+digits) for Optdigits. Follow the original access and usage terms. The images are not distributed here.

Sample counts: AR 1680, COIL100 7200, COIL20 1440, MNIST 6996, MSRA25 1799, Optdigits 5620, PIE 2856, Palm 2000 and YaleB 2414. The scalability version of PIE is a different collection. data.sha256 identifies the exact local MAT files by byte content; re-saving a MAT file may change its checksum.

Each line of splits.txt gives the dataset, split number (1 to 20), sample count and one-based labeled row indices. All other rows form the evaluation set. Each class contributes 10% labeled samples rounded up. Graph scoring uses only the observed labels. The runner compares each fit with the corresponding archived row and prints the largest absolute discrepancy.

## Reproduce the paired experiment

    a = readtable('scores.csv');
    for k = 1:height(a)
        run_pg('data',a.dataset{k},a.split(k));
    end

pg_graph_pool_r2019a.m constructs the candidate graphs. pg_init.m scores each graph by three-fold held-out margins, mixes the candidates and initializes the codes. pg_fit.m performs 30 alternating sweeps. Mode 2 uses projector smoothing and mode 1 uses ordinary smoothing on unit codes. The graph, initial factors and labeled rows are identical within a pair.

This release covers the nine-dataset PG-NMF comparison with spherical smoothing, including the fixed masks and 180 paired results. It does not contain third-party baseline implementations or the other experimental sweeps.
