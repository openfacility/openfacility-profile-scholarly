# Library input, way B: the library CSV

One of the ways a facility library gives its publications to OpenFacility ([README.md](README.md): what OpenFacility needs, and the
other ways). The library exports one CSV; the facility's importer reads it, harvests the works from open scholarly knowledge graphs, and writes
what the library says about each work: the library nodes and their records in the library publications catalogue
([mapping/publication.md](../mapping/publication.md)). It is the simplest way for a library that has no API: a
spreadsheet export is enough. A library that can serve JSON-LD gives the same content directly
([jsonld.md](jsonld.md)); each column below has its JSON-LD property there.

## Format

UTF-8, `;` separator, every field (the header too, empty ones as `""`) in double quotes, one header line, one row per
library record. The quotes keep a `;` inside a DOI (old SICI DOIs end in `…3.0.CO;2-E`) in its field; a `"` inside a field is written `""`
(RFC 4180). Several rows may share a work (several library records of one paper). Multi-values in a cell are separated by `, `.

```
"library_id";"doi";"openalex_id";"openaire_id";"semantic_scholar_id";"library_instrument_id";"project_id";"dataset_id";"modified";"status";"status_note"
```

| Column | Required | Value |
|---|---|---|
| `library_id` | yes | the library record id. It becomes the `schema:identifier` of its library node, **never the `@id` of a work** |
| `doi` | yes (column), empty when unknown | the DOI of the work: `10.x/y`, `doi:10.x/y` or `https://doi.org/10.x/y` |
| `openalex_id` | no | OpenAlex work id, when there is no DOI: `W123…` or `https://openalex.org/W123…` |
| `openaire_id` | no | OpenAIRE Graph research product id, when there is no DOI: `doi_dedup___::<md5>` (optionally `50\|…`) |
| `semantic_scholar_id` | no | Semantic Scholar paperId, when there is no DOI: 40 hex characters, or its `https://www.semanticscholar.org/paper/…` URL |
| `library_instrument_id` | no | the library's instrument names (aliases), mapped by the facility layer |
| `project_id` | no | the facility's project codes |
| `dataset_id` | no | DOIs of the facility's datasets the work uses |
| `modified` | no | `YYYY-MM-DD`, the day the library record last changed. Without it, the importer dates each record by the day its statements change |
| `status` | no | `valid` (the default, also when empty) or `invalid`. An invalid record stays in the CSV and is not imported |
| `status_note` | no | why the record is invalid, free text (e.g. `duplicate of 1001`, `not a facility publication`) |

**Tag, never delete.** A record the library no longer wants in the graph keeps its row and its `library_id`, with
`status` set to `invalid`. Its library node then leaves the graph like a deleted record (its record stays 90 days as
a tombstone, `creativeWorkStatus` `"Deleted"`), and its history stays in the CSV. A facility may keep extra bookkeeping columns of its own: its importer
names them, and they are dropped; any other unknown column is an error.

Only these schemes identify a work: a DOI first, else OpenAlex, OpenAIRE or Semantic Scholar. They are open
scholarly knowledge graphs that give the authors and affiliations of the work in one generic way. Any other id
(PubMed, HAL, WoS, an internal id) is not a work id: leave the id columns empty.

No titles, authors or personal data: they come from the knowledge graph of the work id.

Example ([example.csv](example.csv), header only: [template.csv](template.csv)):

```
"library_id";"doi";"openalex_id";"openaire_id";"semantic_scholar_id";"library_instrument_id";"project_id";"dataset_id";"modified";"status";"status_note"
"1001";"10.0000/example-article-0001";"";"";"";"xx01";"XX-0001";"10.0000/example-dataset-0001";"2026-09-30";"valid";""
"1002";"https://doi.org/10.0000/example-article-0001";"";"";"";"xx02";"";"";"";"";""
"1003";"";"W4385721234";"";"";"xx03";"";"";"";"";""
"1004";"";"";"";"0f40b1f08821e22e859c6050916cec3667778613";"xx04";"";"";"";"";""
"1005";"";"";"";"";"";"";"";"";"";""
"1006";"10.0000/example-article-0002";"";"";"";"";"";"";"2026-10-01";"invalid";"not a facility publication"
```

## What happens to a row

| Status | Row | Result |
|---|---|---|
| `doi` | has a DOI | imported: the work (shared), and the library node of the record with its record (facility graph) |
| `deferred-no-doi` | no DOI, an OpenAlex / OpenAIRE / Semantic Scholar id | not imported yet: those importers do not exist yet |
| `ignored-no-id` | no usable work id | not imported |
| `ignored-invalid` | `status` is `invalid` | not imported; the row stays in the CSV, its library node leaves the graph |

A value that is not a valid id (a malformed DOI, an OpenAlex id that is not `W…`) is dropped and listed in the
report's `problems` column; the row then falls to the next id it has.

In the graph, a work @id is its DOI (later also its OpenAlex, OpenAIRE or Semantic Scholar IRI). Each library record
is a library node of its own (its IRI is the facility's choice, built by its importer from the `library_id`; below,
the form of the OpenFacility core examples), `sameAs` the work, with the record id as a
`PropertyValue` (`propertyID` the IRI of the facility's library publications catalogue, `DataCatalog`) and what the row states
([mapping/publication.md](../mapping/publication.md)):

```json
{"@id": "https://w3id.org/example/EXAMPLE-LIB-PUB-1001",
 "sameAs": {"@id": "https://doi.org/10.0000/example-article-0001"},
 "identifier": {"@type": "PropertyValue", "propertyID": "https://w3id.org/example/EXAMPLE-LIB-PUB-CATALOG", "value": "1001"},
 "about": [{"@id": "https://doi.org/10.0000/example-instr-0001"}],
 "funding": [{"@type": "Grant", "@id": "https://w3id.org/example/EXAMPLE-GRANT-XX-0001"}]}
```

Each library node has a record (`…/record`, [mapping/record.md](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/record.md)): `dateModified` the `modified`
column, else the day the row's statements last changed; a record that left the CSV keeps its record for 90 days with
`creativeWorkStatus` `"Deleted"`. The record puts the library node in the library publications catalogue
(`includedInDataCatalog`): the facility's publications are the works of these library nodes. When the library moves
a record to another DOI, only its `sameAs` changes.

## How to share it

1. The library exports the CSV in this format.
2. The facility commits it to its facility application, as `publication-input/<facility>-library.csv`
   (or keeps it at a stable URL and downloads it before the import).
3. The facility runs its importer. It writes the works, the library nodes and their records, and a
   report: one row per `library_id` with its status and problems.
4. The report goes back to the library, to fill missing or invalid ids.

The facility importer maps `library_instrument_id`, `project_id` and `dataset_id` to its own IRIs: these values are facility
specific. An older export with other column names can be read by an importer that renames its columns.
