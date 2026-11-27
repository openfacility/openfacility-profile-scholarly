# Scholarly publication

A scholarly publication follows the OpenFacility publication pattern ([openfacility-core publication.md](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/publication.md)): one work node, one library node per record of the facility's publications catalogue. This doc says what the work is when it is scholarly: its types, its `@id` schemes, its container (journal, book, conference), its publisher and its identifiers. Where each field comes from is the mapping of the facility that publishes the work.

* **schema.org type**: `ScholarlyArticle` (always), plus `Chapter` for book chapters: the one node with two schema.org types (`multi_types` in [profile.json](../profile.json), read by `validate_schemaorg.py --profile`)
* **@id**: an IRI minted by the facility that publishes the work (the same IRI for every facility that reads it), `sameAs` the identifiers the work carries: the DOI `https://doi.org/<doi>`, the OpenAlex `https://openalex.org/W<id>`, OpenAIRE `https://explore.openaire.eu/search/result?id=<id>` and Semantic Scholar `https://www.semanticscholar.org/paper/<40 hex>` IRIs: open scholarly graphs with author metadata. A work without a DOI is a work like any other. Other schemes are ignored
* **source**: the facility that publishes the work maps it from open bibliographic sources (e.g. OpenAlex, OpenAIRE, Semantic Scholar, Crossref); the library nodes and their records come from the facility library, in one of the ways of [library-input](../library-input/README.md) (JSON-LD from its `DataCatalog`, the library CSV, or another source)
* **example**: the library nodes and their records: openfacility-core `mapping/examples/publication-facility.json`; the work itself is exemplified by the facility that publishes it
* **shapes**: [publication.ttl](../shacl/publication.ttl): `scholsh:ScholarlyArticleShape` (on top of `openfacilitysh:PublicationShape`), `scholsh:LibraryNodeShape` (how a library node names its work), `scholsh:PeriodicalShape`

| Other ids | `@id` form | Used for |
|---|---|---|
| OpenAlex author | `https://openalex.org/authors/<id>` | person in publications |
| Crossref member | `https://api.crossref.org/members/<id>` | publisher |
| ISSN-L | `https://portal.issn.org/resource/ISSN-L/<issn>` | journal |
| ISSN | `https://portal.issn.org/resource/ISSN/<issn>` | conference series |

## Diagram

