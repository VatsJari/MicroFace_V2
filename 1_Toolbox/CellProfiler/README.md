# CellProfiler

The MicroFace V2 segmentation and feature-extraction pipeline.

> **Not yet committed.** The pipeline file has still to be added to this
> folder. Until it is, the settings documented in
> [../README.md](../README.md) describe it but cannot be run from here.

## Running it

1. Open the pipeline in CellProfiler 4.2.x. A `.cppipe` is plain text and
   loads through `File > Import > Pipeline from File`; a `.cpproj` opens
   directly.
2. Drag **both** MAGICAL outputs per field into the `Images` module: the
   `*_MagicVJ.tif` files and the `*_BagSub_V2.tif` files. `NamesAndTypes` pairs
   them by order, so both sets must be complete and sort consistently. See
   [../README.md](../README.md) for why this matters more than it looks.
3. Set the default output folder.
4. Set your own prefix in `ExportToSpreadsheet`.
5. Check the soma diameter range against your pixel size before running
   anything larger than a test field.
6. `Analyze Images`.

## Before a full run

Run one representative field first, ideally one containing more than one
morphotype, and look at the overlays. On mixed tissue a field containing both
parenchymal ramified cells and a dense amoeboid cluster is far more informative
than a clean uniform field, because it is where merging and under-segmentation
show up.

Keep the `*Experiment.txt` from every run. It records the settings the tables
were produced with, and it is the only thing that will tell you six months
later which parameters a given dataset came from.

## Known rough edges

Carried over and not yet fixed in the shipped pipeline:

- An unused `Morph` module remains in the pipeline and does nothing.
- Two `OverlayObjects` modules collide on their output name, so the saved
  skeleton overlay image is not the one it appears to be. Trust the mask and
  the outline overlay rather than that file.
- Skeleton graph export is hard-coded to a single filename rather than
  templated on metadata, so it overwrites across images if enabled.

None of these affect the feature tables.
