# MicroFace V2: a calibrated workflow for microglial morphology across datasets

MicroFace V2 quantifies microglial morphology at single-cell scale from Iba1
immunofluorescence, and is built to do it across images acquired in different
sessions, on different tissue, at different exposures, so that the resulting
feature tables can be integrated rather than only compared within one
experiment.

That is the whole difference from [MicroFace V1](https://github.com/VatsJari/MicroFace).
V1 established that soma and arbor should be segmented as separate objects and
that the resulting feature space resolves morphological states. It did so
within a single, uniformly acquired dataset. V2 keeps that segmentation logic
and adds the two things needed to leave one dataset: an explicit image
calibration stage in front of the segmentation, and an analysis layer that
knows which features survive a change of acquisition and which do not.

The workflow is three stages, each in its own repository.

| Stage | Module | What it does | Repository |
|---|---|---|---|
| **1** | **MAGICAL**<br><sub>Macro Automated General Image CALibration</sub> | Image pre-processing. Batch calibration in Fiji that harmonises intensity and geometry before anything is segmented. | **[VatsJari/MagiCAL](https://github.com/VatsJari/MagiCAL)** |
| **2** | **Skeleton Pipeline**<br><sub>updated for V2</sub> | Segmentation. CellProfiler resolves soma and arbor as separate objects, skeletonises, extracts features, and a supervised classifier removes false-positive soma. | **this repository** &rarr; [1_Toolbox](1_Toolbox/) |
| **3** | **MicroFaceR** | Downstream morphometric analysis. R package for ingestion, QC, dimensionality reduction, clustering and morphological enrichment. | **[VatsJari/MicroFaceR](https://github.com/VatsJari/MicroFaceR)** |

Related: **[VatsJari/MicroFace](https://github.com/VatsJari/MicroFace)**, the V1
toolbox and the version the published results were produced with.

Run them in that order. Stage 2 expects MAGICAL output, and stage 3 expects the
tables stage 2 writes.

---

## Start here: which folder do you want?

| Folder | For | What it is |
|---|---|---|
| **[1_Toolbox](1_Toolbox/)** | "I want to run MicroFace V2 on my own images" | The CellProfiler pipeline and the soma classifier, with no example data. Points out to MAGICAL and MicroFaceR for the stages either side of it. |
| **[2_Tutorial](2_Tutorial/)** | "Teach me how to use it, end to end" | A guided walkthrough from raw image to clustered single-cell data. Start here if you are new. |

If you are not sure, go to **[2_Tutorial](2_Tutorial/)**.

---

## Why calibration comes first

Microglial morphometry is unusually exposed to acquisition differences, because
almost every feature is derived from a thresholded mask rather than measured
directly. A change in exposure moves the threshold, the threshold moves the
mask boundary, and the mask boundary moves perimeter, solidity, form factor and
skeleton length together. Two sections of the same tissue imaged a month apart
can therefore produce a difference in apparent ramification that has no
biological source at all.

MAGICAL addresses this before segmentation rather than after it. Correcting
unwanted variation downstream means correcting a feature that has already been
distorted non-linearly by a threshold; correcting the image means the threshold
itself behaves consistently in the first place. The six macros are documented
in the [MagiCAL repository](https://github.com/VatsJari/MagiCAL):

| Macro | Purpose | Output suffix |
|---|---|---|
| `zSqueese.ijm` | Per-slice background subtraction and Z projection of stacks | `_zSqueeze.tif` |
| `EdgiCut.ijm` | Detects the tissue boundary and clears everything outside it | `_EdgiCut.tif` |
| `BagSubV2.ijm` | Contrast, rolling ball, unsharp mask, CLAHE, global normalisation, 16-bit | `_BagSub_V2.tif` |
| `MagicVJ.ijm` | As BagSubV2, with a selectable background model and 8-bit output | `_MagicVJ.tif` |
| `FilterSub.ijm` | Generic original-minus-filtered background removal | `_FilteredSubtracted.tif` |
| `ClusCrop.ijm` | Crops cells by coordinate and cluster label from a CSV | folder per cluster |

The V2 CellProfiler pipeline consumes two of these outputs at once, and which
file feeds which image name is load-bearing. See
[1_Toolbox](1_Toolbox/).

**What calibration does not fix: pixel size.** Every geometric feature leaves
CellProfiler in pixels. Images acquired at different objectives or binning are
therefore not comparable until those features are converted to physical units,
and MAGICAL does nothing about it. This is handled in stage 3, where a scale
bar in µm per pixel is supplied per dataset at import. It is the single most
common way to produce a morphology atlas that is really a magnification atlas.

---

## Not every feature survives a change of dataset

The reason V2 can integrate across acquisitions is not that calibration makes
every measurement comparable. It does not. It is that the features are sorted
by how exposed they are to acquisition, and the integration is anchored on the
robust ones.

| Tier | Features | Behaviour across batches |
|---|---|---|
| **Tier 1** | Geometry and topology: AreaShape, Zernike, Hu moments, skeleton | Intensity-independent at the point of measurement, but they inherit whatever the segmentation threshold did, so they are robust rather than immune |
| **Tier 2** | Internally normalised intensity: Haralick texture per object, radial distribution ratios (FracAtD, MeanFrac, RadialCV) | Robust to a linear change in exposure, because each measure is normalised within the object |
| **Tier 3** | Absolute intensity: mean, integrated, maximum | Genuinely confounded with acquisition. Use as quality control or as a covariate, not as a phenotype |

Anchor any cross-dataset claim on Tier 1 and Tier 2. A cluster that separates
on Tier 3 features is, until proven otherwise, a separation of imaging
sessions.

One further caveat, specific to this pipeline and worth knowing before you
plan an experiment. At around 1 µm per pixel a microglial process is one to two
pixels wide, which is at the limit of what can be skeletonised reliably. Arbor
reconstruction was tested against alternatives at that resolution and the
skeleton remained resolution-bound, so **skeleton length is treated here as a
rough proxy rather than a primary readout**. The ramified-versus-amoeboid
signal is carried instead by whole-cell shape, in particular solidity, form
factor and extent, which co-vary with size in the expected direction (large
cells concave and ramified, small cells compact and amoeboid). If your pixel
size is substantially finer than 1 µm, the skeleton becomes more usable and
this caution relaxes.

---

## Requirements

| Stage | Needs |
|---|---|
| 1. MAGICAL | [Fiji](https://fiji.sc/), ImageJ 1.53 or later. No extra installation; CLAHE ships with Fiji |
| 2. Pipeline | [CellProfiler](https://cellprofiler.org/) 4.2.x, and CellProfiler Analyst for the soma classifier |
| 3. MicroFaceR | R 4.0 or later. Memory scales with cell count; allow about 8 GB for datasets in the 10⁵-cell range |

---

## Relationship to MicroFace V1

V1 remains the reference for the method and is the version the published
results were produced with. Use it if you are reproducing the iScience paper or
working within a single uniformly acquired dataset, where the calibration stage
buys you little.

Use V2 if you are combining imaging sessions, tissue types or models, which is
what the tiering and the calibration stage exist for.

The two are not interchangeable and will not give identical numbers on the same
images. V2 changes the segmentation parameters, the soma filtering step and the
feature set.

---

## Citation

There is no V2 manuscript yet. Please cite the method paper:

> Jariwala, V.D., Ponnamma, S., Ravi, V.M., Beck, J., Hofmann, U.G., and
> Joseph, K. (2026). MicroFace maps microglial morphology remodeling, revealing
> spatial zones and bifurcated trajectories during brain microinjury recovery.
> *iScience* **29**, 116485.
> https://doi.org/10.1016/j.isci.2026.116485

---

## Contact

vatsjari@gmail.com

For problems with the code, please open an issue on the repository for the
stage concerned, rather than emailing, so the answer is visible to other users.
