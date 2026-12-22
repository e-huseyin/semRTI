# Changelog

All notable changes to **semRTI** are documented here.

This project follows [Semantic Versioning](https://semver.org/) (`MAJOR.MINOR.PATCH`), implemented
as Git tags. Each release entry below must be reflected in `component.md` (`release-number`,
`release-date`, `release-link`, `doi`) and, once archived, `CITATION.cff`.

Structure each release as:

```
## [X.Y.Z] - YYYY-MM-DD

One-sentence summary of the release.

### Added
### Changed
### Fixed
### Deprecated
### Removed
```

Reference issues, pull requests, or commits (e.g. `#12`) to help trace the reason for a change.

## [Unreleased]

Each entry starts with its date and, when it solves one, the problem number of the 3DARCHEO
workflow report (P1, P4, …). "Checked" lines give the numbers measured on a real run: run names
are the log names in `04-logs/knowledge-graph/`.

### Added

- INFINITY Ecosystem governance/metadata scaffold (`component.md`, `codemeta.json`,
  `CITATION.cff`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `SUPPORT.md`,
  `MAINTAINERS.md`, `docs/governance.md`, `docs/release-process.md`, `docs/ethics/`), adopted from
  [`infinity-project/infinity-template`](https://codeberg.org/infinity-project/infinity-template).
- **2026-12-09 · P4** — `01-pipeline/dataset-config.csv`: optional publication columns `issued`,
  `landingPage`, `isReferencedBy`, `downloadURL`, `downloadMediaType`; an empty cell produces no
  triple. Filled for the 24 sessions published on Zenodo (record
  [10.5281/zenodo.21300390](https://doi.org/10.5281/zenodo.21300390), issued 2026-07-26, one zip
  per session) and referenced by the thesis
  [10.5281/zenodo.21300400](https://doi.org/10.5281/zenodo.21300400).
- **2026-12-09 · P4** — `construct-dataset.sparql`: each dataset gets `dcat:landingPage` and
  `dct:isReferencedBy` from the CSV, and a third distribution `dist-{sessionID}-download` for the
  published archive (`dcat:downloadURL`, `dcat:accessURL` = landing page, `dcat:mediaType` +
  `dct:format` from `downloadMediaType`, `dct:issued`, `dct:license`).
  - Checked on run `2026-12-20_18-50-49_Rupe_Magna`: 24 download distributions
    (`dcat:Distribution` 67 → 91), 24 `dcat:landingPage`, 24 `dct:isReferencedBy`; competency
    question G2 67 → 91 rows, rm1 lists a 4th format (`application/zip`, 24).
  - Expected SHACL violations with the iter11 shapes, until iter12: `DatasetShape` (19 datasets
    now have 4 distributions, max 3 allowed) and `DistributionShape` (the 24 zips have no
    `schema:numberOfItems` and `application/zip` is not an allowed format).
- **2026-12-21 · P18 (part)** — *Generate KG* asks where the EXIF metadata comes from: (1) the
  photos, read with exiftool, as before; or (2) the dataset's saved export
  `02-datasets/<site>/exif.json`, which needs neither the photos nor exiftool, so the graph can be
  rebuilt from the repository. Reading the photos refreshes `exif.json`, unless the new read has
  fewer records than the saved file (then it is kept and the log warns). The prerequisite check
  asks for exiftool only with option 1, the log records the EXIF source, and the run's output
  folder keeps its copy of the EXIF as before. Added `02-datasets/Rupe Magna/exif.json`: the
  1,149 records exported by run `2026-12-20_18-50-49_Rupe_Magna` (byte-identical to the export of
  `2026-12-21_15-07-55_Rupe_Magna`). README updated.
  - Checked with a test build (no photos, with reasoning): the graph built from `exif.json` is
    identical, triple by triple, to the graph of run `2026-12-20_18-50-49_Rupe_Magna`, built from
    the photos (148,588 triples).
- **2026-12-21** — `semRTI.command`, a double-click launcher for macOS: from the Finder it opens
  Terminal, runs `python3 01-pipeline/semRTI.py` from its own folder (wherever semRTI is) and keeps
  the window open at the end. It says so if `python3` is missing. README: Quick Start and
  repository contents.
- **2026-12-21 · P5** — The field register enters the knowledge graph. `dataset-config.csv` gets
  the assessment columns `focusMode` (MF, AF-S, AF-C), `qualityTier` (Gold, Silver, Usable,
  Rejected) and `assessmentNote` (the analyst's note, revised in English) for all 40 sessions,
  and the exposure columns `iso`, `fNumber`, `exposureTime`, `focalLength`, filled only for the
  16 rejected sessions, which have no photos in the dataset (EXIF stays the source when there
  are photos).
- **2026-12-21 · P5** — New template `construct-assessment.sparql` (step F of *Generate KG*). For
  every session: the focus mode as a type of the equipment configuration (`crm:P2_has_type`
  `focus-mode-mf`, `-af-s` or `-af-c`: a category, so a `crm:E55_Type`, while the four exposure
  values stay `a-dd:Measurement`s, i.e. `crm:E54_Dimension`s); a `chs:Interpretation`
  `interp-{session}-quality` typed `quality-assessment` (based on the observation collection,
  carried out by the analyst, the note as `dct:description`) that supports a `chs:Claim`
  `claim-{session}-quality-tier` typed `tier-gold`, `tier-silver`, `tier-usable` or
  `tier-rejected`; links in both directions. For sessions without photos it also builds the survey
  (figure, time span, photographer, equipment configuration with ISO, aperture, shutter speed and
  focal length from the CSV), with no observation collection. `semRTI.py` runs it, logs the
  number of assessments and of surveys without photos, and warns about a type (tier, focus mode)
  with no description; interpretations and claims get their own `ASSESSMENTS` section in the
  output.
  - Checked on run `2026-12-21_15-07-55_Rupe_Magna`: 151,200 triples (148,588 on
    `2026-12-20_18-50-49_Rupe_Magna`); 40 surveys, 24 of them with photos; 40 interpretations
    typed `quality-assessment`, 40 claims (Gold 11, Silver 6, Usable 7, Rejected 16); focus mode
    MF 27, AF-C 7, AF-S 6; every equipment configuration has 4 measurements and 1 focus mode.
    Identical, triple by triple, to a test build of the same code from the 2026-12-20 EXIF
    export, and the EXIF export is identical to that run's. After merging with the saved-EXIF
    option (P18), the same graph also comes, triple by triple, from `exif.json` without the
    photos.
  - Competency questions of iter11 (KG + ontology, as the portal loads them): 27 of 28 return
    rows (26 before): chsodp6 0 → 40, its `observationLabel` column empty because the
    interpretation is based on the observation collection, not on single frames; D2 and
    chsodp8 97 → 161 (the 16 new surveys × 4 parameters); A1, A2, C1, D1, F4, F5, chsodp1,
    chsodp2, chsodp4, chsodp5 grow with the 16 new surveys.
  - SHACL with the iter11 shapes (KG + ontology, all 54 shapes, no sampling): 35 of 54 pass
    (37 on the 2026-12-20 run). Expected, until iter12: `CulturalHeritageSurveyShape` asks for
    exactly one observation collection, so the 16 surveys without photos fail it (16
    violations; the survey shapes already failed on `isSurveyOn`, now 40 instead of 24).
    Found: `CulturalHeritageProjectShape` caps `chs:hasSurvey` at 24 (`sh:maxCount 24`, marked
    "TODO 24 surveys"), so the project with all 40 surveys fails it, with its copy in the
    automatic shapes. `EquipmentConfigurationShape` still passes (four measurements, one per
    type): the focus mode is a type, not a fifth measurement. iter11 has no shapes for
    `chs:Interpretation` or `chs:Claim`.
- **2026-12-21 · P5** — `shared.ttl` section 5: the `crm:E55_Type`s `focus-mode` (with
  `focus-mode-mf`, `-af-s`, `-af-c`), `interpretation-type` (with `quality-assessment`) and
  `quality-tier` (with `tier-gold`, `-silver`, `-usable`, `-rejected`), each value linked to its
  group by `crm:P127_has_broader_term` and described. Temporary: they belong in the application
  profile (iter12), after which this section goes.

### Changed

- **2026-12-20** — One output folder per run: the knowledge graph and its EXIF JSON are written
  to `03-outputs/knowledge-graph/<run>/`, where `<run>` is the name of the run's log file (e.g.
  `2026-12-20_18-50-49_Rupe_Magna`). Before, every run overwrote `03-outputs/knowledge-graph/`.
  The earlier outputs moved to the same layout, named after their logs:
  `knowledge-graph-08072026` → `knowledge-graph/2026-07-08_13-25-05_Rupe_Magna`,
  `knowledge-graph-21072026` → `knowledge-graph/2026-07-21_14-42-40_Rupe_Magna`,
  `knowledge-graph-22072026` → `knowledge-graph/2026-07-22_10-32-43_Rupe_Magna`. The empty `test`
  file in the 21/07 folder was removed, and the logs of the 08/07 and 22/07 runs were added to
  `04-logs/knowledge-graph/`, so every output has its log. README updated.
  - Checked on run `2026-12-20_18-50-49_Rupe_Magna`: output in
    `03-outputs/knowledge-graph/2026-12-20_18-50-49_Rupe_Magna/`, same name as its log.
- **2026-12-20** — semRTI finds the SPARQL Anything JAR whatever version its name carries: any
  `sparql-anything*.jar` in `01-pipeline/` works, the highest version wins, and the
  `-server-` JAR is skipped. The log records which JAR was used. Before, the JAR had to be
  renamed `sparql-anything.jar`.
  - Checked on run `2026-12-20_18-50-49_Rupe_Magna` with `sparql-anything-v1.3.0.jar`: the graph
    is identical, triple by triple, to the earlier run of 18:16 that day (148,588 triples, not
    kept). `.gitignore` now ignores any `01-pipeline/sparql-anything*.jar` (the 1.3.0 JAR is
    169 MB, over GitHub's file limit).
- **2026-12-20** — `.gitignore` no longer ignores `*.log` (a rule from the INFINITY template):
  the run logs in `04-logs/` are the record of each knowledge graph and belong to the
  repository, so `git add -A` now includes them.
- **2026-12-20** — README brought in line with the code: two install commands (`brew` +
  `pip --user --break-system-packages`), Java 21+ (required by SPARQL Anything 1.x), `owlrl`,
  link to all SPARQL Anything releases; Zenodo dataset link; mermaid architecture diagram; the
  five *Generate KG* steps (with optional reasoning); the knowledge-graph section rewritten on
  the real graph (one `rpm-rti:` namespace, per-frame IRIs with the session, processing chain,
  download distribution); the ontology described as it is (self-contained `.ttl`, 12 project
  classes, constraints in SHACL); file list and data availability (24 sessions on Zenodo,
  `jpg-export/` vs `jpg/`). Removed the 1.0.1 change box and the rulebook note.
- **2026-12-09 · P4** — `construct-dataset.sparql` reads session metadata from
  `dataset-config.csv` (through `CSV_LOCATION_PLACEHOLDER`, already passed by `semRTI.py` but never
  read) instead of an embedded `VALUES` table. The mapping now holds only rules; project data
  lives in the CSV.
- **2026-12-09 · P4** — `01-pipeline/dataset-config.csv`: `startDate` and `endDate` now hold each
  session's acquisition day (2025-09-04, 05 or 06) instead of the campaign range
  2025-09-05 → 2025-09-09. The 24 published sessions were checked against EXIF `CreateDate`; the 16
  rejected ones come from the field notes.
- **2026-12-09 · P4** — `04-logs/datasets-observation.csv`: new `Acquisition Date` column with
  the same dates.

### Fixed

- **2026-12-20** — README: the link to the ontology repository uses its new name,
  [`rti_survey-ap`](https://codeberg.org/infinity-project/rti_survey-ap) (it was
  `rupe-magna-rti-ontology`).
- **2026-12-09 · P4** — Session dates in the KG: each survey's `tiapit:TimeInterval` now spans its
  real acquisition day, and `dct:issued` holds the publication date (`issued` column) instead of
  the acquisition start, as `dct:issued` means formal issuance.
  - Checked on run `2026-12-20_18-50-49_Rupe_Magna`: the 24 survey time spans fall on 4 Sep
    (2 sessions), 5 Sep (9) and 6 Sep (13), all equal to the CSV; `dct:issued` is 2026-07-26 on
    the 24 datasets and the 24 zips (before: 2025-09-05 on 24 datasets).
- **2026-12-09 · P1** — Per-frame IRIs now include the session ID (`construct-photos.sparql`):
  observation, JPEG and RAF photo, measurement collections and file-size, width and height
  measurements, e.g. `obs-RTI-35-DSCF6253` instead of `obs-DSCF6253`. Camera file names are not
  unique across the published datasets: DSCF5385–DSCF5393 are the same frames in RTI-21 and
  RTI-22, while DSCF5957 (RTI-09, RTI-10), DSCF6156 (RTI-34, RTI-38) and DSCF6253 (RTI-17, RTI-35)
  are different frames with the same name. The KG merged them, so 1,149 files became 1,137
  observations. Every file of every dataset is now its own resource. Measurement labels also name
  the session; file names (`acd:digitalFileName`) are unchanged and match the published Zenodo
  dataset.
  - Checked on run `2026-12-20_18-50-49_Rupe_Magna` (against the 22/07 KG): observations
    1,137 → 1,149; photo resources (JPG + RAF) 2,034 → 2,058; image measurements 5,205 → 5,265;
    no measurement with two file sizes any more. SHACL: `PhotographicDocumentationShape`
    24 → 0 violations, `ObservationShape` loses the 2 double-figure violations. Competency
    questions B1 1,221 → 1,149 rows (one per observation), B2 933 → 909 (one per RAF), E1
    5,271 → 5,265 (one per measurement). Apart from these renamed IRIs, the only triples that
    differ from the 22/07 KG are the P4 changes above.

### Removed

- **2026-12-21 · P5** — `04-logs/datasets-observation.csv`, the field register, which the
  pipeline never read. Its quality tier, focus mode and observations are now in
  `01-pipeline/dataset-config.csv` (`qualityTier`, `focusMode`, `assessmentNote`, the note revised
  in English), and its exposure values for the 16 rejected sessions in the `iso`, `fNumber`,
  `exposureTime` and `focalLength` columns; sector, figure and dates were already there (P4).
  Its `RAW` column is not carried over: for the published sessions semRTI reads it from the folder
  layout (`jpg-export/` or `jpg/`).

## [1.0.1] - 2026-06-26

The RelightLab plugin no longer emits RDF. It now writes an ontology-neutral provenance JSON, and
all ontology logic lives in a Python KG Builder. See
[Version.1.0.1-Report.md](Version.1.0.1-Report.md) for the full migration report and
[RupeMagnaOnto-Plan2-Report.md](RupeMagnaOnto-Plan2-Report.md) for the accompanying data-correction
plan.

### Changed

- RDF plugin (`01-pipeline/rdf-plugin`) rewritten to export ontology-neutral JSON
  (`info.json` + `F0xRTIxx-ptm.json`) instead of RDF/TTL, separating the technical record (C++)
  from ontology mapping (Python).
- Project metadata consolidated into a single source of truth, `enrich-metadata.json`.
- Knowledge graph assembled in memory into one final `.ttl`, replacing concatenated,
  multi-header intermediate files.
- Data-correction pass (T1–T12, V1–V6) applied to the produced graph — see
  RupeMagnaOnto-Plan2-Report.md.

## [1.0.0] - 2026-06-26

Initial tagged release of the semRTI pipeline (RelightLab RDF plugin + Python KG Builder),
converting Rupe Magna RTI survey data into a CHS-ODP/ArCo-aligned RDF/Turtle knowledge graph.
