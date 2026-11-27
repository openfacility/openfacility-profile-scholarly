# Aspect: scholarly publishing

What a publication is when it is scholarly: articles, book chapters, journals, books, conferences, the open bibliographic sources and the journal and citation metrics. Read it after [scholarly.ttl](scholarly.ttl) (its `schol:rule-*` nodes, "rule N in Scholarly") and before the facility layer. It never names a facility.

## Terms

| Question says | OpenFacility term (SKILL.md, Workflow step 3) |
|---|---|
| publication, paper | the work (J-work of SKILL.md), @id the IRI minted by the publishing facility, `schema:sameAs` its DOI (rule 7 in Scholarly); "the facility's publications" stay J-scope + J-work, with no type filter (OpenFacility rule 14) |
| article (as opposed to a chapter, a book…) | `?pub a schema:ScholarlyArticle` |
| book chapter | `?pub a schema:Chapter` (also a `schema:ScholarlyArticle`) |
| journal | `?pub schema:isPartOf ?j . ?j a schema:Periodical` (@id its ISSN-L portal IRI, `schema:name`, `schema:issn`); `?j` is that IRI itself, so a journal given by IRI is `?pub schema:isPartOf <iri>` (`sameAs` on a journal only leads to a metric provider's node) |
| book, proceedings | `?pub schema:isPartOf ?b . ?b a schema:Book` (`schema:name`, `schema:isbn`) |
| conference, conference series | `?pub schema:publication ?ev . ?ev a schema:PublicationEvent`; its series `?ev schema:superEvent ?series` |
| publisher | `?pub schema:publisher ?p`: a Crossref member IRI (rule 13 in Scholarly), not a ROR organization |
| a metric (impact factor, citations…) | a `schema:Observation` of a metric provider, about the provider's node of the thing measured, which is `schema:sameAs` it (J-observation below); `schema:value` a number |
| impact factor, JIF | J-observation on the journal `?j`, `schema:name "Journal Impact Factor"`, `schema:observationPeriod` the edition year |
| citations, times cited | J-observation on the work through its identifiers (`?pub schema:sameAs ?sharedId`, then `?sharedId` in place of `?x`), `schema:name "Citation count"`, `schema:observationPeriod` the citation year. A work has several identifiers: take `SELECT DISTINCT ?pub ?m ?n` before `SUM(?n)`, or one observation counts once per identifier |
| PubMed, PMC, HAL id | `?pub schema:identifier [ schema:value "pubmed:…" ]` (prefixed values) |
| OpenAlex id of a work | its catalogue-local node `OPENALEX-WORK-W<id>` in the works catalogue of the OpenAlex facility (its skill gives the binding), `schema:sameAs` the DOI |

## Agreed values

* **Metric names**: `Journal Impact Factor`, `Citation count`.
* **Work IRIs**: an IRI minted by the facility that publishes the work, `sameAs` the DOI `https://doi.org/<doi>`, OpenAlex `https://openalex.org/W<id>`, OpenAIRE and Semantic Scholar identifiers. A library node joins its work by an identifier (J-work): `?lib schema:sameAs ?id . ?pub schema:sameAs ?id ; a ?pubType`. The join also reaches the catalogue-local nodes of the bibliographic sources (OpenAlex, Semantic Scholar, OpenAIRE), which are untyped: the type guard keeps the work only.

## Join snippets

```sparql
# J-observation: a metric about ?x (a journal, a dataset DOI, or a work's identifier ?sharedId)
?m schema:observationAbout/schema:sameAs ?x ; schema:name "{METRIC}" ; schema:observationPeriod ?period ; schema:value ?v .
?pub schema:isPartOf ?j . ?j a schema:Periodical .     # the journal of a work (its ISSN-L IRI)
```
