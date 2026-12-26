# Data for the nine-dataset comparison

Only Optdigits is included. Seven other files match the corresponding [HLPNMF release](https://github.com/ljisxz/HLPNMF/tree/00ba5aacd210e5df2304ae370d34a4395a706e27) byte for byte. Follow each dataset owner's terms. Where permitted, use the link in the last column and download the raw MAT file into this directory. The loader accepts either filename shown.

| Local file | Images | Features | Classes | Source file |
|---|---:|---:|---:|---|
| AR.mat | 1680 | 2000 | 120 | [AR.mat](https://github.com/ljisxz/HLPNMF/blob/00ba5aacd210e5df2304ae370d34a4395a706e27/AR.mat) |
| COIL100.mat | 7200 | 1024 | 100 | [COIL100.mat](https://github.com/ljisxz/HLPNMF/blob/00ba5aacd210e5df2304ae370d34a4395a706e27/COIL100.mat) |
| COIL20.mat | 1440 | 1024 | 20 | [COIL20.mat](https://github.com/ljisxz/HLPNMF/blob/00ba5aacd210e5df2304ae370d34a4395a706e27/COIL20.mat) |
| MNIST.mat | 6996 | 784 | 10 | [MNIST_Han.mat](https://github.com/ljisxz/HLPNMF/blob/00ba5aacd210e5df2304ae370d34a4395a706e27/MNIST_Han.mat) |
| MSRA25.mat | 1799 | 256 | 12 | MSRA25.mat (see below) |
| Optdigits.mat | 5620 | 64 | 10 | [Optdigits.mat](Optdigits.mat) (included) |
| Palm.mat | 2000 | 256 | 100 | [Palm.mat](https://github.com/ljisxz/HLPNMF/blob/00ba5aacd210e5df2304ae370d34a4395a706e27/Palm.mat) |
| PIE.mat | 2856 | 1024 | 68 | [CMU_PIE_fac.mat](https://github.com/ljisxz/HLPNMF/blob/00ba5aacd210e5df2304ae370d34a4395a706e27/CMU_PIE_fac.mat) |
| YaleB.mat | 2414 | 1024 | 38 | [YaleB.mat](https://github.com/ljisxz/HLPNMF/blob/00ba5aacd210e5df2304ae370d34a4395a706e27/YaleB.mat) |

## Versions and access

- MSRA25: the experiment uses the 1,799-image, 12-class version with 256 features. The pinned collection does not include this file. An exact public download has not been verified. If you have an authorized copy, verify the ordered arrays against manifest.csv. Contact the study authors for version information. All other datasets can run independently.
- PIE: use CMU_PIE_fac.mat for the main study. The separate scalability experiment used 11,560 images (68 identities with 170 images each). Its masks and inputs are outside this release.
- MNIST: use the 6,996-row subset, not a newly sampled subset. Never reorder by class.
- Optdigits: E. Alpaydin and C. Kaynak (1998), [Optical Recognition of Handwritten Digits](https://doi.org/10.24432/C50P49), UCI Machine Learning Repository, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adaptation: concatenate optdigits.tra and optdigits.tes in that order, store columns 1-64 as fea and column 65 as gnd in a compressed MAT file. All values and row order are preserved. The license applies to this dataset.

## Verification and preprocessing

Run from the project root with MATLAB R2019a and the JVM enabled:

    verify_data('data',{'Optdigits','PIE'});
    [X,y] = prepare_data('data','PIE');

The loader checks the sample count, feature width, class count and ordered array digest before processing. manifest.csv uses SHA-256 over fea(:) followed by gnd(:), both encoded as little-endian doubles in MATLAB column-major order. The root data.sha256 records the original study files, including ancillary fields. The smaller distributed Optdigits container has a different file hash and identical array digest.

Each row of fea represents one image. prepare_data maps labels to consecutive indices, clips negative values to zero and divides each row by the larger of its Euclidean norm and 1e-8. These operations preserve the row indices used by splits.txt. Starting from raw photographs or a different ordering requires the original sample selection and feature layout.
