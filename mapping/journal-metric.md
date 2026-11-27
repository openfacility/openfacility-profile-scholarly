# Journal metric

Journal metrics (Journal Impact Factor and similar): the metric provider is a catalogue; each journal it measures has a catalogue-local node, `sameAs` the journal, with its record; one `Observation` per journal, metric and edition year, about that node.

* **schema.org type**: `DataCatalog` (the provider), the untyped catalogue-local node of each journal and its record (`Dataset`), `Observation`
* **@id**: IRIs minted by the facility that publishes the catalogue ([patterns §2.3, §2.7](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/patterns.md#2-id-rules)):
  * the provider catalogue `<catalogue>`;
  * the journal's catalogue-local node `<journal node>`, `sameAs` the ISSN-L portal IRI `https://portal.issn.org/resource/ISSN-L/<ISSN-L>` that publications use in `isPartOf` ([publication.md](publication.md)), and its record `<journal node>/record`;
  * the `Observation`s `<journal node>#<key>`, the key the metric and the edition year, e.g. `#jif-2024`.
* **source**: one source graph of the facility that publishes the catalogue. The facility says how its node IRIs are built from the ISSN-L and where the values come from.
* **example**: [examples/journal-metric.json](examples/journal-metric.json)

## Diagram

SOSO graphical notation, see the [legend](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/README.md#legend). The `Periodical` is the journal of a publication (`ScholarlyArticle` → `isPartOf`), described in the sources of the publications; the provider's node only points to it with `sameAs`.

```mermaid
%%{init: {"flowchart": {"curve": "step"}}}%%
flowchart LR
  cat["DataCatalog<br/>metric provider<br/>additionalType Q17004438"]:::dataset
  cat -->|"name"| cat_t1(["Text"]):::literal
  cat -->|"license"| cat_u1(["URL"]):::literal
  cat -->|"publisher"| publ["Organization<br/>ROR"]:::organization
  rec["Dataset<br/>journal node/record"]:::schema -->|"includedInDataCatalog"| cat
  rec -->|"dateModified"| rec_d1(["Date"]):::literal
  rec -->|"mainEntity"| node["(untyped)<br/>journal node"]:::schema
  node -->|"sameAs"| per["Periodical<br/>ISSN-L"]:::schema
  obs["Observation<br/>(IRI &lt;node&gt;#jif-&lt;year&gt;, one per journal, metric and year)"]:::schema -->|"observationAbout"| node
  obs -->|"name,<br/>observationPeriod"| obs_t1(["Text"]):::literal
  obs -->|"observationDate"| obs_d1(["Date"]):::literal
  obs -->|"value"| obs_n1(["Number"]):::literal
  pub["ScholarlyArticle<br/>DOI (publication.md)"]:::publication -->|"isPartOf"| per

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
| `name` | e.g. `Clarivate Journal Citation Reports` | no |
| `license` | licence URL of the metric data | no |
| `publisher` | metric provider, `Organization`, ROR `@id`, `name` | yes |
| **Journal node** (untyped) | | |
| `@id` | `<journal node>` | yes |
| `sameAs` | `{"@id": "https://portal.issn.org/resource/ISSN-L/<ISSN-L>"}` | yes, exactly one |
| **Its record** `Dataset` | | |
| `@id` | `<journal node>/record` | yes |
| `includedInDataCatalog` | `{"@id": "<catalogue>"}` | yes |
| `mainEntity` | `{"@id": "<journal node>"}` | yes |
| `dateModified` | the release day of the latest edition harvested, `YYYY-MM-DD` | yes |
| **Observation** | | |
| `@id` | `<journal node>#jif-<year>` | yes (IRI, pattern) |
| `name` | metric name, e.g. `Journal Impact Factor` | yes (max 1) |
| `value` | JSON number | yes (max 1) |
| `observationPeriod` | edition year, `YYYY` | yes (max 1) |
| `observationDate` | release date, `YYYY-MM-DD` | no (max 1) |
| `observationAbout` | `{"@id": "<journal node>"}` | yes, exactly one |

## Mapping

| Source field | Graph path |
|---|---|
| (constant: licence of the metric data) | catalogue `license` |
| (constant: metric provider, ROR) | catalogue `publisher` |
| the journal's ISSN-L | journal node `@id`, `sameAs.@id`; Observation `@id` (with the key) |
| edition release date | record `dateModified`, Observation `observationDate` |
| (constant: metric name, `Journal Impact Factor`) | Observation `name` |
| the impact factor | Observation `value` |
| edition year | Observation `observationPeriod`, `@id` key |

## Example

[examples/journal-metric.json](examples/journal-metric.json): the provider catalogue, one journal, its record and its 2024 Journal Impact Factor.

## Notes

* The metric belongs to the journal, not to the article. Publications only carry `isPartOf` → `Periodical`; the metric reaches them through the provider's node: `?pub schema:isPartOf ?j . ?node schema:sameAs ?j . ?m schema:observationAbout ?node .`
* The journal itself (name, ISSN) is described by the publications that cite it ([publication.md](publication.md)); the provider's node carries only `sameAs`, so the provider never adds a second description of the `Periodical`.
* Several metrics of one edition (e.g. JIF and 5-year JIF) are Observations of the same node, told apart by `name` and their key (`#jif-2024`, `#jif5-2024`). A new edition adds Observations to the node and changes its record's `dateModified`.
* `value` is a JSON number (`xsd:double` in RDF, so numeric comparisons work). `observationPeriod` and `observationDate` are plain strings, like the other dates.
* Journals without an ISSN-L cannot be joined to publications: leave them out.
* The record is a `schema:Dataset`: dataset queries leave records out (`FILTER NOT EXISTS { ?ds schema:mainEntity [] }`, OpenFacility rule 15). The shapes are in [metric.ttl](../shacl/metric.ttl), shared with the citation counts ([citation-metric.md](citation-metric.md)).
* Several metrics may carry a licence: state the right terms in the catalogue `license`.

## TODO

* Decide whether to add a `measuredProperty` (no IRI for JIF yet; queries filter on `name` meanwhile).
