# 2_Tutorial

An end-to-end walkthrough of MicroFace V2, from a raw Iba1 TIFF to clustered
single-cell morphology mapped back into the tissue.

It is written to be followed in order and to explain **why** each step is
there, not only which button to press, because almost every failure in
morphometric analysis is a parameter chosen without understanding what it does.

---

## The three stages

| Step | Module | What you do | Where the instructions are |
|---|---|---|---|
| **1** | **MAGICAL** | Image pre-processing | **[VatsJari/MagiCAL](https://github.com/VatsJari/MagiCAL)** |
| **2** | **Skeleton Pipeline** | Segment and extract features | **[../1_Toolbox](../1_Toolbox/)** |
| **3** | **MicroFaceR** | Downstream morphometric analysis | **[MicroFaceR tutorial](https://github.com/VatsJari/MicroFaceR/tree/main/tutorial)** |

**Stage 3 is the part most people came for, and it is the part you can run
today without any images at all.** The MicroFaceR tutorial ships a worked
example dataset, so you can see the whole analysis, from import through
clustering to spatial mapping, before committing an imaging dataset to the
pipeline. It takes about a minute to run. If you are evaluating whether this
workflow suits your question, start there and come back.

---

## Step 1: calibrate

Run the MAGICAL macros on your raw images. Which ones you need depends on what
you acquired:

| If your input is | Run |
|---|---|
| A Z stack | `zSqueese` first, to get a projection |
| A section with tissue-free background | `EdgiCut`, to clear everything outside the tissue boundary |
| Any image, to produce the pipeline's two inputs | `MagicVJ` **and** `BagSubV2` |

The last row is the one that is easy to miss. The V2 CellProfiler pipeline
consumes **both** a `*_MagicVJ.tif` and a `*_BagSub_V2.tif` per field, one for
soma detection and one for the arbor branch. Produce both, into two folders,
with every field present in each.

Record the macro parameters you used. They are part of the method, and a
calibration you cannot describe is a calibration you cannot repeat on the next
batch, which defeats the purpose of having one.

## Step 2: segment

Follow [../1_Toolbox](../1_Toolbox/). Run one representative field first and
look at the overlays before committing to a full run.

Set the soma diameter range for your pixel size before anything else. It is in
pixels, and it is the parameter most likely to be silently wrong.

## Step 3: analyse

Install MicroFaceR and work through its tutorial:

```r
if (!require("devtools")) install.packages("devtools")
devtools::install_github("VatsJari/MicroFaceR")
library(MicroFaceR)
QuickLoad()
```

Then point the importer at your own tables, supplying your pixel size:

```r
micro <- ProcessCellprofilerData(
  soma_file = "path/to/YourPrefix_Soma_Iba.txt",
  cell_file = "path/to/YourPrefix_Cell_Iba.txt",
  scale_bar = 0.454      # µm per pixel, YOUR value
)
```

`scale_bar` converts lengths and areas to physical units at import. There is no
later step that rescales, so supplying it at import or not at all is the only
safe choice. Getting this wrong is the standard way to produce a cross-dataset
atlas that is really sorting cells by objective.

The MicroFaceR tutorial covers the rest: quality control, PCA, UMAP, choosing a
cluster number honestly, clustering, feature enrichment per cluster, and
mapping the resulting morphotypes back into tissue coordinates.

---

## Before you trust a result

Three checks, in the order they are worth doing:

1. **Look at the overlays.** Bad masks produce plausible summary statistics.
2. **Check what your clusters separate on.** If the enriched features are
   Tier 3 absolute intensity, you have probably clustered imaging sessions. See
   [../README.md](../README.md).
3. **Check that morphotypes are spatially coherent.** Spatial arrangement is
   not part of the feature matrix, so recovering an organised spatial pattern
   is independent evidence that a clustering means something. Scattered
   morphotypes in tissue with a real lesion gradient suggest otherwise.

---

## Example data

The MicroFaceR tutorial ships its own small simulated dataset, sufficient to
run every analysis function end to end.

Imaging data for the imaging stages is not hosted in this repository. For the
V1 tutorial dataset, which is real Iba1 microscopy and exercises the same
segmentation logic, see the
[Zenodo deposit](https://doi.org/10.5281/zenodo.24278540) linked from the
[MicroFace V1 repository](https://github.com/VatsJari/MicroFace).
