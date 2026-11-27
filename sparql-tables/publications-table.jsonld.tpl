{
  "@context": {
    "@vocab": "http://schema.org/",
    "sh": "http://www.w3.org/ns/shacl#",
    "sqt": "https://w3id.org/sparql-tables#",
    "sqt:openapi": {
      "@type": "@json"
    }
  },
  "@id": "https://w3id.org/fifi/query/publications-table",
  "@type": [
    "SoftwareSourceCode",
    "sh:SPARQLExecutable",
    "sh:SPARQLSelectExecutable"
  ],
  "identifier": "publications-table",
  "name": "Publications table",
  "description": "One row per publication (schema:ScholarlyArticle or schema:Book, keyed on its @id) with title, date, journal, publisher, linked grants, its authors in a single cell (ordered by numberedPosition), the countries and ROR institutions of their affiliations and the instruments it is about. Optionally only the publications with an author affiliated in one country (any author, or the first author only) or between two years; the facility's publications: the works of the library nodes of its publications catalogues (OpenFacility rule 14), or of one of them. Author order inside 'authors' relies on the ordered subquery, which SPARQL does not guarantee on every store.",
  "keywords": [
    "publications",
    "authors",
    "table"
  ],
  "programmingLanguage": "SPARQL",
  "encodingFormat": "application/sparql-query",
  "sh:select": "PREFIX schema: <http://schema.org/>\nPREFIX xsd:    <http://www.w3.org/2001/XMLSchema#>\nSELECT ?id ?type (SAMPLE(?n) AS ?title) (SAMPLE(?dp) AS ?date_published) (SAMPLE(?y) AS ?year)\n       (SAMPLE(?jn) AS ?journal) (SAMPLE(?jissn) AS ?issn) (SAMPLE(?pn) AS ?publisher)\n       (GROUP_CONCAT(DISTINCT ?gl; separator=\"; \") AS ?grants)\n       ?author_count ?first_author ?authors\n       (GROUP_CONCAT(DISTINCT ?cl; separator=\"; \") AS ?author_countries)\n       (GROUP_CONCAT(DISTINCT ?ol; separator=\"; \") AS ?institutions)\n       (GROUP_CONCAT(DISTINCT STR(?ins); separator=\"; \") AS ?instruments)\nWHERE {\n  {\n    # one row per publication, its authors in numberedPosition order\n    SELECT ?pub ?type (COUNT(DISTINCT ?r) AS ?author_count) (SAMPLE(?first) AS ?first_author)\n           (GROUP_CONCAT(?aname; separator=\"; \") AS ?authors)\n    WHERE {\n      {\n        SELECT ?pub ?type ?r ?pos ?aname ?first WHERE {\n          {\n            # the publications kept, with their schema.org type(s)\n            SELECT ?pub (GROUP_CONCAT(DISTINCT ?tn; separator=\"; \") AS ?type) WHERE {\n              VALUES (?t ?tn) { (schema:ScholarlyArticle \"ScholarlyArticle\") (schema:Book \"Book\") }\n              ?pub a ?t .\n              ?cat schema:publisher {{FACILITY}} ; schema:additionalType <http://www.wikidata.org/entity/Q55915575> .  # binding FACILITY\n              FILTER(?cat = $publications_catalogue)  # if publications_catalogue\n              ?rec schema:includedInDataCatalog ?cat ; schema:mainEntity ?lib . ?lib schema:sameAs/^schema:sameAs ?pub .\n              FILTER NOT EXISTS { ?rec schema:creativeWorkStatus \"Deleted\" }\n              ?pub schema:datePublished ?d .  # if from_year to_year\n              FILTER(xsd:integer(SUBSTR(STR(?d), 1, 4)) >= $from_year)  # if from_year\n              FILTER(xsd:integer(SUBSTR(STR(?d), 1, 4)) <= $to_year)  # if to_year\n              FILTER EXISTS { ?pub schema:creator ?cr . ?cr schema:owner/schema:location $country . FILTER($author_scope = \"any\" || EXISTS { ?cr schema:numberedPosition ?fp . FILTER(?fp = 1) }) }  # if country\n            }\n            GROUP BY ?pub\n            HAVING (BOUND(?pub))  # no row when no publication is kept, on every store\n          }\n          OPTIONAL {\n            ?pub schema:creator ?r . ?r schema:creator ?person .\n            OPTIONAL { ?r schema:numberedPosition ?pos }\n            OPTIONAL { ?person schema:name ?pname }\n            BIND(COALESCE(?pname, \"?\") AS ?aname)\n            BIND(IF(?pos = 1, ?aname, ?none) AS ?first)\n          }\n        }\n        ORDER BY ?pub ?pos\n      }\n    }\n    GROUP BY ?pub ?type\n    HAVING (BOUND(?pub))\n  }\n  BIND(?pub AS ?id)\n  OPTIONAL { ?pub schema:name ?n }\n  OPTIONAL { ?pub schema:datePublished ?date . BIND(STR(?date) AS ?dp) BIND(xsd:integer(SUBSTR(STR(?date), 1, 4)) AS ?y) }\n  OPTIONAL { ?pub schema:isPartOf ?container . OPTIONAL { ?container schema:name ?jn } OPTIONAL { ?container schema:issn ?jissn } }\n  OPTIONAL { ?pub schema:publisher ?p . OPTIONAL { ?p schema:name ?pname2 } BIND(COALESCE(?pname2, STR(?p)) AS ?pn) }\n  OPTIONAL { ?lf schema:sameAs/^schema:sameAs ?pub ; schema:funding ?g . ?g a schema:Grant .\n             OPTIONAL { ?g schema:identifier ?gid } OPTIONAL { ?g schema:name ?gn }\n             BIND(COALESCE(?gid, ?gn, STR(?g)) AS ?gl) }\n  OPTIONAL { ?pub schema:creator/schema:owner/schema:location ?co . ?co a schema:Country .\n             OPTIONAL { ?co schema:name ?con } BIND(COALESCE(?con, STR(?co)) AS ?cl) }\n  OPTIONAL { ?pub schema:creator/schema:owner/schema:parentOrganization ?org .\n             OPTIONAL { ?org schema:name ?orgn } BIND(COALESCE(?orgn, STR(?org)) AS ?ol) }\n  OPTIONAL { ?la schema:sameAs/^schema:sameAs ?pub ; schema:about ?ins }\n}\nGROUP BY ?id ?type ?author_count ?first_author ?authors\nORDER BY DESC(?date_published) ?id\n",
  "sqt:openapi": {
    "operationId": "publications-table",
    "summary": "Publications table",
    "description": "One row per publication (schema:ScholarlyArticle or schema:Book, keyed on its @id) with title, date, journal, publisher, linked grants, its authors in a single cell (ordered by numberedPosition), the countries and ROR institutions of their affiliations and the instruments it is about. Optionally only the publications with an author affiliated in one country (any author, or the first author only) or between two years; the facility's publications: the works of the library nodes of its publications catalogues (OpenFacility rule 14), or of one of them. Author order inside 'authors' relies on the ordered subquery, which SPARQL does not guarantee on every store.",
    "tags": [
      "publications",
      "authors",
      "table"
    ],
    "parameters": [
      {
        "name": "country",
        "in": "query",
        "description": "Keep the publications with an author affiliated in this country (Wikidata IRI), e.g. http://www.wikidata.org/entity/Q142 (France)",
        "schema": {
          "type": "string",
          "format": "uri"
        }
      },
      {
        "name": "author_scope",
        "in": "query",
        "description": "Authors the country applies to: any author, or the first author only.",
        "schema": {
          "type": "string",
          "enum": [
            "any",
            "first"
          ],
          "default": "any"
        }
      },
      {
        "name": "from_year",
        "in": "query",
        "description": "First publication year kept, e.g. 2015",
        "schema": {
          "type": "integer"
        },
        "x-sqt-filter": {
          "column": "year",
          "op": ">="
        }
      },
      {
        "name": "to_year",
        "in": "query",
        "description": "Last publication year kept, e.g. 2025",
        "schema": {
          "type": "integer"
        },
        "x-sqt-filter": {
          "column": "year",
          "op": "<="
        }
      },
      {
        "name": "publications_catalogue",
        "in": "query",
        "description": "Keep only the works of the library nodes of this publications catalogue of the facility (a schema:DataCatalog with schema:additionalType http://www.wikidata.org/entity/Q55915575, e.g. its library); all its publications catalogues by default.",
        "schema": {
          "type": "string",
          "format": "uri"
        }
      }
    ],
    "responses": {
      "200": {
        "description": "One row per publication.",
        "content": {
          "application/json": {
            "schema": {
              "type": "array",
              "items": {
                "type": "object",
                "properties": {
                  "id": {
                    "type": "string",
                    "format": "uri",
                    "description": "@id of the publication (DOI IRI)"
                  },
                  "type": {
                    "type": "string",
                    "description": "ScholarlyArticle, Book, or both, separated by '; '"
                  },
                  "title": {
                    "type": "string"
                  },
                  "date_published": {
                    "type": "string",
                    "description": "YYYY, YYYY-MM or YYYY-MM-DD"
                  },
                  "year": {
                    "type": "integer"
                  },
                  "journal": {
                    "type": "string",
                    "description": "name of the Periodical or Book it is part of"
                  },
                  "issn": {
                    "type": "string"
                  },
                  "publisher": {
                    "type": "string"
                  },
                  "grants": {
                    "type": "string",
                    "description": "identifiers (else names) of the linked schema:Grant, separated by '; '"
                  },
                  "author_count": {
                    "type": "integer",
                    "format": "int64"
                  },
                  "first_author": {
                    "type": "string"
                  },
                  "authors": {
                    "type": "string",
                    "description": "author names in numberedPosition order, separated by '; '"
                  },
                  "author_countries": {
                    "type": "string",
                    "description": "countries of the authors' affiliations, separated by '; '"
                  },
                  "institutions": {
                    "type": "string",
                    "description": "ROR organisations of the authors' affiliations, separated by '; '"
                  },
                  "instruments": {
                    "type": "string",
                    "description": "IRIs of the instruments the publication is about, separated by '; '"
                  }
                }
              }
            }
          }
        }
      }
    }
  },
  "workExample": [
    {
      "@id": "https://w3id.org/fifi/query/publications-table/vega-lite",
      "@type": "SoftwareSourceCode",
      "name": "Publications (first 50)",
      "programmingLanguage": "Vega-Lite",
      "encodingFormat": "application/vnd.vegalite.v5+json",
      "text": "{\"$schema\": \"https://vega.github.io/schema/vega-lite/v5.json\", \"title\": \"Publications (first 50)\", \"data\": {\"name\": \"results\"}, \"transform\": [{\"window\": [{\"op\": \"row_number\", \"as\": \"row\"}]}, {\"filter\": \"datum.row <= 50\"}, {\"fold\": [\"year\", \"title\", \"first_author\", \"author_count\", \"journal\", \"author_countries\", \"grants\"], \"as\": [\"column\", \"value\"]}], \"mark\": {\"type\": \"text\", \"align\": \"left\", \"baseline\": \"middle\", \"limit\": 152, \"dx\": -76}, \"width\": {\"step\": 160}, \"height\": {\"step\": 18}, \"encoding\": {\"x\": {\"field\": \"column\", \"type\": \"nominal\", \"sort\": [\"year\", \"title\", \"first_author\", \"author_count\", \"journal\", \"author_countries\", \"grants\"], \"title\": null, \"axis\": {\"orient\": \"top\", \"labelAngle\": 0, \"labelAlign\": \"left\", \"labelOffset\": -76, \"labelFontWeight\": \"bold\", \"domain\": false, \"ticks\": false}}, \"y\": {\"field\": \"row\", \"type\": \"ordinal\", \"axis\": null}, \"text\": {\"field\": \"value\", \"type\": \"nominal\"}, \"tooltip\": [{\"field\": \"id\", \"type\": \"nominal\"}, {\"field\": \"authors\", \"type\": \"nominal\"}, {\"field\": \"institutions\", \"type\": \"nominal\"}, {\"field\": \"instruments\", \"type\": \"nominal\"}]}, \"config\": {\"view\": {\"stroke\": null}}}"
    }
  ]
}
