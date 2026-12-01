# 1_Toolbox

Stage 2 of the workflow, as the files you can drop into your own project. No
example data, no figure code. If you want to be walked through the whole
pipeline on a worked example first, go to **[../2_Tutorial](../2_Tutorial/)**.

```
1_Toolbox/
├── CellProfiler/        segmentation, skeletonisation, feature extraction
└── NN_Classifier/       supervised removal of false-positive soma
```

Stages 1 and 3 live in their own repositories and are not duplicated here:

| Stage | Module | Repository |
|---|---|---|
| **1** | MAGICAL, image pre-processing | **[VatsJari/MagiCAL](https://github.com/VatsJari/MagiCAL)** |
| **3** | MicroFaceR, downstream morphometric analysis | **[VatsJari/MicroFaceR](https://github.com/VatsJari/MicroFaceR)** |

---

## What the pipeline expects as input

This is the part most likely to go wrong on a first run, because the pipeline
consumes **two MAGICAL outputs per field at the same time**, and they are not
interchangeable.

| CellProfiler image name | Comes from | Used for |
|---|---|---|
| `Soma_Iba` | the `MagicVJ` output (`*_MagicVJ.tif`) | soma detection, and any measurement that should be robust across batches |
| `OG_Iba` | the background-subtracted output (`*_BagSub_V2.tif`) | the arbor branch, and intensity-family measurements |

`NamesAndTypes` pairs them **by order**, not by matching metadata. Both folders
must therefore contain the same fields, in the same sort order, with no gaps.
A single missing or extra file shifts the pairing from that point on and every
subsequent cell is built from two different images. Nothing in the output
announces this. Check the image count in `Image.txt` against the number of
fields you expect before analysing anything.

If you would rather not rely on sort order, switch `NamesAndTypes` to match on
extracted metadata and enable a `Metadata` module. That is the more robust
configuration and is worth doing for any dataset you will revisit.

---

## How it segments

Soma and arbor are resolved as separate objects and paired afterwards, as in
V1, but the parameters and the secondary method differ.

```
MagicVJ image (Soma_Iba)
    |  EnhanceOrSuppressFeatures, MedianFilter window 1
    |  IdentifyPrimaryObjects, adaptive Minimum Cross-Entropy, three-class,
    |  middle class assigned to FOREGROUND
Soma_Iba          soma objects
    |  IdentifySecondaryObjects, Propagation
Cell_Iba          whole-cell objects, paired 1:1 by Parent_Soma_Iba
    |  binary, MorphologicalSkeleton, MeasureObjectSkeleton seeded on soma
skeleton topology per cell
```

The soma and cell tables come out at exactly one row per cell, with
`Cell.ObjectNumber == Parent_Soma_Iba` for every row. If that identity does not
hold in your export, the pairing has failed and the merge in stage 3 will
silently drop or duplicate cells.

### Values shipped in the pipeline

| Module | Setting | Value | When to change it |
|---|---|---|---|
| `IdentifyPrimaryObjects` | Typical diameter (min, max), pixels | `7, 40` | **Check this first.** It is in pixels, so it is wrong for any pixel size other than ours. Measure a few soma in Fiji and set the range around them |
| `IdentifyPrimaryObjects` | Threshold correction factor | `0.2` | Raise if background is detected as soma, lower if faint soma are missed |
| `IdentifyPrimaryObjects` | Adaptive window | `50` | Scales with the spatial scale of intensity gradients in your tissue. A lesion-to-parenchyma gradient needs a smaller window than uniform cortex |
| `IdentifySecondaryObjects` | Method | `Propagation` | Watershed-Gradient is the V1 behaviour and reaches further into faint distal process, at a higher risk of merging packed cells |
| `IdentifySecondaryObjects` | Regularisation | `0.05` | Lower gives more arbor reach and more merging risk; this value was chosen to protect densely packed amoeboid cells in a lesion core |
| `IdentifySecondaryObjects` | Threshold correction factor | `0.1` | The main arbor-extent dial |
| `ExportToSpreadsheet` | Filename prefix | set per run | Prepended verbatim, so keep a trailing separator |

The soma diameter range and the secondary threshold correction factor are the
two that decide whether the output is usable. Everything else is secondary.

The soma detection settings look coarse for the object size, and they are
deliberately so: MAGICAL has already harmonised intensity, and the combination
of calibration, noise reduction and bright soma cores produces a tight soma
size distribution without aggressive parameters. Assessed on a test field, soma
equivalent diameter had a median of 10.4 µm with a 5th-to-95th percentile range
of 6.6 to 17.6 µm, only 1.3% above 20 µm, and doublets at about 1%. **Do not
overhaul the primary object settings before looking at that distribution in
your own data.**

### What not to spend time tuning

Arbor reconstruction was rebuilt twice, and both attempts were worse than the
shipped configuration:

- Reducing the Tubeness feature size to match process width, switching the
  secondary method, and skeletonising a separately thresholded process mask
  fragmented the mask at this pixel size. Endpoints rose by 175%, the
  endpoint-to-branch ratio went from 0.54 to 1.31, and median skeleton length
  fell from 24.6 to 18.7, because `MeasureObjectSkeleton` counts only
  soma-connected skeleton and the fragments were no longer connected.
- Anchoring the arbor mask to the soma and closing gaps before skeletonising
  did not recover it either.

Both were reverted. The skeleton in the shipped pipeline is the medial axis of
the filled cell object, which is a rough proxy for process extent rather than a
reconstruction of the arbor, and it is labelled as such throughout. The
conclusion from that work was to anchor the phenotype on whole-cell shape
instead. Cell solidity has a median of 0.65 spanning 0.43 to 0.84, with 41% of
cells below 0.6 and 17% above 0.8, and it co-varies with size: large cells sit
near 0.47, small cells near 0.80. That is a morphotype-discriminating shape
measure, not a compact blob.

If your pixel size is substantially finer than about 1 µm, the fragmentation
that defeated those attempts may not occur, and rebuilding the arbor branch
becomes worth revisiting.

---

## Quality control, which is not optional

Look at the overlays before you quantify anything. Segmentation failure is far
easier to see than to detect statistically, and it distorts the derived ratios
(`area_ratio`, cytoplasmic area) more than the raw areas, because errors in
soma and cell area push the ratio in opposite directions.

What a failure looks like here:

| Symptom | Likely cause |
|---|---|
| Arbors fused between neighbouring cells | Propagation regularisation too low, or threshold correction too low |
| Cell objects barely larger than their soma | Threshold correction too high, or the arbor branch is reading the wrong input image |
| A flat cell-to-soma area ratio across obviously different morphologies | The two input images are mispaired, see above |
| Many cells with zero skeleton | Expected at a few percent; a large fraction means the cell mask is fragmenting |
| `Neighbors_PercentTouching` spiking after a parameter change | Cells are merging. Reverse the change |

A useful acceptance check after any parameter change: the cell-to-soma area
ratio should become more spread or bimodal, separating amoeboid cells (low
ratio, short skeleton) from ramified cells, rather than rising on average. In
mixed tissue there is no globally correct ratio to maximise, because ramified
parenchymal cells, a dense amoeboid lesion cluster and elongated white-matter
cells are all present and should not be pushed toward one value.

---

## The soma classifier

`IdentifyPrimaryObjects` detects soma candidates, and a supervised classifier
trained in CellProfiler Analyst removes the false positives. See
[NN_Classifier](NN_Classifier/).

Train the classifier on your own tissue. A classifier trained on one staining
protocol and imaging setup is not transferable, and a stale classifier is worse
than none, because it removes real cells in a way that correlates with
morphology and therefore biases the phenotype distribution rather than just
thinning it.

---

## What comes out

Tab-delimited tables, one per object class, written by `ExportToSpreadsheet`:

| File | Contents |
|---|---|
| `*Soma_Iba.txt` | one row per soma, with the skeleton measures |
| `*Cell_Iba.txt` | one row per whole cell |
| `*Image.txt` | per-image QC: object counts and the final thresholds used |
| `*Experiment.txt` | the pipeline settings the run was made with |

Read `*Image.txt`. `Count_Soma_Iba`, `Count_Cell_Iba` and
`Threshold_FinalThreshold_*` per image are the fastest way to spot a field
where thresholding went somewhere different from the rest of the dataset.

**Metadata extraction is off in the shipped pipeline**, so the exported tables
carry no `Metadata_*` columns and provenance survives only in
`FileName_OG_Iba`, for example `R22_14dpi_6_Iba1_2_BagSub_V2.tif`. Stage 3
parses animal, timepoint and section out of that filename. If your filenames do
not follow a parseable convention, turn metadata extraction on in the pipeline
rather than trying to recover provenance downstream.

These tables are the input to
[MicroFaceR](https://github.com/VatsJari/MicroFaceR).

---

## Reporting

If you publish results produced with this toolbox, report the soma diameter
range in pixels, your pixel size in µm, the secondary threshold correction
factor, the propagation regularisation, and which MAGICAL macros you ran in
which order. Those are what make a MicroFace V2 result comparable between labs.
State explicitly whether any cross-dataset comparison was anchored on Tier 1
and Tier 2 features, as described in [../README.md](../README.md).
