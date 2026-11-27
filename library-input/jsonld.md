# Library input, way A: JSON-LD from the library's DataCatalog

One of the ways a facility library gives its publications to OpenFacility ([README.md](README.md): what OpenFacility needs, and the
other ways). The library serves the library side of the OpenFacility publication pattern itself, as schema.org JSON-LD: its
`DataCatalog`, one library node per record and the records. No CSV and no facility importer are
needed for this part: OpenFacility checks the JSON-LD with the shapes and loads it into the facility's graph. The works
themselves (title, authors, journal) still come from the open bibliographic sources, mapped by the facility that publishes the works.

Status: the format is fixed here and checked by the shapes; there is no generic loader yet. Until there is one, the
facility downloads the JSON-LD and passes it to its build like any other source file.

## How the library serves it

Any way that gives one stable URL is fine:

* an **API endpoint** of the library system (the catalogue IRI itself, with content negotiation
  `Accept: application/ld+json`, or a documented URL such as `…/api/catalogue.jsonld`);
* a **file** the library publishes at a stable URL (a nightly export), or commits to the facility application;
* **embedded** in the library's catalogue landing page (`<script type="application/ld+json">`), as for dataset search
  engines.

A large catalogue may be paged: each page is a JSON-LD document of the same form, holding a part of the library nodes
and records, and the catalogue node in one of them. The library may also serve only the records changed since a day
(`dateModified` ≥ that day) for incremental loads; all the records are then served from time to time, so that OpenFacility
sees which records left.

## What it contains

One JSON-LD document (`"@context": "https://schema.org"`, nodes in `@graph`), as in
[examples/library-catalogue.json](examples/library-catalogue.json) (the rows of the CSV [example.csv](example.csv)):

| Node | `@id` | Holds |
|---|---|---|
| `DataCatalog` | the library publications catalogue IRI | `additionalType` `{"@id": "http://www.wikidata.org/entity/Q55915575"}`, `name`, `description`, `publisher` (the facility ROR, and the library's own ROR when it has one) |
| library node, untyped, one per record | a stable IRI per record | the properties below |
| record of a library node, `Dataset` | the library node IRI + `/record` | `includedInDataCatalog` the catalogue, `mainEntity` the library node, `dateModified`; `creativeWorkStatus` `"Deleted"` for a record the library tagged invalid |

Each library node belongs to the catalogue through its record; the catalogue lists nothing itself. The facility's
publications are the works of these library nodes (OpenFacility rule 14).
The IRIs of the catalogue and the library nodes are the facility's choice: stable IRIs in its namespace,
agreed with the library, which may mint them itself ([openfacility-core catalogue.md](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/catalogue.md)).
A library node IRI stays the same as long as its record exists, also when the record moves to another work. The
record IRI is the only fixed form: the library node IRI + `/record` ([record.md](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/record.md)).
The example uses the names of the OpenFacility core examples (`EXAMPLE-LIB-PUB-CATALOG`, `EXAMPLE-LIB-PUB-<record id>`). The
library's instrument tags, when it has them, are another catalogue (`EXAMPLE-LIB-INSTR-CATALOG`, `additionalType`
Wikidata class Q3099911 scientific instrument), whose aliases belong to it through their records too.

### Library node: the CSV columns as JSON-LD

The same content as a row of the library CSV ([csv.md](csv.md)), so that a library can move from one way to the other:

| CSV column | JSON-LD (path from the library node) | Required |
|---|---|---|
| `library_id` | `identifier`: `PropertyValue`, `propertyID` the catalogue IRI, `value` the record id | yes |
| `doi`, `openalex_id`, `openaire_id`, `semantic_scholar_id` | `sameAs`: exactly one work IRI, `https://doi.org/<doi>` first, else `https://openalex.org/W<id>`, OpenAIRE, `https://www.semanticscholar.org/paper/<40 hex>` ([mapping/publication.md](../mapping/publication.md)) | yes |
| `library_instrument_id` | `about`: the instruments, by `@id` (official instrument IRI, or the IRI of the alias of the library's instrument name) | no |
| `project_id` | `funding`: `Grant`, `@id` the facility's project IRI, `identifier` the code, `funder` the facility | no |
| `dataset_id` | `citation`: the datasets, by their DOI IRI | no |
| `modified` | `dateModified` of the record (`<node>/record`) | yes |
| `status` `invalid` | no library node; its record stays, with `creativeWorkStatus` `"Deleted"` | |
| `status_note` | not served: it stays in the library | |

What the library must not put in the JSON-LD: the work nodes (titles, authors, affiliations: they come from the work's
knowledge graph), `@type` on the library nodes, a record id as an `@id` of a work, personal data.

## Checks

The facility checks the JSON-LD before loading it, from the workspace:

```bash
python openfacility-core/scripts/validate/validate_schemaorg.py --profile openfacility-profile-scholarly <catalogue.json>
```

and builds it with the shapes of the OpenFacility core and of this profile, the facility layer sending its library nodes to
`openfacilitysh:LibraryStatementShape` and `scholsh:LibraryNodeShape` ([shacl/publication.ttl](../shacl/publication.ttl)). The
records of the library nodes that leave the catalogue stay 90 days with `creativeWorkStatus` `"Deleted"`, as with the CSV.
