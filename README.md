# GPU-QES-GMD v1.0.1：GPU-Accelerated QES-Turb and QES-Plume in QES v2.1.0

This repository contains the GPU-enabled QES source code, openly distributable model test cases, and post-processing utilities associated with the manuscript:

**GPU-Accelerated QES-Turb and QES-Plume in QES v2.1.0 for Rapid High-Resolution Atmospheric Dispersion Modeling in Complex Nuclear Power Plant Environments**

The repository accompanies the submission to *Geoscientific Model Development (GMD)*. See Sections 8.1 and 12 for the distinction between the development repository and the frozen software archive.

## 1. Overview

Quick Environmental Simulation (QES) is a fast-response atmospheric modeling framework for wind-field, turbulence, and pollutant-dispersion simulations in complex terrain and built environments.

The computational chain considered in this study consists of:

- **QES-Winds**: generation of the three-dimensional mean wind field;
- **QES-Turb**: calculation of turbulence quantities required by the dispersion model;
- **QES-Plume**: Lagrangian stochastic particle transport, concentration sampling, and deposition calculations.

This release is based on **QES v2.1.0** and contains the GPU developments described in the accompanying manuscript. The principal developments are:

1. GPU acceleration of the QES-Turb wall-below local mixing-length calculation using a target-cell parallel strategy;
2. GPU acceleration of QES-Plume particle calculations, including particle advection, concentration statistics, and deposition accumulation;
3. GPU-oriented particle-data organization and reduced CPU-GPU data-transfer and synchronization overhead.

The original physical formulations of QES are retained. The public repository provides the GPU-enabled source implementation together with openly distributable QES test cases that can be used to compile and execute representative model workflows.

## 2. Repository structure

```text
QES-GPU-GMD-release/
├── README.md
├── BUILD_ENVIRONMENT.txt
├── LICENSE
├── MODIFIED_FILES.txt
└── code/
    ├── CMakeLists.txt
    ├── docs/
    ├── qes/
    ├── qesWinds/
    ├── qesPlume/
    ├── src/
    └── testCases/
        └── EPA_7x11array/
            └── MATLAB/
                ├── example_plot_qes_plume_public.m
                ├── plot_qes_plume_public.m
                ├── run_plume_statistics.m
                ├── Statistical_Analysis_add_metrics.m
                ├── tq_conc.m
                ├── getBoundariesAndIndex.m
                └── readNetCDF.m
```

Only the main directories and manuscript-related MATLAB files are shown; other existing test cases and auxiliary scripts are retained.

### Main contents

- `code/` — QES v2.1.0 source code used in this study.
- `code/src/winds/` — QES-Winds and QES-Turb source files, including the GPU implementation of the wall-below local mixing-length calculation.
- `code/src/plume/` — QES-Plume source files, including the GPU particle calculations.
- `code/testCases/` — openly distributable QES model test cases.
- `code/testCases/EPA_7x11array/` — representative public building-array case used to check execution of both the QES-Turb wall-below GPU path and the QES-Plume GPU particle path.
- `code/testCases/EPA_7x11array/MATLAB/` — MATLAB post-processing utilities for plume concentration visualization, concentration extraction at measurement locations, and statistical evaluation using FAC2, FAC5, FAC10, MG, and VG.
- `BUILD_ENVIRONMENT.txt` — reference software and hardware environment used for the archived build.
- `MODIFIED_FILES.txt` — summary of source files modified for the GPU developments in this study.
- `LICENSE` — software license for this archived release.

Generated build products and model outputs are not part of the frozen source archive.

## 3. Reference computational environment

The principal GPU implementation and performance evaluation reported in the manuscript used the following reference platform:

- Operating system: Ubuntu 20.04.6 LTS
- CPU: Intel Xeon E5-2680 v4
- Memory: approximately 62 GiB
- GPU: NVIDIA GeForce RTX 3090, 24 GB
- CUDA Toolkit: 12.4
- GCC: 8.4
- CMake: 3.28.6
- OpenMP: 4.5
- Boost: 1.77
- NetCDF4 / NetCDF-C++4
- GDAL
- libpng

Additional hardware evaluation reported in the manuscript was performed on an NVIDIA GeForce RTX 4090 platform.

For the archived reference environment, see:

```text
BUILD_ENVIRONMENT.txt
```

## 4. Software requirements

A Linux environment is recommended.

The GPU-enabled build requires:

