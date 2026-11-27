# Example queries: scholarly publishing

Queries on an OpenFacility graph that use the scholarly works of this profile: journals and their metrics, citation counts. They follow the core profile (openfacility-core.ttl) and [scholarly.ttl](scholarly.ttl), build on the join snippets of SKILL.md and of [scholarly.md](scholarly.md) (J-observation), and use the same `# binding` lines as the OpenFacility core queries (queries.md). Filter on `schema:ScholarlyArticle` only when the question is about articles. A work with several library records is reached several times, and a work has several identifiers: count or sum on `DISTINCT ?pub`, and on `DISTINCT` observations.

```sparql
PREFIX schema: <http://schema.org/>
```

### Publications by the Journal Impact Factor of their journal

Journal metrics come from a metric provider's catalogue: one observation per journal, metric and edition year, about the provider's node of the journal, which is `schema:sameAs` the journal (the ISSN-L IRI of `schema:isPartOf`). Pick the edition: the question's, or the latest in the graph (the metric source's queries list the editions). A threshold: `FILTER(?jif >= N)`, a number.

```sparql
PREFIX schema: <http://schema.org/>
SELECT ?pub ?journal ?jif WHERE {
  { SELECT DISTINCT ?pub WHERE {
      ?cat a schema:DataCatalog . FILTER(STR(?cat) = {{LIBRARY_CATALOG}})  # binding LIBRARY_CATALOG
      ?rec schema:includedInDataCatalog ?cat ; schema:mainEntity ?lib . ?lib schema:sameAs ?sharedId . ?pub schema:sameAs ?sharedId ; a ?pubType .
      FILTER NOT EXISTS { ?rec schema:creativeWorkStatus "Deleted" }
    } }
  ?pub schema:isPartOf ?j . ?j a schema:Periodical .
  ?m schema:observationAbout/schema:sameAs ?j ;
     schema:name "Journal Impact Factor" ;
     schema:observationPeriod "{YEAR}" ;
     schema:value ?jif .
  OPTIONAL { ?j schema:name ?journal }
}
ORDER BY DESC(?jif)
```

### Citations per year of the publications and datasets

Citation counts: one observation per work and citation year. A dataset is its DOI (one hop: `?m schema:observationAbout/schema:sameAs ?dataset`); an article is the work, `sameAs` that DOI, so it takes a second hop (one hop stops at the DOI IRI, which is not typed). The query takes both. Years without citations are absent.

```sparql
PREFIX schema: <http://schema.org/>
SELECT ?work ?type ?year ?citations WHERE {
  ?m a schema:Observation ;
     schema:observationAbout/schema:sameAs ?doi ;
     schema:name "Citation count" ;
     schema:observationPeriod ?year ;
     schema:value ?citations .
  { ?doi a schema:Dataset . BIND(schema:Dataset AS ?type) BIND(?doi AS ?work) }
  UNION
  { ?work schema:sameAs ?doi ; a schema:ScholarlyArticle . BIND(schema:ScholarlyArticle AS ?type) }
}
ORDER BY ?work ?year
```

### Citations per instrument official IRI (official IRI vs group)

Per official IRI, a publication is `official` when it is linked to the IRI itself, else `group` (`MAX`: "official IRI" > "group"). Aggregate in two steps: one row per (publication, official IRI), and citations summed per publication over its distinct observations, then the outer `SUM`; a publication with no citation counts as 0. Report `group` apart, and never add these rows up into a cross-instrument total: a total over several instruments (a group, a technique, the facility) takes `DISTINCT ?pub` first, then the same citation subquery.

```sparql
PREFIX schema: <http://schema.org/>
SELECT ?doi (SAMPLE(?name) AS ?instrument) (COUNT(?pub) AS ?pubs)
       (SUM(IF(?via = "official IRI", ?c, 0)) AS ?official)
       (SUM(IF(?via = "group", ?c, 0)) AS ?group)
       (SUM(?c) AS ?total) WHERE {
  { SELECT ?pub ?doi (MAX(?v) AS ?via) WHERE {
      { ?pub schema:about ?doi . BIND("official IRI" AS ?v) }
      UNION
      { ?grp a schema:ProductGroup ; schema:hasVariant ?doi . ?pub schema:about ?grp . BIND("group" AS ?v) }
      FILTER(STRSTARTS(STR(?doi), {{INSTRUMENT_PID_PREFIX}}))  # binding INSTRUMENT_PID_PREFIX
    } GROUP BY ?pub ?doi }
  OPTIONAL { SELECT ?pub (SUM(?v) AS ?n) WHERE {
      { SELECT DISTINCT ?pub ?o ?v WHERE {
          ?pub schema:sameAs ?sharedId . ?o schema:observationAbout/schema:sameAs ?sharedId ;
             schema:name "Citation count" ;
             schema:value ?v .
        } }
    } GROUP BY ?pub }
  BIND(COALESCE(?n, 0) AS ?c)
  OPTIONAL { ?doi schema:name ?name }
}
GROUP BY ?doi
ORDER BY DESC(?total)
```

The most cited publications: the same citation subquery over J-scope's `DISTINCT ?pub`, `ORDER BY DESC(?n)`.
