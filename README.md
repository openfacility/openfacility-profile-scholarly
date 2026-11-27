# Scholarly: the OpenFacility aspect profile for scholarly publishing

What a publication is when it is scholarly, for any domain whose facilities publish articles: the types (`ScholarlyArticle`, `Chapter`), the work IRIs (DOI, else OpenAlex, OpenAIRE, Semantic Scholar), the containers (`Periodical`, `Book`), conferences (`PublicationEvent`, `EventSeries`), publishers (Crossref members), the open bibliographic sources (OpenAlex enriched by Crossref) and the metrics (Journal Impact Factor, citation counts). The [OpenFacility core](https://github.com/openfacility/openfacility-core/blob/HEAD/README.md) only states the pattern of a publication (one work node, one library node per record of the facility's publications catalogue) for any `schema:CreativeWork`; a facility whose works are reports, theses or software follows the core without this profile.

It names no facility. It is a project of its own (openfacility-profile-scholarly), checked out next to the OpenFacility core projects; a facility lists it in `profiles` of its `facility.json`. [profile.json](profile.json) describes it for the tools (id `scholarly`, role `aspect`, no parent profile but the OpenFacility core, and the one allowed double type `ScholarlyArticle` + `Chapter` in `multi_types`).

| File | What |
|---|---|
| [profile.json](profile.json) | the profile for the tools: id, IRI, role `profile`, parent profiles (none: the OpenFacility core), `multi_types` |
| [profile/scholarly.ttl](profile/scholarly.ttl) | OWL profile and DXPROF `prof:Profile` `https://w3id.org/fifi/profile/scholarly` (`dcterms:type openfacility:Profile`): "Rule N in Scholarly", the classes and properties of scholarly works (terms the core does not declare), and `schol:` nodes (`openfacility:profileOf`) on the core terms |
| [shacl/](shacl/) | `publication.ttl`: scholarly work (on top of `openfacilitysh:PublicationShape`), work IRI schemes of the list members and of the library nodes (`scholsh:LibraryNodeShape`, sent by the facility layer), journal; `metric.ttl`: what journal metrics and citation counts are about |
| [mapping/](mapping/) | [publication.md](mapping/publication.md) (the scholarly work), [journal-metric.md](mapping/journal-metric.md), [citation-metric.md](mapping/citation-metric.md), [examples/](mapping/examples/) |
| [library-input/](library-input/README.md) | what a facility library gives to OpenFacility (publications catalogue, library nodes, records) and the ways to give it: JSON-LD from its `DataCatalog` ([jsonld.md](library-input/jsonld.md)), the library CSV ([csv.md](library-input/csv.md)), or another source mapped to one of them |
| [sparql-tables/](sparql-tables/) | catalogue queries: publications tables, journals, citations per year (`https://w3id.org/fifi/query/<id>`) |
| [skill/](skill/) | `scholarly.md` (wording), `queries.md` (journal metrics, citations) for the SPARQL skill |
| [tests/](tests/) | `test_work_ref_shape.py` (a library node names its work whatever IRIs the library uses): `python -m unittest discover -s tests` |
| [w3id_rules.md](w3id_rules.md) | redirect of the profile IRI |
| [terms.txt](terms.txt) | words of scholarly publishing that the OpenFacility core must not use (`check_layout.py`) |

## Checks

From the workspace, with openfacility-core, openfacility-core-data-places and openfacility-core-data-organizations next to it (the same as [the CI](.github/workflows/ci.yml)):

```bash
python openfacility-core/scripts/validate/validate_schemaorg.py --profile openfacility-profile-scholarly openfacility-profile-scholarly/mapping/examples openfacility-profile-scholarly/library-input/examples
python openfacility-core/scripts/build/build_nquads.py --source scholarly-examples --input openfacility-profile-scholarly/mapping/examples openfacility-profile-scholarly/library-input/examples openfacility-core/mapping/examples/publication-facility.json --shacl openfacility-core/shacl openfacility-profile-scholarly/shacl --shacl-context openfacility-core-data-places/data/administrative-areas openfacility-core-data-places/data/cities openfacility-core-data-organizations/data --out dist/scholarly-examples.nq.gz
python openfacility-core/scripts/validate/check_layout.py --openfacility openfacility-core --profile openfacility-profile-scholarly
```
