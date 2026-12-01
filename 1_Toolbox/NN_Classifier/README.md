# NN_Classifier

The supervised classifier that removes false-positive soma after
`IdentifyPrimaryObjects`, trained in
[CellProfiler Analyst](https://cellprofileranalyst.org/).

> **Not yet committed.** The trained classifier and its training set have still
> to be added to this folder.

## Why it is here

Adaptive thresholding on Iba1 tissue detects objects that are not soma:
staining aggregates, autofluorescent debris, and bright points inside a dense
process field. They are a small fraction of detections but they are not a
random one. They are systematically small, compact and bright, so leaving them
in shifts the whole-cell shape distribution toward the amoeboid end, which is
precisely the direction a reactive phenotype would shift it. A morphology
atlas built without this step will show more apparent activation in exactly the
regions where staining is densest.

A geometric size filter does not separate them, because real small soma exist
and are a meaningful part of the distribution. On the assessed test field,
9.2% of detections sat at the size floor and most were genuine: compact, solid,
and 89% of them carried a skeleton. A supervised classifier using intensity,
texture and shape together separates them where a threshold on any one of those
does not.

## Training your own

Train on your own tissue. Do not reuse a classifier across staining protocols
or imaging setups.

1. Run the pipeline on a handful of representative fields with the classifier
   step disabled, exporting the per-object database.
2. Open the result in CellProfiler Analyst and score objects into `soma` and
   `not_soma` until both classes are well populated. Include the hard cases
   deliberately: small genuine soma, and bright debris inside process fields.
3. Train, then use `Score All` to check the class balance against what you
   expect from the field.
4. Export the rules or model and point the pipeline's classification step at
   it.

The failure mode to watch for is a classifier that has learned brightness
rather than object identity, which will remove real soma in dim fields and keep
debris in bright ones. Check its decisions across a dim field and a bright
field before trusting it on a dataset.

## Reporting

Report how many objects the classifier removed as a fraction of detections, and
on what tissue it was trained. That number belongs in a methods section: it is
not a nuisance detail, it sets the denominator for every per-field cell count
in the study.
