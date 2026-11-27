# Citation metric

Citation counts per year of publications and datasets: the metric provider is a catalogue; each work it measures has a catalogue-local node, `sameAs` the work DOI, with its record; one `Observation` per work and citation year, about that node.

* **schema.org type**: `DataCatalog` (the provider), the untyped catalogue-local node of each work and its record (`Dataset`), `Observation`
* **@id**: IRIs minted by the facility that publishes the catalogue ([patterns §2.3, §2.7](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/patterns.md#2-id-rules)):
  * the provider catalogue `<catalogue>`;
  * the work's catalogue-local node `<work node>`, `sameAs` the DOI `@id` of the publication ([publication.md](publication.md)) or dataset ([dataset.md](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/dataset.md)), and its record `<work node>/record`;
  * the `Observation`s `<work node>#citations-<year>`.
* **source**: one source graph of the facility that publishes the catalogue. The facility says how its node IRIs are built from the DOI and where the counts come from.
* **example**: [examples/citation-metric.json](examples/citation-metric.json)

## Diagram

SOSO graphical notation, see the [legend](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/README.md#legend). The provider's node points with `sameAs` to the publication or dataset, described in its own source.

```mermaid
%%{init: {"flowchart": {"curve": "step"}}}%%
flowchart LR
  cat["DataCatalog<br/>metric provider<br/>additionalType Q17004438"]:::dataset
  cat -->|"name"| cat_t1(["Text"]):::literal
  cat -->|"license"| cat_u1(["URL"]):::literal
  cat -->|"publisher"| publ["Organization<br/>ROR"]:::organization
  rec["Dataset<br/>work node/record"]:::schema -->|"includedInDataCatalog"| cat
  rec -->|"dateModified"| rec_d1(["Date"]):::literal
  rec -->|"mainEntity"| node["(untyped)<br/>work node"]:::schema
  node -->|"sameAs"| pub["ScholarlyArticle<br/>DOI (publication.md)"]:::publication
  node -->|"sameAs"| ds["Dataset<br/>DOI (dataset.md)"]:::dataset
  obs["Observation<br/>(IRI &lt;node&gt;#citations-&lt;year&gt;, one per citation year)"]:::schema -->|"observationAbout"| node
  obs -->|"name,<br/>observationPeriod"| obs_t1(["Text"]):::literal
  obs -->|"observationDate"| obs_d1(["Date"]):::literal
  obs -->|"value"| obs_n1(["Number"]):::literal

  classDef schema fill:#c7e8ac,stroke:#000,color:#000
  classDef literal fill:#b2d6ef,stroke:#000,color:#000
  classDef external fill:#ffc374,stroke:#000,color:#000
  classDef extLiteral fill:#f9d2de,stroke:#000,color:#000
  classDef individual fill:#ffeca9,stroke:#000,color:#000
  classDef product fill:#c7e8ac,stroke:#0072B2,stroke-width:3px,color:#000
  classDef action fill:#c7e8ac,stroke:#D55E00,stroke-width:3px,color:#000
  classDef grant fill:#c7e8ac,stroke:#E69F00,stroke-width:3px,color:#000
  classDef publication fill:#c7e8ac,stroke:#CC79A7,stroke-width:3px,color:#000
  classDef project fill:#c7e8ac,stroke:#8C564B,stroke-width:3px,color:#000
  classDef dataset fill:#c7e8ac,stroke:#6A3D9A,stroke-width:3px,color:#000
  classDef role fill:#c7e8ac,stroke:#7F7F7F,stroke-width:3px,color:#000
  classDef person fill:#c7e8ac,stroke:#009E73,stroke-width:3px,color:#000
  classDef organization fill:#c7e8ac,stroke:#56B4E9,stroke-width:3px,color:#000
  classDef sample fill:#c7e8ac,stroke:#808000,stroke-width:3px,color:#000
  classDef extProduct fill:#ffc374,stroke:#0072B2,stroke-width:3px,color:#000
  classDef extAction fill:#ffc374,stroke:#D55E00,stroke-width:3px,color:#000
  classDef extDataset fill:#ffc374,stroke:#6A3D9A,stroke-width:3px,color:#000
  classDef extRole fill:#ffc374,stroke:#7F7F7F,stroke-width:3px,color:#000
  classDef extPerson fill:#ffc374,stroke:#009E73,stroke-width:3px,color:#000
  classDef extOrganization fill:#ffc374,stroke:#56B4E9,stroke-width:3px,color:#000
  classDef extSample fill:#ffc374,stroke:#808000,stroke-width:3px,color:#000
```

## Properties

Required = OpenFacility SHACL (openfacility-core `shacl/catalogue.ttl`, `record.ttl`, `metric.ttl`) and this profile ([metric.ttl](../shacl/metric.ttl)).

| Property (path from root) | Value / target | Required |
|---|---|---|
| **Provider catalogue** `DataCatalog` | | |
| `@id` | `<catalogue>` | yes |
| `additionalType` | `{"@id": "http://www.wikidata.org/entity/Q17004438"}` | yes |
| `name` | e.g. `OpenCitations Index` | no |
| `license` | licence URL of the metric data | no |
| `publisher` | metric provider, `Organization`, ROR `@id`, `name` | yes |
| **Work node** (untyped) | | |
| `@id` | `<work node>` | yes |
| `sameAs` | `{"@id": "https://doi.org/<doi>"}`, the DOI `@id` of the publication or dataset | yes, exactly one |
| **Its record** `Dataset` | | |
| `@id` | `<work node>/record` | yes |
| `includedInDataCatalog` | `{"@id": "<catalogue>"}` | yes |
| `mainEntity` | `{"@id": "<work node>"}` | yes |
| `dateModified` | the harvest day the counts last changed, `YYYY-MM-DD` | yes |
| **Observation** | | |
| `@id` | `<work node>#citations-<year>` | yes (IRI, pattern) |
| `name` | `Citation count` | yes (max 1) |
| `value` | JSON integer | yes (max 1) |
| `observationPeriod` | year of the citing works, `YYYY` | yes (max 1) |
| `observationDate` | harvest date, `YYYY-MM-DD` | no (max 1) |
| `observationAbout` | `{"@id": "<work node>"}` | yes, exactly one |

## Mapping

| Source field | Graph path |
|---|---|
| (constant: licence of the metric data) | catalogue `license` |
| (constant: metric provider, ROR) | catalogue `publisher` |
| the cited DOI (lower case) | work node `@id`; Observation `@id` (with the key) |
| (the DOI `@id` of the publication or dataset) | work node `sameAs.@id` |
| (harvest date) | record `dateModified` (when a count changed), Observation `observationDate` |
| (constant: metric name, `Citation count`) | Observation `name` |
| count of the citations whose creation date is in the year | Observation `value` |
| year of the citation creation date | Observation `observationPeriod`, `@id` key |

## Example

[examples/citation-metric.json](examples/citation-metric.json): the provider catalogue, one work, its record and two years.

## Notes

* The count belongs to the work: `?m schema:observationAbout/schema:sameAs ?work ; schema:name "Citation count" ; schema:observationPeriod ?y ; schema:value ?n .` The total is `SUM(?n)` per work. Years without citations have no `Observation`.
* Updating a work replaces all its Observations (same `@id`s, all years). Counts for past years can still grow as the provider adds citations, so they are not snapshots; `observationDate` gives the harvest date, and the record's `dateModified` the day a count last changed.
* The work node carries `sameAs` only: the publication or dataset is described in its own source, so the metric source validates on its own and does not trigger the publication or dataset shapes with a stub node.
* DOI case: `sameAs` must use the `@id` exactly as the publication or dataset record writes it (a facility may write its DOI suffixes in upper case), or the join fails.
* Works without a DOI get no node.
* The record is a `schema:Dataset`: dataset queries leave records out (`FILTER NOT EXISTS { ?ds schema:mainEntity [] }`, OpenFacility rule 15).
* Individual citations (citing → cited) are not modelled: most citing works are not in the graph, so the count is kept. `schema:citation` links can be added later for citing works that are in the graph.
