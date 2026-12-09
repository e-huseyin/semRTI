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

### Added

- INFINITY Ecosystem governance/metadata scaffold (`component.md`, `codemeta.json`,
  `CITATION.cff`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `SUPPORT.md`,
  `MAINTAINERS.md`, `docs/governance.md`, `docs/release-process.md`, `docs/ethics/`), adopted from
  [`infinity-project/infinity-template`](https://codeberg.org/infinity-project/infinity-template).
- `01-pipeline/dataset-config.csv`: optional publication columns `issued`, `landingPage`,
  `isReferencedBy`, `downloadURL`, `downloadMediaType`; an empty cell produces no triple. Filled
  for the 24 sessions published on Zenodo (record
  [10.5281/zenodo.21300390](https://doi.org/10.5281/zenodo.21300390), issued 2026-07-26, one zip
  per session) and referenced by the thesis
  [10.5281/zenodo.21300400](https://doi.org/10.5281/zenodo.21300400).
- `construct-dataset.sparql`: each dataset gets `dcat:landingPage` and `dct:isReferencedBy` from
  the CSV, and a third distribution `dist-{sessionID}-download` for the published archive
  (`dcat:downloadURL`, `dcat:accessURL` = landing page, `dcat:mediaType` + `dct:format` from
  `downloadMediaType`, `dct:issued`, `dct:license`, `schema:numberOfItems 1`). Note: the iter11
  shapes do not accept it yet (`dcat:Distribution` allows only JPEG, RAF or "RTI (WEB)";
  `dcat:Dataset` allows at most 3 distributions).

### Changed

- `construct-dataset.sparql` reads session metadata from `dataset-config.csv` (through
  `CSV_LOCATION_PLACEHOLDER`, already passed by `semRTI.py` but never read) instead of an embedded
  `VALUES` table. The mapping now holds only rules; project data lives in the CSV.
- `01-pipeline/dataset-config.csv`: `startDate` and `endDate` now hold each session's acquisition
  day (2025-09-04, 05 or 06) instead of the campaign range 2025-09-05 → 2025-09-09. The 24
  published sessions were checked against EXIF `CreateDate`; the 16 rejected ones come from the
  field notes.
- `04-logs/datasets-observation.csv`: new `Acquisition Date` column with the same dates.

### Fixed

- Session dates in the KG (3DARCHEO report P4): each survey's `tiapit:TimeInterval` now spans its
  real acquisition day, and `dct:issued` holds the publication date (`issued` column) instead of
  the acquisition start, as `dct:issued` means formal issuance.
- Per-frame IRIs now include the session ID (`construct-photos.sparql`): observation, JPEG and RAF
  photo, measurement collections and file-size, width and height measurements, e.g.
  `obs-RTI-35-DSCF6253` instead of `obs-DSCF6253`. Camera file names are not unique across the
  published datasets: DSCF5385–DSCF5393 are the same frames in RTI-21 and RTI-22, while DSCF5957
  (RTI-09, RTI-10), DSCF6156 (RTI-34, RTI-38) and DSCF6253 (RTI-17, RTI-35) are different frames
  with the same name. The KG merged them, so 1,149 files became 1,137 observations. Every file of
  every dataset is now its own resource (1,149). Measurement labels also name the session; file
  names (`acd:digitalFileName`) are unchanged and match the published Zenodo dataset
  (3DARCHEO report P1).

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
