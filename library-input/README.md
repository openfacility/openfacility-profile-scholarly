# Library input: what a facility library gives to OpenFacility, and the ways to give it

A facility's publications enter OpenFacility in two parts ([openfacility-core publication.md](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/publication.md)):
the **works** (title, authors, journal), harvested from open scholarly knowledge graphs (OpenAlex enriched by Crossref), mapped by the
facility that publishes the works, the same for every facility; and what the facility's
**library** says about them. This folder is about the second part. The format the library uses is a choice: what
counts is the graph that comes out of it.

## What OpenFacility needs from a library

The library side of the publication pattern, in the facility's graph:

| What | schema.org | One per |
|---|---|---|
| the library publications catalogue | `DataCatalog`, `additionalType` `http://www.wikidata.org/entity/Q55915575`, `publisher` the facility | library |
| the library instrument catalogue, when the library tags instruments | `DataCatalog`, `additionalType` `http://www.wikidata.org/entity/Q3099911`; its instrument tags are aliases, top-level nodes, each with its record ([openfacility-core catalogue.md](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/catalogue.md)) | library |
| a library node | untyped: `sameAs` the work, `identifier` the record id, `about` the instruments, `funding` the facility's projects, `citation` the datasets | library record |
| its record | `Dataset`, `@id` the library node IRI + `/record`: `includedInDataCatalog` the publications catalogue, `mainEntity` the library node, `dateModified`, `creativeWorkStatus` `"Deleted"` when the record left | library record |

The facility's publications are the works of the library nodes whose records are in its publications catalogue
(OpenFacility rule 14): the record is what puts a library node in the catalogue, and the catalogue lists nothing itself.
The `@id` of the catalogues and the library nodes are the facility's choice: any stable IRI in its
namespace (the OpenFacility core examples use `EXAMPLE-LIB-PUB-CATALOG`, `EXAMPLE-LIB-PUB-<record id>`,
and `EXAMPLE-LIB-INSTR-CATALOG` with its aliases `EXAMPLE-LIB-INSTR-<CODE>`:
a convention, not a rule). Only the record IRI has a fixed form, the library node IRI + `/record`
([openfacility-core record.md](https://github.com/openfacility/openfacility-core/blob/HEAD/mapping/record.md)).

### Fixed by the profile, free for the implementer

What a library gives is compatible with the profile when its graph passes the shapes ([shacl/](../shacl/)). Everything
else is the implementer's choice: an implementation states its own (the IRIs of its catalogues, library nodes and aliases, its file layout).

| Fixed by the profile | Free for the implementer |
|---|---|
| the work a library node names: a DOI IRI, else an OpenAlex, OpenAIRE or Semantic Scholar IRI (or the work IRI), as its one `schema:sameAs` | the `@id` of the catalogues, of the library nodes and of the instrument aliases (e.g. `<CODE>-LIB-PUB-CATALOG`, `<CODE>-LIB-PUB-<record id>`, `<CODE>-LIB-INSTR-<CODE>`) |
| the record id as `schema:identifier` (`PropertyValue`, `propertyID` the publications catalogue) | the spelling of an alias code, the case of a DOI in the work IRI |
| the record: `<library node IRI>/record`, `includedInDataCatalog`, `mainEntity`, `dateModified`, `creativeWorkStatus "Deleted"` for a tombstone | how the record dates are kept (for example a ledger, and tombstones kept for 90 days), the file layout and the CSV file names |
| the kinds of the catalogues: `Q55915575` (publications), `Q3099911` (instruments) | the way the library gives its records (A, B or C below) |

Whatever the way, the same rules hold:

* **Work ids**: a DOI first, else an OpenAlex, OpenAIRE or Semantic Scholar id: open scholarly graphs that give the
  authors and affiliations of the work in one generic way. Any other id (PubMed, HAL, WoS, an internal id) is not a
  work id. Several records may point to one work.
* **The record id is an identifier, never a work `@id`.**
* **No titles, authors or personal data** from the library: they come from the knowledge graph of the work id.
* **Tag, never delete.** A record the library no longer wants in the graph is tagged invalid; its library node leaves
  the graph and its record stays 90 days as a tombstone.
* **Facility values** (instrument names, project codes) are the library's: the facility layer maps them to its IRIs.

## The ways to give it

| Way | The library gives | Who writes the graph | Status |
|---|---|---|---|
| **A. JSON-LD from its DataCatalog**, [jsonld.md](jsonld.md) | the catalogue, library nodes and records as schema.org JSON-LD, from an API endpoint, a file at a stable URL, or embedded in its catalogue page | the library; OpenFacility checks it with the shapes and loads it | format and example ([examples/library-catalogue.json](examples/library-catalogue.json)); no generic loader yet |
| **B. The library CSV**, [csv.md](csv.md) | one CSV export, one row per record ([template.csv](template.csv), [example.csv](example.csv)) | the facility importer | in use; works with a DOI are imported, the other work ids not yet |
| **C. Another source** | what the library system already has: an OAI-PMH endpoint, a database view, a CRIS or repository export, a spreadsheet | the facility: a converter to the graph of A, or to the CSV of B | per facility; the OpenFacility interview skill helps to describe the source and write its mapping |

A is the target when the library can serve it: the library keeps the meaning of its own records, and no export has to
be copied by hand. B is the simplest start, a spreadsheet export is enough. C is any other source; going through the
graph of A or the CSV of B keeps the checks and the import report the same. A library may move from one way to
another without changing the graph: the library node IRIs and record ids stay. The columns of B and the properties of
A map one to one ([jsonld.md](jsonld.md#library-node-the-csv-columns-as-json-ld)).

## How to share it

1. The facility and the library agree on a way, and on the IRIs of the catalogue and the library nodes.
2. The library gives its records in that way: a URL (A), a file (B), or access to its system (C).
3. The facility runs its import and its checks. They give a report: one line per record id, with its status and its
   problems (no work id, an invalid id, a shape violation).
4. The report goes back to the library, to fill missing or invalid ids in its own system.
