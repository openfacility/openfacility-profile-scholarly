"""scholsh:WorkRefShape: a library node names its work whatever IRI the library gave its own nodes, and not another
library node (shacl/publication.ttl)."""
import os
import unittest

import rdflib
from pyshacl import validate

SHAPES = os.path.join(os.path.dirname(__file__), "..", "shacl", "publication.ttl")
PREFIXES = """
@prefix schema: <http://schema.org/> .
@prefix sh: <http://www.w3.org/ns/shacl#> .
@prefix scholsh: <https://w3id.org/fifi/profile/scholarly/shapes#> .
@prefix ex: <https://example.org/> .
"""
# What the facility layer does: sends its library nodes to scholsh:LibraryNodeShape.
HARNESS = PREFIXES + """
ex:LibraryShape a sh:NodeShape ; sh:targetSubjectsOf schema:sameAs ; sh:node scholsh:LibraryNodeShape .
"""


def library_node(iri, work, rid):
    return f"""
<{iri}> schema:sameAs <{work}> ; schema:identifier [ a schema:PropertyValue ;
    schema:propertyID ex:my-catalogue ; schema:value "{rid}" ] .
<{iri}/record> a schema:Dataset ; schema:mainEntity <{iri}> ; schema:includedInDataCatalog ex:my-catalogue .
"""


def conforms(data):
    shapes = rdflib.Graph().parse(SHAPES, format="turtle").parse(data=HARNESS, format="turtle")
    graph = rdflib.Graph().parse(data=PREFIXES + data, format="turtle")
    return validate(graph, shacl_graph=shapes, advanced=True)[0]


class WorkRef(unittest.TestCase):
    def test_any_library_iri_is_fine(self):
        self.assertTrue(conforms(library_node("https://example.org/record-7", "https://doi.org/10.1/x", 7)))

    def test_library_iri_with_lib_pub_is_fine_too(self):
        self.assertTrue(conforms(library_node("https://example.org/EX-LIB-PUB-7", "https://doi.org/10.1/x", 7)))

    def test_a_library_node_is_not_a_work(self):
        data = library_node("https://example.org/record-1", "https://example.org/record-2", 1) \
            + library_node("https://example.org/record-2", "https://doi.org/10.1/x", 2)
        self.assertFalse(conforms(data))


if __name__ == "__main__":
    unittest.main()
