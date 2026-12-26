# PG-NMF

Rank-one projector regularization in nonnegative matrix factorization for semi-supervised image clustering.

## Quick start (MATLAB R2019a)

Run from the repository root. The summary uses saved scores and needs no images.

    summary = summarize_pg();

Optdigits is bundled under CC BY 4.0. Test the complete pipeline on one split:

    verify_data([], 'Optdigits');
    result = run_all([], 'Optdigits', 1);

For COIL20, follow the [dataset guide](data/README.md), place COIL20.mat in data/ and run:

    [scores,H,J] = run_pg('data','COIL20',1);
    figure; plot(J); xlabel('Sweep'); ylabel('Objective');
    legend('PG-NMF','Spherical smoothing');

The code uses matchpairs for cluster matching. H contains the PG-NMF codes. J contains the two objective histories in separate columns. The objectives use different penalties; compare each trajectory with its own starting value. The two rows of scores contain PG-NMF and the spherical control. Columns give ACC, NMI, mean similarity within classes and mean similarity between classes. Scores in scores.csv are fractions. The summary reports ACC and NMI in percent and their differences in percentage points.

## Data and splits

See the [dataset guide](data/README.md) for file links, licenses and exact versions. The [nine-dataset summary](results/main_results.csv) uses the 180 archived pairs in scores.csv. ACC and NMI are reported as means and sample standard deviations in percent. Deltas are PG-NMF minus spherical smoothing in percentage points (ACC and NMI) or raw similarity units (within and between).

Each line of splits.txt gives the dataset, split number (1 to 20), sample count and one-based labeled row indices. All other rows form the evaluation set. For a labeling rate of p percent and a class of size n, select ceil(p*n/100) labeled images independently in each class. The main study uses p = 10. For example, COIL20 has 72 images per class, so each split labels 8 per class (160 total) and evaluates 1,280. The runner checks every class before fitting. Graph scoring uses only the observed labels. The runner compares each fit with the corresponding archived row and prints the largest absolute discrepancy.

## Reproduce the paired experiment

    verify_data('data');
    out = run_all('data');
    writetable(out,'my_runs.csv');

For a subset, use e.g. run_all('data',{'COIL20','PIE'},1:3). The full run requires all nine files including MSRA25. Missing or mismatched inputs stop execution before fitting. run_all returns newly computed scores and leaves the reference CSV unchanged.

pg_graph_pool_r2019a.m constructs the candidate graphs. pg_init.m scores each graph by three-fold held-out margins, mixes the candidates and initializes the codes. pg_fit.m performs 30 alternating sweeps. Mode 2 uses projector smoothing and mode 1 uses ordinary smoothing on unit codes. The graph, initial factors and labeled rows are identical within a pair.

This release covers the nine-dataset PG-NMF comparison with spherical smoothing, including the fixed masks and 180 paired results. It does not contain third-party baseline implementations or the other experimental sweeps.
