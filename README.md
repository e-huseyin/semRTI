# semRTI — Semantic RTI Knowledge Graph

> Turn RTI photographic survey data into a single, FAIR-compliant RDF/Turtle knowledge graph.

![semRTI terminal interface](01-pipeline/semRTI-interface.png)

semRTI is a self-contained, menu-driven pipeline that converts Reflectance
Transformation Imaging (RTI) survey data into a **FAIR-compliant RDF/Turtle
Knowledge Graph**, aligned to the [Cultural Heritage Survey Ontology Design
Pattern](https://github.com/odpa/patterns-repository/blob/master/CulturalHeritageSurvey/index.md)
(CHS-ODP) and [ArCo](http://wit.istc.cnr.it/arco). It documents the complete chain —
from raw photographic acquisition, through RTI model generation in
[RelightLab](https://github.com/cnr-isti-vclab/relight), to equipment configuration,
per-frame observations, processing provenance and authorship — in one
machine-readable file.

The reference dataset is the **Rupe Magna** petroglyph survey (Grosio, Lombardy,
Italy, September 2025): 40 RTI acquisition sessions across 11 rock art figures
(F01–F11). The 24 selected sessions are published on Zenodo:
[10.5281/zenodo.21300390](https://doi.org/10.5281/zenodo.21300390). An interactive
viewer is available at [rupemagnaviewer](https://github.com/e-huseyin/rupemagnaviewer).

## Status

| | |
|---|---|
| Champion | Hüseyin Erdoğan (Alma Mater Studiorum – Università di Bologna) |
| Work package | WP8 |
| Pilot | 3DARCHEO |
| Component type | Workflow |
| Latest release | 1.0.1 (2026-06-26) |
| Licence | CC BY 4.0 |
| DOI | _pending Zenodo archival_ |

---

## Architecture

The pipeline separates two responsibilities. A small **C++ plugin** captures the
facts that exist only in RelightLab's memory at export time (the RTI parameters,
the job record). Everything ontological — CHS-ODP mappings, coordinates, survey
modelling, provenance — is handled afterwards by the **Python KG Builder**.

```mermaid
flowchart TD
    A[RAW photos] --> B[Darktable] --> C[JPG + EXIF]
    C --> D[RelightLab + RDF plugin]
    D --> E[per session: info.json + *-ptm.json]
    C --> F[exiftool → EXIF JSON]
    F --> S[saved exif.json in the dataset folder]
    F --> H[KG Builder · Python + SPARQL Anything]
    S -. without the photos .-> H
    E --> H
    G[dataset-config.csv · enrich-metadata.json · shared.ttl] --> H
    H --> I[optional OWL-RL reasoning with the ontology]
    I --> J[one knowledge graph .ttl per run]
```

| Layer | Language | Job | When |
|---|---|---|---|
| RDF plugin | C++ | Write RelightLab's in-memory job record to disk as JSON | During RTI processing |
| KG Builder | Python | Read the EXIF JSON, the CSV, the provenance JSON and `shared.ttl` → build the graph through the `construct-*.sparql` templates; optionally reason with the ontology | Afterwards |

---

## Requirements

semRTI runs on macOS with [Homebrew](https://brew.sh). Install everything with two commands:

```bash
brew install python exiftool temurin
```

```bash
python3 -m pip install --user --break-system-packages rich rdflib owlrl
```

Then download the command-line JAR of SPARQL Anything from its
[releases page](https://github.com/SPARQL-Anything/sparql.anything/releases) (e.g.
`sparql-anything-v1.3.0.jar`, not the `-server-` one) and put it in `01-pipeline/`. Any name
starting with `sparql-anything` works, so a new release needs no renaming; if there are several,
semRTI uses the highest version.

| Tool | Version | Installed by | Used for |
|---|---|---|---|
| Python | 3.10+ | `brew install python` | running semRTI |
| exiftool | any | `brew install exiftool` | reading the photos' EXIF metadata (not needed when *Generate KG* uses the saved `exif.json`) |
| Java (Eclipse Temurin) | 21+ | `brew install temurin` | running SPARQL Anything |
| Rich | 13.x+ | `pip install` line | the terminal menu |
| rdflib | 6.x+ | `pip install` line | merging and writing the graph |
| owlrl | any | `pip install` line | the optional OWL-RL reasoning step |
| SPARQL Anything | 1.x | download (see above) | mapping the EXIF JSON, the CSV and the provenance JSON to RDF |

> `--user` puts the Python libraries in your user folder; `--break-system-packages` lets pip
> install them for Homebrew's Python, which otherwise refuses with
> "externally-managed-environment".

> **Platform:** developed and tested on **macOS**. Linux should work with minor
> path adjustments. Windows is not supported. The *RDF Plugin Install* step
> additionally needs CMake, a C++ toolchain and Qt 6 (`brew install cmake qt@6 libomp`).

---

## Quick Start

**1. Fill in `enrich-metadata.json` first** (see below) — it is the single source
of your attribution and site metadata.

**2. Launch the menu:**

```bash
python3 01-pipeline/semRTI.py
```

On macOS you can also double-click **`semRTI.command`** in the Finder: it opens Terminal and runs
the same command from the semRTI folder, wherever that folder is, and keeps the window open at
the end so the last message stays readable. The first time, macOS may say the file comes from an
unidentified developer: right-click it, choose **Open**, then **Open** again. If it does not open
at all (for example after downloading a zip), make it executable once with
`chmod +x semRTI.command`.

On first launch the working tree is created automatically:

```
semRTI/
├── 01-pipeline/                ← scripts, ontology, templates, plugin
├── 02-datasets/                ← place RTI datasets here
│   └── <Site>/
│       ├── exif.json           ← saved EXIF of the photos (Generate KG can use it instead of them)
│       └── <Figure>/<Session>/
│           ├── jpg-export/     ← JPEGs developed from RAW (stamped + read for EXIF)
│           ├── jpg/            ← or: camera JPEGs, for sessions without RAW
│           └── ptm/            ← RelightLab output (info.json + *-ptm.json)
├── 03-outputs/
│   └── knowledge-graph/        ← one folder per run
│       └── <date_time_Site>/   ← final *.ttl + *-exif.json (same name as the run's log)
└── 04-logs/
    ├── jpg-metadata/
    ├── knowledge-graph/
    └── rdf-plugin/
```

Organise datasets as `<Site>/<Figure>/<Session>/`. After processing an RTI in
RelightLab, each session's `ptm/` folder holds RelightLab's `info.json` and the plugin's
`F01RTI08-ptm.json` provenance sidecar: *Generate KG* uses a session only when both are there.
On first launch semRTI also creates an empty example session,
`02-datasets/Site Name/Object-01/RTI-01/` with `raw/`, `jpg/` and `jpg-export/`, to show the
expected layout.

---

## `enrich-metadata.json` — single source of truth

`01-pipeline/enrich-metadata.json` holds **all** of your personal and project
metadata: author, ORCID, affiliation, licence, site name and coordinates. It
feeds **both** outputs — the optional JPG metadata stamping and the knowledge
graph — from one place.

```json
{
  "author": "Your Name",
  "role": "Your role / position",
  "email": "you@example.org",
  "orcid": "https://orcid.org/0000-0000-0000-0000",
  "affiliation": "Your institution",
  "license": "Licensed under CC BY 4.0",
  "license_url": "https://creativecommons.org/licenses/by/4.0/",
  "site": "Your site name",
  "city": "City",
  "province": "Province / region",
  "country": "Country",
  "gps_lat": "00.000000",
  "gps_lon": "00.000000",
  "gps_alt": "000.0"
}
```

Only the field names shown are recognised. A blank field is simply **omitted** —
no empty value is ever written to the graph — and any unrecognised field is
ignored. Fill this in **before** running the menu.

---

## The menu

| # | Action | What it does |
|---|---|---|
| 1 | **Your metadata → JPG** | Stamps `enrich-metadata.json` fields (author, licence, location, GPS) into your JPGs via exiftool. Optional; for archiving and sharing. |
| 2 | **RDF Plugin Install** | Patches a cloned RelightLab source tree with the C++ plugin and builds it (`cmake` → `make`). Re-runnable; resets any previous patch first. |
| 3 | **Generate KG** | Pick a dataset folder, choose where the EXIF metadata comes from (the photos, or the saved `exif.json`), and build the single final knowledge graph `.ttl`. |
| 4 | **Logs** | Browse timestamped logs for each pipeline stage. |

### What *Generate KG* does

1. **EXIF** — semRTI asks where the per-image technical metadata (ISO, aperture, shutter speed,
   focal length, dates, file sizes) comes from:
   1. **the photos**, read with `exiftool`. The result also refreshes the dataset's saved
      `<Site>/exif.json`, unless it has fewer records than the saved file (a folder missing from
      the disk, say): then the file is kept and the log says so;
   2. **the saved `<Site>/exif.json`**, which needs neither the photos nor `exiftool`, so the
      graph can be rebuilt from the repository alone.

   Either way the run's output folder keeps a copy of the EXIF it used (`<site>-exif.json`).
2. **Dataset + photo triples** — `construct-dataset.sparql` reads the EXIF JSON and
   `dataset-config.csv` (figure, sector, acquisition dates and, when filled, publication data
   of each session) and builds the survey, equipment configuration, dataset and distribution
   triples; `construct-photos.sparql` builds one observation per frame with its JPEG and RAF
   photos and their measurements; `construct-assessment.sparql` reads the assessment columns
   of `dataset-config.csv` and adds, for every session, the focus mode (a type of the equipment
   configuration) and the analyst's quality assessment — and, for sessions without photos (e.g. rejected acquisitions), the
   survey itself with the exposure values written in the CSV.
3. **RTI provenance** — for each session, `construct-rti.sparql` maps `info.json` +
   `*-ptm.json` into the RTI distribution and its processing parameters, and
   `construct-provenance.sparql` adds the processing chain: RAW development in Darktable →
   developed JPEG set → RTI fitting in RelightLab → RTI model.
4. **Merge** — everything is merged in memory (rdflib) with the static `shared.ttl` and the
   injected `enrich-metadata.json` values.
5. **Reasoning (optional)** — if you answer yes and `owlrl` is installed, an OWL-RL closure over
   `rupemagna-rti-ontology.ttl` adds the inferred classes and properties (e.g.
   `chs:CulturalProperty`, `crm:P2_has_type`); the ontology itself is not copied into the
   output.

The graph is then written **once** to `03-outputs/knowledge-graph/<run>/<site>-knowledge-graph.ttl`.
`<run>` is the name of the run's log file in `04-logs/knowledge-graph/`
(e.g. `2026-12-20_18-50-49_Rupe_Magna`), so every run keeps its own output.

---

## The knowledge graph

semRTI builds an ABox that instantiates the **CHS-ODP** survey pattern, reuses **ArCo** for the
cultural property and for denotative/context descriptions, and **CIDOC CRM / CRMdig / CRMsci**
for the activities and the processing chain. The schema (TBox) is **not** embedded in the data —
it lives in `rupemagna-rti-ontology.ttl` (see below).

### How the graph is assembled

| Layer | Source | Builds |
|---|---|---|
| **Static base** | `shared.ttl` + `enrich-metadata.json` | Project, site (with geometry and Wikidata link), agent and roles, equipment (camera, RTI dome), software (Darktable, RelightLab), the RTI method, the 11 figures and their dataset series. |
| **Dataset triples** | `construct-dataset.sparql` + `dataset-config.csv` | Per session: survey and its time span, agent roles, equipment configuration (ISO, aperture, shutter speed, focal length), observation collection, dataset, and the JPEG, RAF and download distributions. |
| **Photo triples** | `construct-photos.sparql` | Per frame: an observation, its JPEG and RAF `PhotographicDocumentation`, with file-size / width / height measurements. |
| **Assessment triples** | `construct-assessment.sparql` + `dataset-config.csv` | Per session (all 40): the focus mode as a type of the equipment configuration, the analyst's `chs:Interpretation` (a quality assessment, with the note) and the `chs:Claim` with its quality tier. For sessions without photos: also the survey, its time span, photographer and equipment configuration, with ISO, aperture, shutter speed and focal length from the CSV. |
| **RTI provenance** | `construct-rti.sparql` + `construct-provenance.sparql` | Per session: the RTI distribution with its processing parameters, and the chain RAW development → developed image set → RTI fitting → RTI model. |

### Identifiers

Every resource lives in one namespace, `https://w3id.org/rupemagna-rti/ontology#` (prefix
`rpm-rti:`). Names follow the pattern `{type}-{session}[-{frame}][-{kind}]`, e.g.
`survey-RTI-10`, `obs-RTI-35-DSCF6253`, `photo-RTI-35-DSCF6253-jpg`, `dist-RTI-10-download`.
Per-frame names include the session because camera file names repeat across sessions.

### Survey, observations and photos

```
rpm-rti:project-rupe-magna                     chs:CulturalHeritageProject
  ├─ chs:hasTemporalScope · chs:hasSpaceScope ► scope-rupe-magna-time · -space
  └─ chs:hasSurvey
       survey-{session}                         chs:CulturalHeritageSurvey · crmdig:D2_Digitization_Process
         ├─ a-cd:isSurveyOn ──► fig-{figure} , site-rupe-magna
         ├─ chs:useMethod ────► method-rti
         ├─ chs:hasTemporalScope ► scope-{session}-time   (the acquisition day)
         ├─ core:hasAgentRole ► role-{session}-photographer
         ├─ chs:usesEquipmentConfiguration
         │    econf-{session}                   chs:EquipmentConfiguration
         │      ├─ chs:usesEquipment ► equip-fujifilm-xs20 , equip-rti-dome
         │      ├─ a-dd:hasMeasurement ► ISO · aperture · shutter speed · focal length   (E54 quantities)
         │      └─ crm:P2_has_type ► focus-mode-mf | -af-s | -af-c                      (E55 category)
         ├─ chs:hasInterpretation
         │    interp-{session}-quality          chs:Interpretation  (the analyst's assessment)
         │      ├─ crm:P2_has_type ► quality-assessment
         │      ├─ chs:basedOn ► ocoll-{session}          (only when the session has photos)
         │      ├─ core:hasAgentRole ► role-{session}-analyst
         │      ├─ dct:description "assessment note"@en
         │      └─ chs:supports
         │           claim-{session}-quality-tier  chs:Claim
         │             └─ crm:P2_has_type ► tier-gold | tier-silver | tier-usable | tier-rejected
         └─ chs:hasObservationCollection
              ocoll-{session}                   chs:ObservationCollection
                └─ chs:hasMember  (one per captured frame)
                     obs-{session}-{frame}      chs:Observation
                       ├─ chs:hasFeatureOfInterest ► fig-{figure}
                       └─ chs:hasResult ► photo-{session}-{frame}-raw   (RAF, when RAW exists)

photo-{session}-{frame}-jpg                     a-cd:PhotographicDocumentation  (part of dist-{session}-jpg)
  └─ a-dd:hasMeasurementCollection ► file size · width · height
```

A session **without photos** (the 16 rejected acquisitions) has the survey, its equipment
configuration with its four measurements and focus mode, and its assessment, but no observation collection:
there are no frames to collect. Every link of the assessment is written in both directions
(`hasInterpretation`/`isInterpretationOf`, `basedOn`/`isBasisFor`, `supports`/`isSupportedBy`).
Quantities (ISO, aperture, shutter speed, focal length) are `a-dd:Measurement`s, i.e.
`crm:E54_Dimension`s with a value and a unit; categories (focus mode, interpretation type,
quality tier) are `crm:E55_Type`s, each grouped under its facet (`focus-mode`,
`interpretation-type`, `quality-tier`) with `crm:P127_has_broader_term`. Their meaning is described
in `shared.ttl` (section 5) until the application profile declares them.

### Processing chain

```
ocoll-{session} ──► act-rawdev-{session}      (Darktable)  ──► devimg-{session}     developed JPEG set
devimg-{session} ─► act-rtifit-{session}-ptm  (RelightLab) ──► model-{session}-ptm  RTI model, depicts fig-{figure}
model-{session}-ptm ── rpm-rti:isDistributedAs ──► dist-{session}-ptm
```

Both activities carry an analyst role (`role-{session}-analyst`) and the software used.

### Publication (DCAT)

```
data-{session}                 dcat:Dataset
  ├─ dcat:inSeries ──────────► series-{figure}             dcat:DatasetSeries
  ├─ dcat:distribution ──────► dist-{session}-jpg          image/jpeg
  ├─ dcat:distribution ──────► dist-{session}-raw          image/x-fujifilm-raf (when RAW exists)
  ├─ dcat:distribution ──────► dist-{session}-ptm          RTI (WEB) — the RTI model
  ├─ dcat:distribution ──────► dist-{session}-download     application/zip — the published archive
  ├─ dcat:landingPage · dct:isReferencedBy · dct:issued   (from dataset-config.csv, when filled)
  └─ prov:wasGeneratedBy ────► survey-{session}

dist-{session}-ptm             dcat:Distribution , chs:Result   ← info.json + *-ptm.json
  ├─ dct:created (UTC) · dct:identifier (uuid) · schema:width / height
  └─ a-dd:hasMeasurementCollection
       └─ planes · JPEG quality · basis type · web layout
          colour-profile mode · OpenLime · crop origin
```

### The key alignment bridge

The ODP expects `chs:CulturalProperty` / `chs:FeatureOfInterest` where the data
uses ArCo's `arco:ArchaeologicalProperty` (the site and the figures). Two
`rdfs:subClassOf` declarations in `rupemagna-rti-ontology.ttl` make this OWL-valid:

```turtle
arco:ArchaeologicalProperty
    rdfs:subClassOf chs:CulturalProperty ;
    rdfs:subClassOf chs:FeatureOfInterest .
```

Without them, a reasoner would flag range violations on `a-cd:isSurveyOn`
(Survey → CulturalProperty) and `chs:hasFeatureOfInterest`.

### Application-profile ontology

`rupemagna-rti-ontology.ttl` is a **self-contained** application profile: the CHS-ODP and the
supporting vocabularies are inlined and profiled, with no `owl:imports`. It declares the
alignment bridge above and 12 project classes (`rpm-rti:RTISurvey`, `RockArtFigure`,
`RockArtSite`, `RawCaptureSet`, `RAWDevelopment`, `DevelopedImageSet`, `RTIFitting`,
`RTIModel`, `RTIMethod`, `Technique`, `PhotographerRole`, `AnalystRole`). Its domains and ranges
document the profile; cardinality, fixed-value and datatype constraints are not in the ontology
but in the SHACL shapes of each ontology iteration
([rti_survey-ap](https://codeberg.org/infinity-project/rti_survey-ap)).
semRTI uses the ontology only for the optional reasoning step.

### Figures (F01–F11)

| Figure | Sessions | Published | Sector | Name |
|---|---|---|---|---|
| F01 | RTI-01 – RTI-10 | 6 | AA | The Praying Figure with Spiral |
| F02 | RTI-11 – RTI-12 | 1 | B | The Praying Woman Figure |
| F03 | RTI-13 – RTI-18 | 4 | F | The Spiral Figure |
| F04 | RTI-19 – RTI-23 | 4 | L | The Warrior Figure with Shield |
| F05 | RTI-24 | 1 | L | The Second Warrior Figure |
| F06 | RTI-25 – RTI-26 | 1 | L | The Wild Boar Figure |
| F07 | RTI-27 – RTI-28 | 1 | Q | The Goat Figure with a Beard |
| F08 | RTI-29 – RTI-33 | 1 | Q | The Second Goat Figure |
| F09 | RTI-34 – RTI-35 | 2 | Q | The Map-like Figure |
| F10 | RTI-36 – RTI-38 | 2 | S | The Knight Figure |
| F11 | RTI-39 – RTI-40 | 1 | S | The Figure with a Square |

*Published* = sessions selected and published on Zenodo (24 of 40).

### Vocabularies

| Prefix | Ontology | Used for |
|---|---|---|
| `rpm-rti:` | Rupe Magna RTI application profile | all project resources and the 12 project classes |
| `chs:` | CulturalHeritageSurvey ODP | project, survey, equipment configuration, observation, result, interpretation, claim |
| `arco:` · `a-cd:` · `a-dd:` · `core:` | ArCo (+ context / denotative description, core) | archaeological property, survey target, photographic documentation, measurements, agent roles |
| `crm:` · `crmdig:` · `crmsci:` | CIDOC CRM, CRMdig, CRMsci | activities, digitisation, data objects, software, observations; focus modes, interpretation types and quality tiers (`crm:E55_Type`) |
| `dcat:` · `dct:` | DCAT, Dublin Core Terms | datasets, series, distributions; creator, licence, format, dates |
| `prov:` | PROV-O | `wasGeneratedBy` (output → survey) |
| `foaf:` · `schema:` | FOAF, Schema.org | person, equipment and software attributes, item count, size |
| `geo:` · `geosparql:` | WGS84 Geo, OGC GeoSPARQL | site coordinates and WKT point |
| `muapit:` · `roapit:` · `tiapit:` | Italian MU · RO · TI profiles | units & values · roles · start/end time |
| `cis:` · `dul:` | Cultural-ISTAT CIS, DOLCE+DnS Ultralite | site as cultural institute; collection / situation / description (from reasoning) |

---

## Files in `01-pipeline/`

| File | Role |
|---|---|
| `semRTI.py` | The pipeline — interactive menu + KG Builder. |
| `enrich-metadata.json` | Single source of project/author metadata. |
| `shared.ttl` | Static ABox base (shared resources + figures), and the focus-mode, interpretation-type and quality-tier types until the profile declares them. |
| `dataset-config.csv` | One row per session (40): figure, sector, figure name, acquisition dates; the optional publication columns (`issued`, `landingPage`, `isReferencedBy`, `downloadURL`, `downloadMediaType`); the assessment columns (`focusMode`, `qualityTier`, `assessmentNote`); and, only for sessions without photos, the exposure columns (`iso`, `fNumber`, `exposureTime` as e.g. `1/20`, `focalLength` in mm). |
| `construct-dataset.sparql` · `construct-photos.sparql` · `construct-assessment.sparql` · `construct-rti.sparql` · `construct-provenance.sparql` | SPARQL Anything CONSTRUCT templates (dataset · photo · assessment · RTI distribution · processing chain). |
| `rupemagna-rti-ontology.ttl` · `catalog-v001.xml` | Application-profile ontology (used by the optional reasoning step) and its catalog. |
| `rdf-plugin/` | C++ RelightLab plugin (`rdfexport.*`, `metadataframe.*`) — emits the provenance JSON. |
| `semRTI-interface.png` | Screenshot of the menu, shown at the top of this README. |
| `sparql-anything*.jar` | SPARQL Anything command-line engine (download separately, any version name). |

---

## Data availability

The survey scope in `dataset-config.csv` and `shared.ttl` is the full campaign: **40 sessions,
11 figures**, and the knowledge graph has all 40 surveys with their assessment. **24 sessions**
were selected and published on Zenodo,
[10.5281/zenodo.21300390](https://doi.org/10.5281/zenodo.21300390), one zip per session
(JPEG, RAW where available, and the RTI model).

This repository ships, for each of the 24 sessions, RelightLab's `info.json` and the plugin's
`*-ptm.json` (in `02-datasets/Rupe Magna/<figure>/<session>/ptm/`), and the knowledge graph of
every run in `03-outputs/knowledge-graph/`. The photos are not in the repository, but their EXIF
metadata is: `02-datasets/Rupe Magna/exif.json` (1,149 records), so *Generate KG* rebuilds the
graph without them (option 2 of the EXIF question). To read the photos again, download the zips
from Zenodo and put each session's JPEGs next to its `ptm/` folder,
in `jpg-export/` when they were developed from RAW, or in `jpg/` for the JPEG-only sessions
(RTI-03, RTI-12, RTI-15, RTI-16, RTI-24). semRTI reads the folder name to know whether a
session has RAF files.

---

## AI usage declaration

> Claude Code (Anthropic) was used to scaffold this repository's INFINITY governance/metadata
> files and to draft parts of this README's compliance sections.

See [`AI_USAGE.md`](AI_USAGE.md) for the full policy on what AI systems may and may not do with
this repository's contents, and [`ai.txt`](ai.txt) for the machine-readable version of the same
policy.

## Citation

If you use this software, please cite it. See [`CITATION.cff`](CITATION.cff) for a machine-readable
citation, kept in sync with the DOI of the latest Zenodo release.

## Repository contents

| File | Purpose |
|---|---|
| [semRTI.command](semRTI.command) | Double-click launcher for the menu on macOS (runs `python3 01-pipeline/semRTI.py`) |
| [LICENSE](LICENSE) | Licence terms (CC BY 4.0) |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to contribute |
| [MAINTAINERS.md](MAINTAINERS.md) | Ownership and roles (Champion, deputy) |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | Behavioural expectations for contributors |
| [CHANGELOG.md](CHANGELOG.md) | Notable changes per release |
| [SECURITY.md](SECURITY.md) | How to report vulnerabilities |
| [SUPPORT.md](SUPPORT.md) | How to request help or report issues |
| [AI_USAGE.md](AI_USAGE.md) / [ai.txt](ai.txt) | AI usage and access policy |
| [codemeta.json](codemeta.json) | Machine-readable software metadata |
| [CITATION.cff](CITATION.cff) | Machine-readable citation |
| [component.md](component.md) | INFINITY Ecosystem component annotation |
| [docs/governance.md](docs/governance.md) | Champion role and decision-making process |
| [docs/release-process.md](docs/release-process.md) | Release, versioning, and Zenodo archival workflow |
| [docs/ethics/](docs/ethics/) | Digital Heritage Ethics Workflow materials |

---

**Author:** Hüseyin Erdoğan · [ORCID 0000-0002-2965-0918](https://orcid.org/0000-0002-2965-0918)
**Affiliation:** Alma Mater Studiorum – Università di Bologna
**License:** [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

## Credits

This project has received funding from the European Union's Horizon Europe research and
innovation programme under grant agreement N. 101233051.
**Version:** 1.0.1 · June 2026