SOSO graphical notation, see the openfacility-core [legend](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/README.md#legend). The library node and its record are as in openfacility-core; `Book` and `PublicationEvent` are used for chapters and conference papers, `Periodical` for journal articles.

```mermaid
%%{init: {"flowchart": {"curve": "step"}}}%%
flowchart LR
  lib["(untyped)<br/>EXAMPLE-LIB-PUB-*<br/>library record (openfacility-core)"]:::schema
  lib -->|"sameAs"| pub
  rec["Dataset<br/>EXAMPLE-LIB-PUB-*/record (openfacility-core)"]:::schema
  rec -->|"mainEntity"| lib
  rec -->|"includedInDataCatalog"| cat["DataCatalog<br/>EXAMPLE-LIB-PUB-CATALOG<br/>additionalType Q55915575"]:::schema

  pub["ScholarlyArticle<br/>DOI"]:::publication
  ch["Chapter<br/>(book chapters)"]:::schema
  ch <-.->|"rdf:type (multi-typing)"| pub
  pub -->|"name,<br/>headline,<br/>abstract,<br/>pageStart,<br/>pageEnd"| pub_t1(["Text"]):::literal
  pub -->|"url"| pub_u1(["URL"]):::literal
  pub -->|"datePublished"| pub_d1(["Date"]):::literal
  pub -->|"identifier"| pv["PropertyValue<br/>PubMed, PMC, HAL, WoS, …"]:::schema
  pv -->|"propertyID,<br/>url"| pv_u1(["URL"]):::literal
  pv -->|"value"| pv_t1(["Text"]):::literal

  pub -->|"isPartOf"| per["Periodical<br/>ISSN-L"]:::schema
  per -->|"name,<br/>issn"| per_t1(["Text"]):::literal
  wosj["(untyped)<br/>journal metric node<br/>(journal-metric.md)"]:::schema -->|"sameAs"| per
  obs["Observation<br/>journal metric"]:::schema -->|"observationAbout"| wosj
  ocw["(untyped)<br/>citation metric node<br/>(citation-metric.md)"]:::schema -->|"sameAs"| pub
  cit["Observation<br/>citation count"]:::schema -->|"observationAbout"| ocw
  pub -->|"isPartOf"| book["Book<br/>DOI"]:::schema
  book -->|"name,<br/>isbn"| book_t1(["Text"]):::literal
  book -->|"publisher"| bpub["Organization"]:::organization
  pub -->|"publication"| ev["PublicationEvent"]:::schema
  ev -->|"name"| ev_t1(["Text"]):::literal
  ev -->|"startDate,<br/>endDate"| ev_d1(["Date"]):::literal
  ev -->|"location"| place["Place<br/>(blank)"]:::schema
  ev -->|"superEvent"| series["EventSeries<br/>ISSN"]:::schema
  series -->|"name"| series_t1(["Text"]):::literal
  place -->|"name,<br/>address"| place_t1(["Text"]):::literal
  place -->|"containedInPlace"| city["City<br/>GeoNames"]:::schema

  pub -->|"publisher"| publ["Organization<br/>Crossref member"]:::organization

  pub -->|"creator"| role["OrganizationRole"]:::role
  role -->|"numberedPosition"| role_i1(["Integer"]):::literal
  role -->|"owner<br/>(one per raw string)"| owner["Organization<br/>(affiliation in this paper)"]:::organization
  owner -->|"parentOrganization"| aff["Organization<br/>ROR"]:::organization
  role -->|"creator"| person["Person<br/>OpenAlex author"]:::person

  classDef schema fill:#c7e8ac,stroke:#000,color:#000
  classDef literal fill:#b2d6ef,stroke:#000,color:#000
  classDef publication fill:#c7e8ac,stroke:#CC79A7,stroke-width:3px,color:#000
  classDef role fill:#c7e8ac,stroke:#7F7F7F,stroke-width:3px,color:#000
  classDef person fill:#c7e8ac,stroke:#009E73,stroke-width:3px,color:#000
  classDef organization fill:#c7e8ac,stroke:#56B4E9,stroke-width:3px,color:#000
```

## Library input

The library nodes and their records (the publications catalogue) come from the facility library. It gives them in one of the ways of [library-input/README.md](../library-input/README.md): JSON-LD served by its `DataCatalog` (an API endpoint, a file at a stable URL: [jsonld.md](../library-input/jsonld.md), example [library-catalogue.json](../library-input/examples/library-catalogue.json)), the library CSV read with `publication_csv.py` ([csv.md](../library-input/csv.md): columns and row statuses `doi`, `deferred-no-doi`, `ignored-no-id`, `ignored-invalid`), or another source the facility maps to one of them. In every way a record is tagged invalid, never deleted, and the `dateModified` of the record of each library node comes from the library. The import report goes back to the library.

## Properties

The properties of every work (title, date, authors, identifiers, the forbidden `about` / `funding` / `sameAs`) and of the library nodes are in openfacility-core publication.md. A scholarly work adds:

### Work: type and pages

| Property (path from root) | Value / target | Required |
|---|---|---|
| `@id` | IRI minted by the publishing facility | yes (IRI) |
| `@type` | `ScholarlyArticle`, plus `Chapter` for book chapters | yes |
| `pageStart`, `pageEnd` | pages, strings | no |
| `identifier[]` | PubMed, PMC, HAL, WoS, ISTEX, PANIST, ADS (`PropertyValue`, `value` `<prefix>:<id>`) | `value`: yes |

### Work: container

| Property (path from root) | Value / target | Required |
|---|---|---|
| `isPartOf` | `Periodical` (journal) or `Book` (chapters, proceedings) | no (max 1) |
| `isPartOf.@id` | journal: ISSN-L portal IRI `https://portal.issn.org/resource/ISSN-L/<issn>`; book: its DOI | no |
| `isPartOf.name`, `isPartOf.issn` | journal title, ISSN | no |
| `isPartOf.name`, `isPartOf.isbn`, `isPartOf.publisher` | book title, ISBN, publisher (`Organization`) | no |
| `publication` | `PublicationEvent` (conference): `name`, `startDate`, `endDate` | no |
| `publication.superEvent` | `EventSeries` (the conference series): `@id` the ISSN portal IRI `https://portal.issn.org/resource/ISSN/<issn>`, `name` | no |
| `publication.location` | blank `Place`: venue `name`, `address` text, `containedInPlace` the GeoNames `City` (openfacility-core place.md) | `containedInPlace`: yes |

### Work: publisher and authors

| Property (path from root) | Value / target | Required |
|---|---|---|
| `publisher` | `Organization`, `@id` Crossref member IRI `https://api.crossref.org/members/<id>`, `name` | no (max 1) |
| `creator[].creator` | `Person`: `@id` OpenAlex author IRI, or blank with names only | yes, exactly one (in a role) |

## Notes

* **Filter** the scholarly corpus on `ScholarlyArticle`; the facility's publications stay the works of the library nodes of its publications catalogue (OpenFacility rule 14).
* **Record without a DOI**: its library node is `sameAs` the OpenAlex, OpenAIRE or Semantic Scholar IRI of the row; the work is fetched by that id and gets an IRI like any other. Other PIDs (PubMed, PMC, HAL, …) stay in `identifier[]` of the work.
* **Metrics** are not in the work: each metric provider is a catalogue whose catalogue-local node of the measured item is `sameAs` its PID: journal metrics are about the provider's node of the journal, `sameAs` the `Periodical` ISSN-L `@id` ([journal-metric.md](journal-metric.md)); citation counts are about the provider's node of the work, `sameAs` the work DOI ([citation-metric.md](citation-metric.md)).
* **Facility layer**: send the library nodes to `scholsh:LibraryNodeShape` next to `openfacilitysh:LibraryStatementShape` (`sh:node`), so that their `sameAs` is a scholarly work reference (`scholsh:WorkRefShape`: a DOI, or an OpenAlex, OpenAIRE or Semantic Scholar IRI, or the IRI of the work). The work of a library node is the node that carries the same identifier: `?lib schema:sameAs ?id . ?pub schema:sameAs ?id`.

## TODO

* Decide on the `Periodical.@id` strategy (`urn:issn:` or ISSN-L portal URL), the `Book.@id` strategy (DOI, OpenLibrary or `urn:isbn:`) and the `PublicationEvent.@id` strategy.
* `propertyID` is always `https://registry.identifiers.org/registry/<prefix>`. `pubmed`, `pmc`, `hal` and `orcid` exist in the registry; `wos`, `istex`, `panist` and `ads` do not exist yet and are placeholders. Confirm the URL patterns for these.
* OpenAIRE IRI form (the shapes accept `https://explore.openaire.eu/search/result?id=…` for now).
* OpenAlex / OpenAIRE / Semantic Scholar importers for rows without a DOI.
