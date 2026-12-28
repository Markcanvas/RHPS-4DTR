# RHPS-4DTR

MATLAB inference code for infrared small target detection using replica hypergraph correction (RH) and pairwise support (PS) after four-dimensional tensor ring background estimation. This release uses the fixed parameter configuration reported in Table 3.

## Quick start

Open MATLAB in the folder containing this README. Tested with MATLAB R2024b on Windows using CPU double precision. No GPU, weights, annotations or network connection are needed. Keep the `private` directory beside `RHPS_4DTR.m`. MATLAB resolves it automatically.

```matlab
maps = run_demo();
imagesc(maps(:,:,8)); axis image off; colormap gray
```

The demo processes frames 0001 through 0015 of sequence 1 and writes grayscale PNGs to `results/sequence1/`. Repeating the demo replaces these output files.

## Detect targets in your data

For a numeric input, provide a height-by-width-by-15 double array of finite grayscale intensities in [0,1]. Both spatial dimensions must be at least 35. The full sequence model needs consecutive frames. Repeating one image changes the temporal background model.

```matlab
frames = read_window(fullfile('data','sequence1'),1);
[maps, response, history] = RHPS_4DTR(frames);
```

- `maps` contains uint8 detection maps, clipped and normalized independently per frame.
- `response` contains signed responses before clipping, normalization and rounding.
- `history` contains one relative reconstruction residual per background iteration.

For a complete sequence, put the source BMPs in a separate input directory. Use a fresh output directory to avoid mixing results.

```text
data/
  sequence1/
    0001.bmp
    0002.bmp
    ...
    0090.bmp
```

```matlab
run_sequence(fullfile('data','sequence1'),fullfile('results','sequence1'),90);
```

Files must be consecutive, beginning at 0001. The reader follows the paper implementation: RGB images are converted to grayscale, then scaled with im2double. Use grayscale intensity images rather than indexed color palettes. The requested frame count must be a multiple of 15. No padding or sliding temporal windows are used. Full-resolution windows require two economy SVDs per iteration and can take several minutes on a CPU.

## Implementation guide

| File | Role |
| --- | --- |
| `RHPS_4DTR.m` | Algorithm 1, one fixed-parameter forward pass |
| `rhps_parameters.m` | Frozen parameters shared by the three stages |
| `private/replica_grid.m`, `private/replicas.m` | Boundary-aligned overlapping blocks, extraction and coverage-normalized averaging |
| `private/tr_background.m` | Stage I, two cyclic unfoldings and 33 updates (Eqs. 44–53) |
| `private/rh_correction.m` | Stage II, directional reference and closed-form mean/deviation correction (Eq. 56) |
| `private/ps_recovery.m` | Stage III, soft thresholding, pairwise energy, agreement and frame-adaptive gating |

Each window uses 35 x 35 blocks with stride 17. The tensor axes are within-block row, within-block column, time and spatial block index. The sparsity weight is computed from both unfolding dimensions. The background solver preserves the multiplier-first noise update and arithmetic order used in the experiments. RH operates on the observation minus the final background. Each physical pixel defines one hyperedge. Extraction and averaging implement its projection without building a dense matrix.

For the selected mean correction weight 0.8, RH retains 1/9 of each original deviation. PS excludes self-products for multiple replicas and uses the second raw moment for a singleton. The agreement exponent is one. The linear gate opens at 75% of the energy threshold and saturates at the threshold.

Equation (43) describes the final offline comparison of ten parameter settings. The inference code uses the selected setting. Parameter search, metric evaluation, baselines and intermediate research variants are outside this package.

## Paper data and protocol

The 15 example frames from Hui et al. are distributed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). See [image credits and source](example/sequence1/ATTRIBUTION.md). This license applies to the example images only. To reproduce the paper inputs, use the sequence ordering of the [TensorISTD benchmark](https://doi.org/10.1109/TGRS.2026.3651631). Sequences 1–9 are from [Hui et al.](https://doi.org/10.11922/csdata.2019.0074.zh) and sequences 10–12 follow [Huang et al.](https://doi.org/10.1109/LGRS.2019.2912989). Obtain data from the respective providers under their access terms.

Use frames 1–45 of sequence 10 and 1–90 of each other sequence (69 windows, 1,035 frames). Sequence 1 was used for parameter selection. Main comparisons average sequences 2–12 equally. Binary masks and annotations are unnecessary for inference. Check the evaluation protocol in Section 5.1 before computing scores.

## Attribution

Stage I follows F. Wu et al., [Infrared Small Target Detection Using Spatiotemporal 4-D Tensor Train and Ring Unfolding](https://doi.org/10.1109/TGRS.2023.3288024), IEEE TGRS, 2023. The [upstream implementation](https://github.com/fengyiwu98/4D_ISTD) is acknowledged in `LICENSE-4D_ISTD.txt`. That notice covers the upstream material.

## Citation

If you use RHPS-4DTR in your research, please cite the following manuscript:

> Chengmao Wu and Haoliang Han. “RHPS-4DTR: Infrared Small Target Detection with a Replica Hypergraph and Pairwise Support.” Unpublished manuscript, 2026.

This citation is requested as an academic courtesy.

## License

Copyright (c) 2026 Haoliang Han. The [RHPS-4DTR Academic Research License](LICENSE) permits noncommercial academic research, teaching, reproduction, modification and sharing under its terms. You may publish research findings. **Commercial use of the covered software requires prior written permission from Haoliang Han.**

Please retain the license and copyright notices when sharing code and identify material changes. The software is provided without warranty. See the license for the disclaimer and limits of liability.

The upstream 4D_ISTD material retains its [original MIT notice](LICENSE-4D_ISTD.txt). The 15 example images are licensed separately under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). See the [dataset attribution](example/sequence1/ATTRIBUTION.md).