- CUDA-capable NVIDIA GPU
- NVIDIA CUDA Toolkit
- C and C++ compilers compatible with the installed CUDA Toolkit
- CMake 3.18 or newer
- Boost
- NetCDF and NetCDF-C++4
- GDAL
- libpng
- OpenMP support

The archived source identifies the model as:

```text
QES v2.0.2
```

OptiX is not required for the GPU developments evaluated in this study. CMake may report that OptiX is unavailable; this does not prevent the CUDA-enabled QES-Turb and QES-Plume implementations in this release from being built.

MATLAB R2019a or later is required for the statistical analysis driver (`readmatrix` is used). MATLAB with NetCDF support is required for the NetCDF-based visualization and preprocessing utilities. MATLAB is not required to compile or execute the QES model itself.

## 5. Clean build

The source should be compiled using an **out-of-source build**.

From the repository root:

```bash
cmake -S code -B build \
  -DCMAKE_BUILD_TYPE=Release \
  -DHAS_CUDA_SUPPORT=ON
```

Compile with:

```bash
cmake --build build -j4
```

The number of parallel build jobs may be changed for the local machine.

A successful build generates:

```text
build/qes/qes
build/qesWinds/qesWinds
build/qesPlume/qesPlume
```

The original archived source was successfully configured and compiled from a clean build directory with CUDA support enabled.

### Important

Do not reuse `CMakeCache.txt`, `CMakeFiles/`, `Makefile`, or other generated build files from another machine or source-tree location. Generated CMake files may contain machine-specific absolute paths.

## 6. Representative public GPU test case: EPA 7×11 building array

The public EPA 7×11 building-array case is retained under:

```text
code/testCases/EPA_7x11array/
```

It contains a regular building-array geometry, QES-Winds/QES-Turb input, QES-Plume input, and MATLAB post-processing utilities.

For GPU functional verification, the QES-Turb local mixing-length method is set to the serial local-mixing formulation so that the GPU wall-below implementation is exercised.

The case is intended as a **functional GPU verification case**. It is not intended to reproduce the full site-specific benchmark configuration or the exact performance values reported in the manuscript.

### 6.1 QES-Winds and QES-Turb

From the EPA input directory:

```bash
cd code/testCases/EPA_7x11array/QES-files
```

Run:

```bash
../../../../build/qesWinds/qesWinds \
  -q EPA_7x11array_Winds.xml \
  -s 2 \
  -w \
  -t \
  -o ../QES-data/EPA_GPU
```

The principal generated files are:

```text
EPA_GPU_windsOut.nc
EPA_GPU_windsWk.nc
EPA_GPU_turbOut.nc
```

A successful run should report CUDA support and execution of the wall-below GPU calculation. A representative diagnostic is:

```text
GPU work cells with wall below: DONE on GPU
```

### 6.2 QES-Plume GPU smoke test

A short Plume configuration can be used to verify the GPU particle path without running the full EPA simulation.

Run from the same input directory:

```bash
../../../../build/qesPlume/qesPlume \
  -q EPA_7x11array_Plume_smoke.xml \
  -w ../QES-data/EPA_GPU_windsWk.nc \
  -t ../QES-data/EPA_GPU_turbOut.nc \
  -o ../QES-data/EPA_GPU_smoke
```

A successful run should report the selected CUDA device and GPU particle timing diagnostics, for example:

```text
[GPU STAGE1-PERF] Using GPU: ...
[QES-Plume PERF] GPU/CPU timing breakdown
```

The smoke test verifies successful execution of the GPU particle-advection path. It is not a performance benchmark.

### 6.3 Optional convenience script

If `run_gpu_smoke.sh` is retained in the EPA test-case directory, the two stages can be run sequentially from the repository root with:

```bash
./code/testCases/EPA_7x11array/run_gpu_smoke.sh
```

The script checks for the expected QES-Turb and QES-Plume GPU diagnostics and exits with an error if either GPU path is not detected.

## 7. Numerical consistency

### 7.1 QES-Turb

The GPU implementation reformulates the wall-below local mixing-length calculation as a target-cell parallel operation while retaining the original physical calculation.

For the manuscript cases, the local mixing-length results from CPU and GPU implementations are identical. Downstream turbulence variables exhibit only negligible floating-point-level differences.

### 7.2 QES-Plume

QES-Plume is a stochastic Lagrangian particle model.

The CPU and GPU implementations use different random-number generation strategies. Consequently, CPU and GPU particle trajectories represent different stochastic realizations and are not expected to match particle by particle.

