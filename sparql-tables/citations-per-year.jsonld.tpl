{
  "@context": {
    "@vocab": "http://schema.org/",
    "sh": "http://www.w3.org/ns/shacl#",
    "sqt": "https://w3id.org/sparql-tables#",
    "sqt:openapi": {
      "@type": "@json"
    }
  },
  "@id": "https://w3id.org/fifi/query/citations-per-year",
  "@type": [
    "SoftwareSourceCode",
    "sh:SPARQLExecutable",
    "sh:SPARQLSelectExecutable"
  ],
  "identifier": "citations-per-year",
  "name": "Citations per year",
  "description": "Citations received per year by the facility's publications (the works of the library nodes of its publications catalogue) (one OpenCitations observation per work and citation year), and the number of works cited that year.",
  "keywords": [
    "publication",
    "citation",
    "metric"
  ],
  "programmingLanguage": "SPARQL",
  "encodingFormat": "application/sparql-query",
  "sh:select": "PREFIX schema: <http://schema.org/>\nPREFIX xsd:    <http://www.w3.org/2001/XMLSchema#>\nSELECT ?year (SUM(?n) AS ?citations) (COUNT(DISTINCT ?pub) AS ?works) WHERE {\n  { SELECT DISTINCT ?pub WHERE {\n      ?cat schema:publisher {{FACILITY}} ; schema:additionalType <http://www.wikidata.org/entity/Q55915575> .  # binding FACILITY\n      ?rec schema:includedInDataCatalog ?cat ; schema:mainEntity ?lib . ?lib schema:sameAs/^schema:sameAs ?pub .\n      FILTER NOT EXISTS { ?rec schema:creativeWorkStatus \"Deleted\" }\n      ?pub a schema:ScholarlyArticle .\n  } }\n  ?m a schema:Observation ;\n     schema:observationAbout/schema:sameAs/^schema:sameAs ?pub ;\n     schema:name \"Citation count\" ;\n     schema:observationPeriod ?period ;\n     schema:value ?n .\n  BIND(xsd:integer(SUBSTR(STR(?period), 1, 4)) AS ?year)\n  FILTER(?year >= $from_year)  # if from_year\n  FILTER(?year <= $to_year)  # if to_year\n}\nGROUP BY ?year\nORDER BY ?year\n",
  "sqt:openapi": {
    "operationId": "citations-per-year",
    "summary": "Citations per year",
    "description": "Citations received per year by the facility's publications (the works of the library nodes of its publications catalogue) (one OpenCitations observation per work and citation year), and the number of works cited that year.",
    "tags": [
      "publication",
      "citation",
      "metric"
    ],
    "parameters": [
      {
        "name": "from_year",
        "in": "query",
        "description": "First citation year (included).",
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
        "description": "Last citation year (included).",
        "schema": {
          "type": "integer"
        },
        "x-sqt-filter": {
          "column": "year",
          "op": "<="
        }
      }
    ],
    "responses": {
      "200": {
        "description": "One row per citation year.",
        "content": {
          "application/json": {
            "schema": {
              "type": "array",
              "items": {
                "type": "object",
                "properties": {
                  "year": {
                    "type": "integer"
                  },
                  "citations": {
                    "type": "integer",
                    "format": "int64"
                  },
                  "works": {
                    "type": "integer",
                    "format": "int64"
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
      "@id": "https://w3id.org/fifi/query/citations-per-year/vega-lite",
      "@type": "SoftwareSourceCode",
      "name": "Citations per year of the facility's publications",
      "programmingLanguage": "Vega-Lite",
      "encodingFormat": "application/vnd.vegalite.v5+json",
      "text": "{\"$schema\": \"https://vega.github.io/schema/vega-lite/v5.json\", \"title\": \"Citations per year of the facility's publications\", \"data\": {\"name\": \"results\"}, \"mark\": {\"type\": \"line\", \"point\": true}, \"encoding\": {\"x\": {\"field\": \"year\", \"type\": \"ordinal\", \"title\": \"Citation year\"}, \"y\": {\"field\": \"citations\", \"type\": \"quantitative\", \"title\": \"Citations\"}, \"tooltip\": [{\"field\": \"year\", \"type\": \"ordinal\"}, {\"field\": \"citations\", \"type\": \"quantitative\"}, {\"field\": \"works\", \"type\": \"quantitative\", \"title\": \"Works cited\"}]}}"
    }
  ]
}