CPU-GPU consistency should therefore be evaluated statistically using concentration fields and statistical metrics, as described in the accompanying manuscript. The concentration evaluation procedure compares predicted concentrations with corresponding observed concentrations; see Section 9.2.

## 8. Manuscript benchmark configuration and reported performance

The principal high-resolution benchmark described in the manuscript includes:

- horizontal domain: 3 km × 3 km;
- computational grid: 600 × 600 × 96;
- total number of grid cells: 34,560,000;
- main large-particle case: 720,000 released particles;
- primary GPU platform: NVIDIA GeForce RTX 3090.

The principal performance results reported in the manuscript include:

- QES-Turb wall-below calculation: approximately 634 s on CPU and approximately 7.3 s on the RTX 3090 GPU, corresponding to an acceleration factor of about 87;
- QES-Plume particle advection for 720,000 particles: approximately 1045 s on CPU and approximately 21 s on the RTX 3090 GPU, corresponding to an acceleration factor of approximately 50;
- additional RTX 4090 evaluation: the complete reported QES workflow can be completed within approximately one minute.

These timings are hardware dependent and are reported here only as manuscript benchmark results. The public EPA functional test is not intended to reproduce these exact values.

### 8.1 Software-version provenance

Two different version identifiers are used in this work:

- **QES v2.1.0 (upstream release):** The GPU implementation developed in this study is based on the official QES v2.1.0 release (https://github.com/UtahEFD/QES-Public/releases/tag/v2.1.0), corresponding to upstream commit `f4727bc`.

- **QES v2.0.2 (internal version identifier):** The official QES v2.1.0 release retains `PROJECT(QES VERSION 2.0.2)` in its original `CMakeLists.txt`. Consequently, the compiled applications report `v2.0.2`. This internal version identifier has been retained without modification.
- **QES-GPU-GMD-release v1.0.0 (authors' software-release identifier):** This identifies the first archival release of the paper-specific GPU implementation, rather than an upstream QES release. The original archive is available at https://doi.org/10.5281/zenodo.22043607.

The paper-specific release extends the baseline source with GPU implementations for QES-Turb wall-below mixing-length computation and QES-Plume particle transport, concentration sampling, and deposition accumulation. General GPU programming constructs are established techniques; the contribution is their QES-specific implementation and evaluation. Existing GPU functions in other QES versions are not claimed as original developments in this release.

- **QES-GPU-GMD-release v1.0.1 (revised software release):** This version includes the updated code and post-processing scripts accompanying the revised manuscript. Its version-specific archive is identified by https://doi.org/10.5281/zenodo.25036392.

## 9. Typical model outputs

Depending on the selected workflow and configuration, QES generates NetCDF files such as:

```text
windsOut.nc
windsWk.nc
turbOut.nc
plumeOut.nc
```

The exact filename prefix is controlled by the execution command.

### 9.1 Plume concentration visualization

The public MATLAB visualization utilities are located in:

```text
code/testCases/EPA_7x11array/MATLAB/
```

- `example_plot_qes_plume_public.m` — example script for plume visualization.
- `plot_qes_plume_public.m` — extraction and visualization of a horizontal plume concentration layer.
- `readNetCDF.m` — NetCDF data-reading utility.

After generating the QES-Winds and QES-Plume NetCDF outputs, open MATLAB, set the current folder to the MATLAB directory shown above, and specify the input file paths and vertical layer in `example_plot_qes_plume_public.m` before running it.

Alternatively, for the EPA outputs in Sections 6.1–6.2, call:

```matlab
windsFile = '../QES-data/EPA_GPU_windsOut.nc';
plumeFile = '../QES-data/EPA_GPU_smoke_plumeOut.nc';
plotLayer = 1;
drawTerrain = true;
plot_qes_plume_public(windsFile, plumeFile, plotLayer, drawTerrain);
```

Select an available layer containing positive concentrations and adjust the filenames if the output prefix differs. The function extracts the final available output time (or uses the supplied three-dimensional field), excludes non-positive and non-finite concentrations for plotting, and displays the natural logarithm of the concentration with the original color palette and automatic color limits.

The public plotting utility does not include site-specific building outlines, measurement locations, or confidential coordinates. It plots the raw model concentration by default; source normalization and the fixed color limits used for manuscript figures require separate preprocessing or plotting adjustments. It therefore provides a reusable visualization method rather than an exact reproduction of the site-specific figures.

### 9.2 Statistical analysis of plume concentrations

The concentration evaluation utilities are located in the same MATLAB directory:

| File | Description |
|---|---|
| `run_plume_statistics.m` | Main function for concentration matching and statistical evaluation. |
| `Statistical_Analysis_add_metrics.m` | Calculation of FAC2, FAC5, FAC10, MG, VG, and additional statistical outputs. |
| `tq_conc.m` | Extraction of simulated concentrations at measurement locations using neighboring grid cells. |
| `getBoundariesAndIndex.m` | Conversion of measurement coordinates into grid indices. |
| `readNetCDF.m` | Reading of QES NetCDF output files for preprocessing. |

#### Input data

The statistics driver requires:

- A preprocessed, real, two-dimensional simulated concentration matrix stored in a MAT file, with rows corresponding to y and columns corresponding to x.
- A numeric observation text or CSV file with exactly three columns, `[x, y, observed concentration]`.
- The grid spacing `[dx, dy]` (or `[dx, dy, dz]`, with only the first two components used) and a nonnegative prediction filtering threshold.

Predicted and observed concentrations must have consistent units. Measurement coordinates must be in the local computational grid frame with the zero offset used by `tq_conc.m`. Provide observations within the grid's valid extent; the original matching procedure clamps indices to the available grid boundaries.

The input data files are user-supplied and are not included with the manuscript-specific analysis utilities.

#### Concentration preprocessing

The statistics driver reads an existing MAT concentration field. It does not normalize the NetCDF concentration or select the vertical layer automatically. For a constant-rate release with source-normalized concentrations, the following example illustrates how to prepare a field using the original preprocessing operations:

```matlab
% Example parameters only; replace with values for the intended simulation.
plumeFile = '../QES-data/EPA_GPU_smoke_plumeOut.nc';
M = 1;              % Total released mass, in the model mass unit
tRelease = 1;       % Release duration (s)
plotLayer = 1;      % Select an available vertical concentration layer

[data, ~] = readNetCDF(plumeFile);
sourceRate = M / tRelease;
concall = data.conc / sourceRate;

if ndims(concall) == 4
    conc = permute(concall(:,:,:,end), [2, 1, 3]);
elseif ndims(concall) == 3
    conc = permute(concall, [2, 1, 3]);
else
    error('Unexpected concentration-array dimensions.');
end
conc_data = conc(:,:,plotLayer);
save('concentration.mat', 'conc_data');
```

Use the actual total released mass `M`, release duration `tRelease`, vertical layer and output time for the intended analysis; the illustrative parameter values above are not EPA or manuscript benchmark settings. For a concentration field already expressed in the required units, do not normalize it again. When `M` is in grams and the raw concentration is in g/m^3, normalization by a mass release rate in g/s produces a concentration in s/m^3.

The example preserves the zero and NaN values in the selected field. The original plotting workflow may convert zero concentrations to NaN for display. For exact reproduction of a specific statistical analysis, retain the same preprocessing and zero/NaN treatment as in the MAT field originally supplied to the statistics driver. Do not use the logarithm of the concentration as input to the evaluation metrics.

#### Running the statistical analysis

With the required MATLAB files on the MATLAB search path, provide compatible data and run:

```matlab
[stats, Cp, Co] = run_plume_statistics( ...
    'observations.txt', ...
    'concentration.mat', ...
    'conc_data', ...
    [5 5 5], ...
    8e-8);

% Manuscript concentration evaluation metrics
disp(stats(:, {'FAC2', 'FAC5', 'FAC10', 'MG', 'VG'}));
```

The default concentration variable is `conc_data`, the default grid spacing is `[5 5 5]`, and the default prediction threshold is `8e-8`. These are inherited from the original analysis driver; adjust them to suit other cases and concentration units.

The original matching and filtering procedure is retained: observations with positive y coordinates and positive observed concentrations are selected, simulated concentrations are extracted using up to 2×2 neighboring grid cells with the original zero-value handling, and predictions above the specified threshold are retained for metric calculations. The FAC denominators are the retained paired sample count, not the total number of original measurement locations.

The returned `stats` table contains one full-domain row. `Cp` and `Co` are the paired concentration vectors before prediction-threshold filtering. The five concentration evaluation metrics (FAC2, FAC5, FAC10, MG and VG) correspond to Table 6 of the accompanying manuscript. For Pearson correlation, use the `PCC` column; `R_legacy` is retained for compatibility with the original routine and is not used in the manuscript.

The EPA functional test does not supply the restricted reference observations needed to reproduce Table 6. Exact manuscript-specific results require the original authorized simulation and measurement data and the same preprocessing, matching, and filtering parameters. The revised scripts should be verified against those data before claiming exact numerical reproducibility.

## 10. Cleaning generated files

The `build/` directory and generated test-case outputs should not be included in the frozen source archive.

After local verification:

```bash
rm -rf build
rm -f code/testCases/EPA_7x11array/QES-data/*.nc
rm -f code/testCases/EPA_7x11array/QES-data/*.log
```

The EPA input XML files, shapefile geometry, run script, and post-processing utilities should remain. Keep restricted inputs, observations, MAT files, derived data and verification outputs containing restricted information outside the public repository. Do not commit these files.

## 11. License

This archived QES release is distributed under the **GNU General Public License, version 3 (GPL-3.0)**.

See:

```text
LICENSE
```

Original copyright and license notices retained in individual QES source files remain applicable.

## 12. Code and data availability

**Public software archive and development repository:**

- Original frozen release (v1.0.0): https://doi.org/10.5281/zenodo.22043607
- Revised frozen release (v1.0.1): https://doi.org/10.5281/zenodo.25036392
- Development repository: https://github.com/Th4M0narch/QES-GPU-GMD-release

The revised repository includes the GPU-enabled source code, openly distributable test cases, functional verification utilities, MATLAB plume visualization scripts, and the concentration statistical analysis scripts described in Section 9.2. The original frozen v1.0.0 archive predates the newly added statistical analysis scripts. The revised software release is identified by the version-specific Zenodo DOI https://doi.org/10.5281/zenodo.25036392.

**Restricted site-specific inputs and reference data:**

Detailed site-specific information associated with the nuclear facility, including topography, building geometries, measurement locations, and original reference concentration data, cannot be made publicly available due to security and data-use restrictions. These data must not be committed to the public repository or deposited in a public archive. Any confidential review access must be authorized by the data owners and coordinated through the editorial office. The availability of such access should not be claimed before authorization and arrangements are confirmed.

The public EPA 7×11 building-array case is a functional test and is not a substitute for the restricted manuscript benchmark. The visualization and statistical analysis scripts enable reuse of the post-processing methods with compatible data, but exact reproduction of the manuscript-specific numerical results requires authorized access to the corresponding original data and analysis settings.

## 13. Citation

If this software release is used, please cite both the accompanying manuscript and the archived software release corresponding to the version used.

### Manuscript

**GPU-Accelerated QES-Turb and QES-Plume in QES v2.1.0 for Rapid High-Resolution Atmospheric Dispersion Modeling in Complex Nuclear Power Plant Environments.**

*Geoscientific Model Development*, submitted.

### Software archive

Li, X., Liu, Q., Wang, Z., and Fang, S.: QES-GPU-GMD-release v1.0.0, Zenodo [code], https://doi.org/10.5281/zenodo.22043607, 2026.

**Revised software release:**

Li, X., Liu, Q., Wang, Z., and Fang, S.: QES-GPU-GMD-release v1.0.1, Zenodo [code], https://doi.org/10.5281/zenodo.25036392, 2026.

## 14. Contact

For questions related to the GPU developments and the archived release, please contact the corresponding author listed in the accompanying manuscript.

---

## Final archive checklist

Before uploading the revised frozen release:

1. Confirm that the source contains no machine-specific hard-coded absolute paths.
2. Confirm that `README.md`, `BUILD_ENVIRONMENT.txt`, `LICENSE`, and `MODIFIED_FILES.txt` are present.
3. Confirm that a clean out-of-source CUDA-enabled build succeeds.
4. Confirm that the EPA QES-Turb test reports execution of the GPU wall-below path.
5. Confirm that the EPA Plume smoke test reports execution of the GPU particle path.
6. Verify that the timing and analysis scripts supporting the reported results are included, including the QES-Turb CPU-GPU numerical consistency analysis and QES-Plume concentration statistics.
7. Verify that the MATLAB visualization and statistical analysis scripts execute with compatible input data, and compare the manuscript metrics with the original authorized data.
8. Remove generated `build/` files before archiving.
9. Remove generated NetCDF outputs and log files from `code/testCases/EPA_7x11array/QES-data/`.
10. Confirm that no restricted site-specific inputs, outputs, coordinates, paths, observations, or metadata are present in the archive.
11. Confirm authorized confidential review access arrangements with the data owners and editorial office, or report any unresolved restriction to the editor.
12. Check the final archive size and file list.
13. Create a revised frozen Zenodo record for the updated software and scripts.
14. Insert the new version-specific Zenodo DOI into this README and the manuscript's Code and data availability and citation sections.
