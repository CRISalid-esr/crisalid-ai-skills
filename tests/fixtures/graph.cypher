CREATE (p:Person {uid: 'local-jdurand@univ-domain.edu', display_name: 'Jeannette Durand', display_name_variants: [], external: false})

CREATE (i1:AgentIdentifier {type: 'local', value: 'jdurand@univ-domain.edu'})
CREATE (i2:AgentIdentifier {type: 'idref', value: '012345678'})
CREATE (i3:AgentIdentifier {type: 'orcid', value: '0000-0001-2345-6789'})

MERGE (p)-[:HAS_IDENTIFIER]->(i1)
MERGE (p)-[:HAS_IDENTIFIER]->(i2)
MERGE (p)-[:HAS_IDENTIFIER]->(i3)

CREATE (rs:OrganizationUnit:Unit:ResearchUnit {uid: 'local-ru-123456', generic_type: 'unit', national_type: 'UMR', external: false})
CREATE (rsi1:AgentIdentifier {type: 'local', value: '123456'})
CREATE (rs_ll:Literal {language: 'fr', value: 'Laboratoire de recherche en astrophysique', type: 'organization_long_label'})
CREATE (rs_sl:Literal {language: 'fr', value: 'LRA', type: 'organization_short_label'})

MERGE (rs)-[:HAS_IDENTIFIER]->(rsi1)
MERGE (rs)-[:HAS_LONG_LABEL]->(rs_ll)
MERGE (rs)-[:HAS_SHORT_LABEL]->(rs_sl)

MERGE (p)-[:MEMBER_OF]->(rs)

CREATE (inst:OrganizationUnit:Institution {uid: 'local-inst-234567', generic_type: 'institution', national_type: 'UNIV', external: false})
CREATE (ini1:AgentIdentifier {type: 'UAI', value: '02345'})
CREATE (inst_ll:Literal {language: 'fr', value: 'Université de Paris', type: 'organization_long_label'})

MERGE (inst)-[:HAS_IDENTIFIER]->(ini1)
MERGE (inst)-[:HAS_LONG_LABEL]->(inst_ll)

MERGE (p)-[:EMPLOYED_AT {position_code: 'PR'}]->(inst)
MERGE (rs)-[:MEMBER_OF {position: 'main_supervision'}]->(inst)

CREATE (c1:Concept {uid: 'http://www.idref.fr/02734004x/id', uri: 'http://www.idref.fr/02734004x/id'})
CREATE (c1pl1:Literal {value: 'Analyse des données', language: 'fr', type: 'concept_pref_label'})

MERGE (c1)-[:HAS_PREF_LABEL]->(c1pl1)

CREATE (c2:Concept {uid: 'http://www.idref.fr/027818055/id', uri: 'http://www.idref.fr/027818055/id'})
CREATE (c2pl1:Literal {language: 'fr', value: 'Matière interstellaire', type: 'concept_pref_label'})
CREATE (c2al1:Literal {value: 'Milieu interstellaire', language: 'fr', type: 'concept_alt_label'})

MERGE (c2)-[:HAS_PREF_LABEL]->(c2pl1)
MERGE (c2)-[:HAS_ALT_LABEL]->(c2al1)

CREATE (c3:Concept {uid: 'http://www.wikidata.org/entity/Q210521', uri: 'http://www.wikidata.org/entity/Q210521'})
CREATE (c3pl1:Literal {language: 'fr', value: 'résolution numérique', type: 'concept_pref_label'})
CREATE (c3pl2:Literal {language: 'en', value: 'image resolution', type: 'concept_pref_label'})
CREATE (c3pl3:Literal {language: 'ul', value: 'image resolution (undetermined)', type: 'concept_pref_label'})

CREATE (c3al1:Literal {language: 'en', value: 'pixel count', type: 'concept_alt_label'})
CREATE (c3al2:Literal {language: 'en', value: 'resolution', type: 'concept_alt_label'})

MERGE (c3)-[:HAS_PREF_LABEL]->(c3pl1)
MERGE (c3)-[:HAS_PREF_LABEL]->(c3pl2)
MERGE (c3)-[:HAS_PREF_LABEL]->(c3pl3)
MERGE (c3)-[:HAS_ALT_LABEL]->(c3al1)
MERGE (c3)-[:HAS_ALT_LABEL]->(c3al2)


CREATE (pi1:PublicationIdentifier {type: 'doi', value: '10.3847/1538-4357/ad0cc0'})
CREATE (pi2:PublicationIdentifier {type: 'uri', value: null})

CREATE (pn1:PersonName)
CREATE (pn1fn:Literal {language: 'fr', value: 'Jeannette'})
CREATE (pn1ln:Literal {language: 'fr', value: 'Durand'})

MERGE (pn1)-[:HAS_FIRST_NAME]->(pn1fn)
MERGE (pn1)-[:HAS_LAST_NAME]->(pn1ln)

CREATE (pn2:PersonName)
CREATE (pn2fn:Literal {language: 'fr', value: 'Jeannette'})
CREATE (pn2ln:Literal {language: 'fr', value: 'Dupont'})

MERGE (pn2)-[:HAS_FIRST_NAME]->(pn2fn)
MERGE (pn2)-[:HAS_LAST_NAME]->(pn2ln)

MERGE (p)-[:HAS_NAME]->(pn1)
MERGE (p)-[:HAS_NAME]->(pn2)

CREATE(t1:Literal {language: 'en',
                   value:    'All We Are Is Dust in the WIM: Constraints on Dust Properties in the Milky Way’s Warm Ionized Medium'})
CREATE(t2:Literal {language: 'fr',
                   value:    'Nous ne sommes que de la poussière dans le WIM : contraintes sur les propriétés de la poussière dans le milieu ionisé chaud de la Voie Lactée'})


CREATE (j1:SourceJournal {
  uid:               'scanr-0004-637X-1538-4357-the_astrophysical_journal-american_astronomical_society-ScanR',
  publisher:         'American Astronomical Society',
  titles:            ['The Astrophysical Journal'],
  source:            'ScanR',
  source_identifier: '0004-637X-1538-4357-the_astrophysical_journal-american_astronomical_society-ScanR'
})


CREATE (ji1:JournalIdentifier {type: 'issn', value: '0004-637X', format: 'Print'})
CREATE (ji2:JournalIdentifier {type: 'issn', value: '1538-4357', format: 'Online'})
CREATE (ji3:JournalIdentifier {type: 'issn', value: '3478-4357'})

MERGE (j1)-[:HAS_IDENTIFIER]->(ji1)
MERGE (j1)-[:HAS_IDENTIFIER]->(ji2)
MERGE (j1)-[:HAS_IDENTIFIER]->(ji3)

CREATE (si:SourceIssue {
  number:            [],
  source:            'ScanR',
  titles:            [],
  source_identifier: 'the_astrophysical_journal-ScanR'
})

MERGE (si)-[:ISSUED_BY]->(j1)

CREATE (sp1:SourcePerson {
  uid:               'hal-123456',
  name:              'Marie Dupuis',
  source:            'hal',
  source_identifier: '123456'
})

CREATE (sc1:SourceContribution {
  role: 'AUTHOR'
})

CREATE (sp2:SourcePerson {
  uid:               'hal-987654',
  name:              'Laurent Dupond',
  source:            'hal',
  source_identifier: '987654'
})

CREATE (sc2:SourceContribution {
  role: 'THESIS-DIRECTOR'
})

MERGE (sc1)-[:CONTRIBUTOR]->(sp1)
MERGE (sc2)-[:CONTRIBUTOR]->(sp2)

CREATE (s1:SourceRecord {
  issued:            '2012-09-19T00:00:00Z',
  document_types:    ['Book', 'Document'],
  harvester:         'ScanR',
  url:               'https://scanr.enseignementsup-recherche.gouv.fr/publications/10.3847/1538-4357/ad0cc0',
  uid:               'scanr-doi10.3847/1538-4357/ad0cc0',
  source_identifier: 'doi10.3847/1538-4357/ad0cc0'
})

MERGE (s1)-[:HAS_TITLE]->(t1)
MERGE (s1)-[:HAS_TITLE]->(t2)
MERGE (s1)-[:HAS_SUBJECT]->(c1)
MERGE (s1)-[:HAS_SUBJECT]->(c2)
MERGE (s1)-[:HAS_SUBJECT]->(c3)
MERGE (s1)-[:HAS_IDENTIFIER]->(pi1)
MERGE (s1)-[:HAS_IDENTIFIER]->(pi2)
MERGE (s1)-[:PUBLISHED_IN]->(si)
MERGE (s1)-[:HARVESTED_FOR]->(p)
MERGE (s1)-[:HAS_CONTRIBUTION]->(sc1)
MERGE (s1)-[:HAS_CONTRIBUTION]->(sc2)


CREATE (s2:SourceRecord {
  harvester:            'HAL',
  url:                  'https://hal.science/hal-04234567',
  uid:                  'hal-hal-04234567',
  source_identifier:    'hal-04234567',
  hal_collection_codes: ['astronomy', 'cosmology'],
  hal_submit_type:      'file'
})
MERGE (s2)-[:HARVESTED_FOR]->(p)

CREATE (doc:Document {uid:                    'doc1',
                      document_type:          'JournalArticle',
                      publication_date:       '2012-09-19',
                      publication_date_start: '2012-09-19T00:00:00Z',
                      publication_date_end:   '2012-09-19T23:59:59Z',
                      upw_oa_status:          'gold',
                      oa_status:              'green'})
CREATE(title1:Literal {language: 'en',
                       value:    'All We Are Is Dust in the WIM: Constraints on Dust Properties in the Milky Way’s Warm Ionized Medium'})
CREATE(title2:Literal {language: 'fr',
                       value:    'Nous ne sommes que de la poussière dans le WIM : contraintes sur les propriétés de la poussière dans le milieu ionisé chaud de la Voie Lactée'})
CREATE(abstract1:TextLiteral {language: 'en',
                              value:    'A detailed abstract of the document in English.'})
CREATE(abstract2:TextLiteral {language: 'ul',
                              value:    'A detailed abstract of the document in an undetermined language.'})
CREATE (doc)-[:HAS_TITLE]->(title1)
CREATE (doc)-[:HAS_TITLE]->(title2)
CREATE (doc)-[:HAS_ABSTRACT]->(abstract1)
CREATE (doc)-[:HAS_ABSTRACT]->(abstract2)
CREATE (doc)-[:HAS_SUBJECT]->(c1)
CREATE (doc)-[:HAS_SUBJECT]->(c2)
CREATE (doc)-[:HAS_SUBJECT]->(c3)
CREATE (doc)-[:RECORDED_BY]->(s1)
CREATE (doc)-[:RECORDED_BY]->(s2)

CREATE(j:Journal {uid: 'journal-0004-637X', issn_l: '0004-637X', publisher: 'American Astronomical Society', titles: [
  'The Astrophysical Journal']})

MERGE (j)-[:HAS_IDENTIFIER]->(ji1)
MERGE (j)-[:HAS_IDENTIFIER]->(ji2)
MERGE (j)-[:HAS_IDENTIFIER]->(ji3)

CREATE (doc)-[:PUBLISHED_IN {volume: '823', issue: '1', pages: '1–20'}]->(j)

// --- Authority organizations (Root + States) ---

// Shared identifiers
CREATE (ao_ror:AgentIdentifier {type: 'ror', value: 'https://ror.org/000000000'})
CREATE (ao_idref:AgentIdentifier {type: 'idref', value: '123456789'})
CREATE (ao_hal_1:AgentIdentifier {type: 'hal', value: '2001'})
CREATE (ao_hal_2:AgentIdentifier {type: 'hal', value: '2002'})

// Root
CREATE (ao_root:AuthorityOrganization:AuthorityOrganizationRoot {
  uid:                      'ao-root-1',
  display_names:            ['Université Anonyme'],
  source_organization_uids: ['hal-2001', 'hal-2002']
})

// Two states attached to root
CREATE (ao_state_1:AuthorityOrganization:AuthorityOrganizationState {
  uid:                      'ao-state-1',
  display_names:            ['Université Anonyme'],
  source_organization_uids: ['hal-2001']
})

CREATE (ao_state_2:AuthorityOrganization:AuthorityOrganizationState {
  uid:                      'ao-state-2',
  display_names:            ['Université Anonyme'],
  source_organization_uids: ['hal-2002']
})

// Attach states to root
MERGE (ao_root)-[:HAS_STATES]->(ao_state_1)
MERGE (ao_root)-[:HAS_STATES]->(ao_state_2)

// Identifiers:
// - states each have their own hal + common idref
// - root has only the common identifier(s) you want (here: ror)
MERGE (ao_state_1)-[:HAS_IDENTIFIER]->(ao_hal_1)
MERGE (ao_state_1)-[:HAS_IDENTIFIER]->(ao_idref)

MERGE (ao_state_2)-[:HAS_IDENTIFIER]->(ao_hal_2)
MERGE (ao_state_2)-[:HAS_IDENTIFIER]->(ao_idref)

MERGE (ao_root)-[:HAS_IDENTIFIER]->(ao_ror)

// --- Contributions (Document-side) ---
CREATE (c_doc_1:Contribution {uid: 'contrib-1', roles: ['AUTHOR']})
CREATE (c_doc_2:Contribution {uid: 'contrib-2', roles: ['AUTHOR']})

// Link doc -> contributions
MERGE (doc)-[:HAS_CONTRIBUTION]->(c_doc_1)
MERGE (doc)-[:HAS_CONTRIBUTION]->(c_doc_2)

// Link person -> contributions
MERGE (p)-[:HAS_CONTRIBUTION]->(c_doc_1)
MERGE (p)-[:HAS_CONTRIBUTION]->(c_doc_2)

// Affiliations:
// - contribution 1 attached to a STATE
// - contribution 2 attached to a ROOT
MERGE (c_doc_1)-[:HAS_AFFILIATION_STATEMENT]->(ao_state_1)
MERGE (c_doc_2)-[:HAS_AFFILIATION_STATEMENT]->(ao_root)

// --- Legacy pseudo-concept (free-form keyword, no URI, single pref label, no alt label) ---
CREATE (c4:Concept {uid: 'keyword:open-access'})
CREATE (c4pl1:Literal {value: 'Open access', language: 'en', type: 'concept_pref_label'})
MERGE (c4)-[:HAS_PREF_LABEL]->(c4pl1)
WITH c4
MATCH (doc:Document {uid: 'doc1'})
CREATE (doc)-[:HAS_SUBJECT]->(c4)

// --- Co-author for doc1 ---
WITH doc
MATCH (ao_s1:AuthorityOrganizationState {uid: 'ao-state-1'})
CREATE (p2:Person {uid: 'local-jmartin@univ-domain.edu', display_name: 'Jean Martin', external: false, display_name_variants: []})
CREATE (pn3:PersonName)
CREATE (pn3fn:Literal {language: 'fr', value: 'Jean'})
CREATE (pn3ln:Literal {language: 'fr', value: 'Martin'})
MERGE (pn3)-[:HAS_FIRST_NAME]->(pn3fn)
MERGE (pn3)-[:HAS_LAST_NAME]->(pn3ln)
MERGE (p2)-[:HAS_NAME]->(pn3)
CREATE (p2i1:AgentIdentifier {type: 'local', value: 'jmartin'})
MERGE (p2)-[:HAS_IDENTIFIER]->(p2i1)
CREATE (c_doc_3:Contribution {uid: 'contrib-3', roles: ['AUTHOR']})
MERGE (doc)-[:HAS_CONTRIBUTION]->(c_doc_3)
MERGE (p2)-[:HAS_CONTRIBUTION]->(c_doc_3)
MERGE (c_doc_3)-[:HAS_AFFILIATION_STATEMENT]->(ao_s1)

// --- Location data for authority organizations ---
WITH p2
MATCH (ao_s1:AuthorityOrganizationState {uid: 'ao-state-1'})
MATCH (ao_r1:AuthorityOrganizationRoot {uid: 'ao-root-1'})
CREATE (place1:Place {latitude: 48.8534, longitude: 2.3488})
CREATE (place2:Place {latitude: 48.8566, longitude: 2.3522})
CREATE (addr1:StructuredPhysicalAddress {uid: 'addr-ao-state-1'})
CREATE (addr1_city:Literal {type: 'institution_city_name', value: 'Paris', language: 'fr'})
CREATE (addr1_zip:Literal {type: 'institution_zip_code', value: '75005', language: 'ul'})
CREATE (addr1_country:Literal {type: 'institution_country_name', value: 'France', language: 'fr'})
MERGE (ao_s1)-[:HAS_POS]->(place1)
MERGE (ao_r1)-[:HAS_POS]->(place1)
MERGE (ao_r1)-[:HAS_POS]->(place2)
MERGE (ao_s1)-[:HAS_ADDRESS]->(addr1)
MERGE (addr1)-[:HAS_CITY]->(addr1_city)
MERGE (addr1)-[:HAS_ZIP_CODE]->(addr1_zip)
MERGE (addr1)-[:HAS_COUNTRY]->(addr1_country)

// --- Additional ResearchUnits for short label ranking tests ---
// ru2: short label "LRAD"  — pure substring of "LRA" (tests exact > substring)
// ru3: short label "LRA Bordeaux" — "LRA" as a whole word (tests word-boundary > substring)
WITH addr1
CREATE (ru2:OrganizationUnit:Unit:ResearchUnit {uid: 'local-ru-999999', generic_type: 'unit', national_type: 'UMR', external: false})
CREATE (ru2_sl:Literal {language: 'fr', value: 'LRAD', type: 'organization_short_label'})
MERGE (ru2)-[:HAS_SHORT_LABEL]->(ru2_sl)
WITH ru2
CREATE (ru3:OrganizationUnit:Unit:ResearchUnit {uid: 'local-ru-888888', generic_type: 'unit', national_type: 'UMR', external: false})
CREATE (ru3_sl:Literal {language: 'fr', value: 'LRA Paris', type: 'organization_short_label'})
MERGE (ru3)-[:HAS_SHORT_LABEL]->(ru3_sl)

;

// --- OpenAlex taxonomy: Domain > Field > SubField > Topic ---

CREATE (:Concept:Domain {uid: 'https://openalex.org/domains/3', uri: 'https://openalex.org/domains/3'});
CREATE (:Concept:Field {uid: 'https://openalex.org/fields/17', uri: 'https://openalex.org/fields/17'});
CREATE (:Concept:SubField {uid: 'https://openalex.org/subfields/1702', uri: 'https://openalex.org/subfields/1702'});
CREATE (:Concept:Topic {uid: 'https://openalex.org/T11010', uri: 'https://openalex.org/T11010'});

CREATE (:Literal:Embeddable {value: 'Physical Sciences', language: 'en', type: 'concept_pref_label', embedding_status: 'pending'});
CREATE (:Literal:Embeddable {value: 'branch of natural science that studies non-living systems', language: 'en', type: 'concept_definition', embedding_status: 'pending'});
CREATE (:Literal:Embeddable {value: 'Computer Science', language: 'en', type: 'concept_pref_label', embedding_status: 'pending'});
CREATE (:Literal:Embeddable {value: 'study of computation', language: 'en', type: 'concept_definition', embedding_status: 'pending'});
CREATE (:Literal:Embeddable {value: 'Artificial Intelligence', language: 'en', type: 'concept_pref_label', embedding_status: 'pending'});
CREATE (:Literal:Embeddable {value: 'field of computer science and engineering practices for intelligence demonstrated by machines and intelligent agents', language: 'en', type: 'concept_definition', embedding_status: 'pending'});
CREATE (:Literal:Embeddable {value: 'Logic, Reasoning, and Knowledge', language: 'en', type: 'concept_pref_label', embedding_status: 'pending'});
CREATE (:Literal:Embeddable {value: 'Logic, reasoning and knowledge representation topic', language: 'en', type: 'concept_definition', embedding_status: 'pending'});

MATCH (c:Concept {uid: 'https://openalex.org/domains/3'}), (l:Literal {value: 'Physical Sciences', language: 'en', type: 'concept_pref_label'}) MERGE (c)-[:HAS_PREF_LABEL]->(l);
MATCH (c:Concept {uid: 'https://openalex.org/domains/3'}), (l:Literal {value: 'branch of natural science that studies non-living systems', language: 'en', type: 'concept_definition'}) MERGE (c)-[:HAS_DEFINITION]->(l);
MATCH (c:Concept {uid: 'https://openalex.org/fields/17'}), (l:Literal {value: 'Computer Science', language: 'en', type: 'concept_pref_label'}) MERGE (c)-[:HAS_PREF_LABEL]->(l);
MATCH (c:Concept {uid: 'https://openalex.org/fields/17'}), (l:Literal {value: 'study of computation', language: 'en', type: 'concept_definition'}) MERGE (c)-[:HAS_DEFINITION]->(l);
MATCH (c:Concept {uid: 'https://openalex.org/subfields/1702'}), (l:Literal {value: 'Artificial Intelligence', language: 'en', type: 'concept_pref_label'}) MERGE (c)-[:HAS_PREF_LABEL]->(l);
MATCH (c:Concept {uid: 'https://openalex.org/subfields/1702'}), (l:Literal {value: 'field of computer science and engineering practices for intelligence demonstrated by machines and intelligent agents', language: 'en', type: 'concept_definition'}) MERGE (c)-[:HAS_DEFINITION]->(l);
MATCH (c:Concept {uid: 'https://openalex.org/T11010'}), (l:Literal {value: 'Logic, Reasoning, and Knowledge', language: 'en', type: 'concept_pref_label'}) MERGE (c)-[:HAS_PREF_LABEL]->(l);
MATCH (c:Concept {uid: 'https://openalex.org/T11010'}), (l:Literal {value: 'Logic, reasoning and knowledge representation topic', language: 'en', type: 'concept_definition'}) MERGE (c)-[:HAS_DEFINITION]->(l);

MATCH (child:Concept {uid: 'https://openalex.org/fields/17'}), (parent:Concept {uid: 'https://openalex.org/domains/3'}) MERGE (child)-[:BROADER]->(parent);
MATCH (child:Concept {uid: 'https://openalex.org/subfields/1702'}), (parent:Concept {uid: 'https://openalex.org/fields/17'}) MERGE (child)-[:BROADER]->(parent);
MATCH (child:Concept {uid: 'https://openalex.org/T11010'}), (parent:Concept {uid: 'https://openalex.org/subfields/1702'}) MERGE (child)-[:BROADER]->(parent);

// --- Jeannette Durand: author of test-doc-1 ---
CREATE (:Person {uid: 'test-person-jdurand', display_name: 'Jeannette Durand', display_name_variants: ['J. Durand'], external: false});

CREATE (:Document:JournalArticle {uid: 'test-doc-1', document_type: 'JournalArticle', publication_date: '2020-01-15'});
CREATE (:Literal {language: 'en', value: 'Active Learning Strategies for Knowledge Graphs', type: 'document_title'});
MATCH (d:Document {uid: 'test-doc-1'}), (t:Literal {value: 'Active Learning Strategies for Knowledge Graphs'}) MERGE (d)-[:HAS_TITLE]->(t);

CREATE (:Contribution {uid: 'test-contrib-1', roles: ['http://id.loc.gov/vocabulary/relators/aut']});
MATCH (d:Document {uid: 'test-doc-1'}), (c:Contribution {uid: 'test-contrib-1'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'test-person-jdurand'}), (c:Contribution {uid: 'test-contrib-1'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
MATCH (d:Document {uid: 'test-doc-1'}), (t:Concept:Topic {uid: 'https://openalex.org/T11010'}) MERGE (d)-[:HAS_TOPIC {score: 0.85, source: 'crisalid'}]->(t);

// --- Marc Lefevre: thesis director of test-doc-1 ---
CREATE (:Person {uid: 'test-person-mlefevre', display_name: 'Marc Lefevre', display_name_variants: [], external: false});
CREATE (:Contribution {uid: 'test-contrib-2', roles: ['http://id.loc.gov/vocabulary/relators/ths']});
MATCH (d:Document {uid: 'test-doc-1'}), (c:Contribution {uid: 'test-contrib-2'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'test-person-mlefevre'}), (c:Contribution {uid: 'test-contrib-2'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);

// --- External co-author ---
CREATE (:Person {uid: 'test-person-external', display_name: 'External Researcher', display_name_variants: [], external: true});
CREATE (:Contribution {uid: 'test-contrib-3', roles: ['http://id.loc.gov/vocabulary/relators/aut']});
MATCH (d:Document {uid: 'test-doc-1'}), (c:Contribution {uid: 'test-contrib-3'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'test-person-external'}), (c:Contribution {uid: 'test-contrib-3'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);

// --- Sibling topic, and test-doc-2 by Marc Lefevre ---
CREATE (:Concept:Topic {uid: 'https://openalex.org/T10028', uri: 'https://openalex.org/T10028'});
CREATE (:Literal:Embeddable {value: 'Topic Modeling', language: 'en', type: 'concept_pref_label', embedding_status: 'pending'});
MATCH (c:Concept {uid: 'https://openalex.org/T10028'}), (l:Literal {value: 'Topic Modeling', type: 'concept_pref_label'}) MERGE (c)-[:HAS_PREF_LABEL]->(l);
MATCH (child:Concept {uid: 'https://openalex.org/T10028'}), (parent:Concept {uid: 'https://openalex.org/subfields/1702'}) MERGE (child)-[:BROADER]->(parent);

CREATE (:Document:JournalArticle {uid: 'test-doc-2', document_type: 'JournalArticle', publication_date: '2023'});
CREATE (:Literal {language: 'en', value: 'Neural Topic Models for Scientific Corpora', type: 'document_title'});
MATCH (d:Document {uid: 'test-doc-2'}), (t:Literal {value: 'Neural Topic Models for Scientific Corpora'}) MERGE (d)-[:HAS_TITLE]->(t);
CREATE (:Contribution {uid: 'test-contrib-4', roles: ['http://id.loc.gov/vocabulary/relators/aut']});
MATCH (d:Document {uid: 'test-doc-2'}), (c:Contribution {uid: 'test-contrib-4'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'test-person-mlefevre'}), (c:Contribution {uid: 'test-contrib-4'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
MATCH (d:Document {uid: 'test-doc-2'}), (t:Concept:Topic {uid: 'https://openalex.org/T10028'}) MERGE (d)-[:HAS_TOPIC {score: 0.7, source: 'crisalid'}]->(t);

// --- test-doc-3: Jeannette Durand is jury president only (pra) ---
CREATE (:Document:Thesis {uid: 'test-doc-3', document_type: 'Thesis', publication_date: '2021'});
CREATE (:Literal {language: 'en', value: 'A Thesis on Topic Models', type: 'document_title'});
MATCH (d:Document {uid: 'test-doc-3'}), (t:Literal {value: 'A Thesis on Topic Models'}) MERGE (d)-[:HAS_TITLE]->(t);
CREATE (:Contribution {uid: 'test-contrib-5', roles: ['http://id.loc.gov/vocabulary/relators/pra']});
MATCH (d:Document {uid: 'test-doc-3'}), (c:Contribution {uid: 'test-contrib-5'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'test-person-jdurand'}), (c:Contribution {uid: 'test-contrib-5'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
MATCH (d:Document {uid: 'test-doc-3'}), (t:Concept:Topic {uid: 'https://openalex.org/T10028'}) MERGE (d)-[:HAS_TOPIC {score: 0.9, source: 'openalex'}]->(t);

// --- Contribution roles on publications-by-theme: titles embedded along dimensions 2 and 3, away from doc1 ---
CREATE (:Person {uid: 'roles-person-author', display_name: 'Roles Author', display_name_variants: [], external: false});
CREATE (:Person {uid: 'roles-person-advisor', display_name: 'Roles Advisor', display_name_variants: [], external: false});
CREATE (:Person {uid: 'roles-person-norole', display_name: 'Roles Unqualified', display_name_variants: [], external: false});
CREATE (:Person {uid: 'roles-person-external', display_name: 'Roles External', display_name_variants: [], external: true});

// roles-doc-1: internal author, internal thesis advisor and committee member, internal contributor without role, external author
CREATE (:Document:Thesis {uid: 'roles-doc-1', document_type: 'Thesis', publication_date: '2022'});
CREATE (:Literal:Embeddable {language: 'en', value: 'Contribution Roles in Scholarly Graphs', type: 'document_title', embedding_status: 'success', embedding_model: 'bge-m3', embedding: [i IN range(0, 1023) | CASE WHEN i = 2 THEN 1.0 ELSE 0.0 END]});
MATCH (d:Document {uid: 'roles-doc-1'}), (t:Literal {value: 'Contribution Roles in Scholarly Graphs'}) MERGE (d)-[:HAS_TITLE]->(t);
CREATE (:Contribution {uid: 'roles-contrib-1', roles: ['http://id.loc.gov/vocabulary/relators/aut']});
MATCH (d:Document {uid: 'roles-doc-1'}), (c:Contribution {uid: 'roles-contrib-1'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'roles-person-author'}), (c:Contribution {uid: 'roles-contrib-1'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
CREATE (:Contribution {uid: 'roles-contrib-2', roles: ['http://id.loc.gov/vocabulary/relators/ths', 'http://id.loc.gov/vocabulary/relators/dgc']});
MATCH (d:Document {uid: 'roles-doc-1'}), (c:Contribution {uid: 'roles-contrib-2'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'roles-person-advisor'}), (c:Contribution {uid: 'roles-contrib-2'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
CREATE (:Contribution {uid: 'roles-contrib-3', roles: []});
MATCH (d:Document {uid: 'roles-doc-1'}), (c:Contribution {uid: 'roles-contrib-3'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'roles-person-norole'}), (c:Contribution {uid: 'roles-contrib-3'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
CREATE (:Contribution {uid: 'roles-contrib-4', roles: ['http://id.loc.gov/vocabulary/relators/aut']});
MATCH (d:Document {uid: 'roles-doc-1'}), (c:Contribution {uid: 'roles-contrib-4'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'roles-person-external'}), (c:Contribution {uid: 'roles-contrib-4'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);

// roles-doc-2: external author, the only internal contributor is the thesis advisor
CREATE (:Document:Thesis {uid: 'roles-doc-2', document_type: 'Thesis', publication_date: '2023'});
CREATE (:Literal:Embeddable {language: 'en', value: 'A Thesis Supervised Internally', type: 'document_title', embedding_status: 'success', embedding_model: 'bge-m3', embedding: [i IN range(0, 1023) | CASE WHEN i = 2 THEN 0.8 WHEN i = 3 THEN 0.6 ELSE 0.0 END]});
MATCH (d:Document {uid: 'roles-doc-2'}), (t:Literal {value: 'A Thesis Supervised Internally'}) MERGE (d)-[:HAS_TITLE]->(t);
CREATE (:Contribution {uid: 'roles-contrib-5', roles: ['http://id.loc.gov/vocabulary/relators/aut']});
MATCH (d:Document {uid: 'roles-doc-2'}), (c:Contribution {uid: 'roles-contrib-5'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'roles-person-external'}), (c:Contribution {uid: 'roles-contrib-5'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
CREATE (:Contribution {uid: 'roles-contrib-6', roles: ['http://id.loc.gov/vocabulary/relators/ths']});
MATCH (d:Document {uid: 'roles-doc-2'}), (c:Contribution {uid: 'roles-contrib-6'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'roles-person-advisor'}), (c:Contribution {uid: 'roles-contrib-6'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);

// --- Sorbobot roles, deduplication and doc_type: a standalone topic with three documents of Odile Dedupont ---
CREATE (:Concept:Topic {uid: 'https://openalex.org/T99001', uri: 'https://openalex.org/T99001'});
CREATE (:Literal {value: 'Scholarly Document Typing', language: 'en', type: 'concept_pref_label'});
MATCH (c:Concept {uid: 'https://openalex.org/T99001'}), (l:Literal {value: 'Scholarly Document Typing', type: 'concept_pref_label'}) MERGE (c)-[:HAS_PREF_LABEL]->(l);
CREATE (:Person {uid: 'dedup-person', display_name: 'Odile Dedupont', display_name_variants: [], external: false});

// dedup-doc-1: two contributions of the same person (aut, then ctb), JournalArticle and Article labels
CREATE (:Document:Article:JournalArticle {uid: 'dedup-doc-1', document_type: 'JournalArticle', publication_date: '2019'});
CREATE (:Literal {language: 'en', value: 'Typing Scholarly Documents Twice', type: 'document_title'});
MATCH (d:Document {uid: 'dedup-doc-1'}), (t:Literal {value: 'Typing Scholarly Documents Twice'}) MERGE (d)-[:HAS_TITLE]->(t);
CREATE (:Contribution {uid: 'dedup-contrib-1', roles: ['http://id.loc.gov/vocabulary/relators/aut']});
MATCH (d:Document {uid: 'dedup-doc-1'}), (c:Contribution {uid: 'dedup-contrib-1'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'dedup-person'}), (c:Contribution {uid: 'dedup-contrib-1'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
CREATE (:Contribution {uid: 'dedup-contrib-2', roles: ['http://id.loc.gov/vocabulary/relators/ctb']});
MATCH (d:Document {uid: 'dedup-doc-1'}), (c:Contribution {uid: 'dedup-contrib-2'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'dedup-person'}), (c:Contribution {uid: 'dedup-contrib-2'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
MATCH (d:Document {uid: 'dedup-doc-1'}), (t:Concept {uid: 'https://openalex.org/T99001'}) MERGE (d)-[:HAS_TOPIC {score: 0.8, source: 'crisalid'}]->(t);

// dedup-doc-2: a supervised thesis (ths) with Thesis and Book labels
CREATE (:Document:Book:Thesis {uid: 'dedup-doc-2', document_type: 'Thesis', publication_date: '2021'});
CREATE (:Literal {language: 'en', value: 'A Supervised Thesis on Document Types', type: 'document_title'});
MATCH (d:Document {uid: 'dedup-doc-2'}), (t:Literal {value: 'A Supervised Thesis on Document Types'}) MERGE (d)-[:HAS_TITLE]->(t);
CREATE (:Contribution {uid: 'dedup-contrib-3', roles: ['http://id.loc.gov/vocabulary/relators/ths']});
MATCH (d:Document {uid: 'dedup-doc-2'}), (c:Contribution {uid: 'dedup-contrib-3'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'dedup-person'}), (c:Contribution {uid: 'dedup-contrib-3'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
MATCH (d:Document {uid: 'dedup-doc-2'}), (t:Concept {uid: 'https://openalex.org/T99001'}) MERGE (d)-[:HAS_TOPIC {score: 0.7, source: 'crisalid'}]->(t);

// dedup-doc-3: a plain Document, role unspecified (ctb)
CREATE (:Document {uid: 'dedup-doc-3', publication_date: '2022'});
CREATE (:Literal {language: 'en', value: 'An Untyped Document', type: 'document_title'});
MATCH (d:Document {uid: 'dedup-doc-3'}), (t:Literal {value: 'An Untyped Document'}) MERGE (d)-[:HAS_TITLE]->(t);
CREATE (:Contribution {uid: 'dedup-contrib-4', roles: ['http://id.loc.gov/vocabulary/relators/ctb']});
MATCH (d:Document {uid: 'dedup-doc-3'}), (c:Contribution {uid: 'dedup-contrib-4'}) MERGE (d)-[:HAS_CONTRIBUTION]->(c);
MATCH (p:Person {uid: 'dedup-person'}), (c:Contribution {uid: 'dedup-contrib-4'}) MERGE (p)-[:HAS_CONTRIBUTION]->(c);
MATCH (d:Document {uid: 'dedup-doc-3'}), (t:Concept {uid: 'https://openalex.org/T99001'}) MERGE (d)-[:HAS_TOPIC {score: 0.6, source: 'crisalid'}]->(t);

// ---------------------------------------------------------------------------
// Projects and access control (see tests/project_access.py for the expected access of each user)
//
// Every value that public access must hide holds a marker "mk-<project>", in names, texts,
// identifiers and uids. Amounts, which are numbers, are listed in tests/project_access.py.
// ---------------------------------------------------------------------------

// --- Structures: pa-team PART_OF pa-unit MEMBER_OF pa-inst, two other units, a second institution ---
UNWIND [
  {uid: 'pa-inst', name: 'Paint Institution', type: 'institution'},
  {uid: 'pa-inst-2', name: 'Paint Second Institution', type: 'institution'}
] AS row
CREATE (o:OrganizationUnit:Institution {uid: row.uid, generic_type: row.type, external: false})
CREATE (o)-[:HAS_LONG_LABEL]->(:Literal {value: row.name, language: 'en', type: 'organization_long_label'});
UNWIND [
  {uid: 'pa-unit', name: 'Paint Chemistry Unit', acronym: 'PACU'},
  {uid: 'pa-unit-sibling', name: 'Paint Sibling Unit', acronym: 'PASU'},
  {uid: 'pa-unit-joint', name: 'Paint Joint Unit', acronym: 'PAJU'},
  {uid: 'pa-unit-grant', name: 'Paint Grant Unit', acronym: 'PAGU'},
  {uid: 'pa-unit-refused', name: 'mk-main refused structure', acronym: 'mk-main-refused'}
] AS row
CREATE (o:OrganizationUnit:Unit:ResearchUnit {uid: row.uid, generic_type: 'unit', external: false})
CREATE (o)-[:HAS_LONG_LABEL]->(:Literal {value: row.name, language: 'en', type: 'organization_long_label'})
CREATE (o)-[:HAS_SHORT_LABEL]->(:Literal {value: row.acronym, language: 'ul', type: 'organization_short_label'});
CREATE (o:OrganizationUnit:Team {uid: 'pa-team', generic_type: 'team', external: false})
CREATE (o)-[:HAS_LONG_LABEL]->(:Literal {value: 'Paint Pigments Team', language: 'en', type: 'organization_long_label'});
MATCH (team:Team {uid: 'pa-team'}), (unit:Unit {uid: 'pa-unit'}), (sibling:Unit {uid: 'pa-unit-sibling'}),
      (joint:Unit {uid: 'pa-unit-joint'}), (inst:Institution {uid: 'pa-inst'}), (inst2:Institution {uid: 'pa-inst-2'})
CREATE (team)-[:PART_OF]->(unit)
CREATE (unit)-[:MEMBER_OF {position: 'main_supervision'}]->(inst)
CREATE (sibling)-[:MEMBER_OF {position: 'main_supervision'}]->(inst)
CREATE (joint)-[:MEMBER_OF {position: 'main_supervision'}]->(inst)
CREATE (joint)-[:MEMBER_OF {position: 'associated_supervision'}]->(inst2);

// --- External organizations ---
UNWIND [
  {uid: 'pa-funder', name: 'Paext Funding Agency'},
  {uid: 'pa-partner', name: 'Paext Partner University'},
  {uid: 'mk-main-refused-funder', name: 'mk-main refused funder'},
  {uid: 'mk-main-addressee', name: 'mk-main addressee'},
  {uid: 'mk-main-applicant', name: 'mk-main applicant'}
] AS row
CREATE (:AuthorityOrganization:AuthorityOrganizationState {uid: row.uid, display_names: [row.name]});

// --- Users: one per kind, the login is the uid ---
UNWIND ['pa-participant', 'pa-wp-contributor', 'pa-task-contributor', 'pa-two-roles', 'pa-member', 'pa-employee',
        'pa-outsider', 'pa-unit-director', 'pa-team-leader', 'pa-inst-admin', 'pa-inst2-admin', 'pa-past', 'pa-future',
        'pa-last-day', 'pa-undated', 'pa-moved', 'pa-participant-director'] AS login
CREATE (p:Person {uid: login, display_name: 'User ' + login, display_name_variants: [], external: false})
CREATE (p)-[:HAS_IDENTIFIER]->(:AgentIdentifier {type: 'local', value: login});
CREATE (:Person {uid: 'pa-colleague', display_name: 'User pa-colleague', display_name_variants: [], external: false});
CREATE (:Person {uid: 'mk-main-person', display_name: 'mk-main refused person', display_name_variants: [], external: false});
MATCH (p:Person {uid: 'pa-member'}), (o:OrganizationUnit {uid: 'pa-unit'}) CREATE (p)-[:MEMBER_OF]->(o);
MATCH (p:Person {uid: 'pa-employee'}), (o:OrganizationUnit {uid: 'pa-inst'}) CREATE (p)-[:EMPLOYED_AT]->(o);

// --- Responsibilities ---
UNWIND [
  {code: 'D30', category: 'organizational'},
  {code: 'R00', category: 'organizational'},
  {code: 'FUNC_ADMIN', category: 'access_control'}
] AS row
CREATE (:ResponsibilityPosition {code: row.code, generic_code: row.code, category: row.category});
UNWIND [
  {person: 'pa-unit-director', target: 'pa-unit', code: 'D30', start: date() - duration('P1Y'), end: date() + duration('P1Y')},
  {person: 'pa-team-leader', target: 'pa-team', code: 'R00', start: date() - duration('P1Y'), end: null},
  {person: 'pa-inst-admin', target: 'pa-inst', code: 'FUNC_ADMIN', start: date(), end: null},
  {person: 'pa-inst2-admin', target: 'pa-inst-2', code: 'FUNC_ADMIN', start: null, end: date() + duration('P1Y')},
  {person: 'pa-past', target: 'pa-unit', code: 'D30', start: date() - duration('P1Y'), end: date() - duration('P1D')},
  {person: 'pa-future', target: 'pa-unit', code: 'D30', start: date() + duration('P1D'), end: null},
  {person: 'pa-last-day', target: 'pa-unit', code: 'D30', start: date() - duration('P1Y'), end: date()},
  {person: 'pa-undated', target: 'pa-unit', code: 'D30', start: null, end: null},
  {person: 'pa-moved', target: 'pa-unit', code: 'D30', start: date() - duration('P2Y'), end: date() - duration('P1Y')},
  {person: 'pa-moved', target: 'pa-unit-sibling', code: 'D30', start: date() - duration('P1Y'), end: null},
  {person: 'pa-participant-director', target: 'pa-unit-joint', code: 'D30', start: date() - duration('P1Y'), end: null}
] AS row
MATCH (p:Person {uid: row.person}), (o:OrganizationUnit {uid: row.target}), (position:ResponsibilityPosition {code: row.code})
CREATE (p)-[:HAS_RESPONSIBILITY]->(r:Involvement:Responsibility {
  uid: 'resp-' + row.person + '-' + row.target, source: 'cli', start_date: row.start, end_date: row.end})
CREATE (r)-[:HAS_TARGET]->(o)
CREATE (r)-[:HAS_POSITION]->(position);

// --- Projects, one per status and one without, pa-main has a work package, itself with a task ---
UNWIND [
  {uid: 'pa-main', acronym: 'PAMAIN', name: 'Colour stability of paint', status: 'ongoing', start: date('2024-01-01')},
  {uid: 'pa-awaiting', acronym: 'PASHARED', name: 'Paint drying after Pamain', status: 'awaiting_start', start: date('2030-01-01')},
  {uid: 'pa-completed', acronym: 'PASHARED', name: 'Pigments of the past', status: 'completed', start: date('2015-01-01')},
  {uid: 'pa-member-only', acronym: 'ZPAMAIN', name: 'Paint made by a single member', status: 'ongoing', start: date('2023-01-01')},
  {uid: 'mk-prep', acronym: 'mk-prep-acronym', name: 'mk-prep paint project', status: 'in_preparation', start: null},
  {uid: 'mk-aborted', acronym: 'mk-aborted-acronym', name: 'mk-aborted paint project', status: 'aborted', start: null},
  {uid: 'mk-nostatus', acronym: 'mk-nostatus-acronym', name: 'mk-nostatus paint project', status: null, start: null},
  {uid: 'mk-employee', acronym: 'mk-employee-acronym', name: 'mk-employee paint project', status: 'in_preparation', start: null},
  {uid: 'mk-team', acronym: 'mk-team-acronym', name: 'mk-team paint project', status: 'in_preparation', start: null},
  {uid: 'mk-sibling', acronym: 'mk-sibling-acronym', name: 'mk-sibling paint project', status: 'aborted', start: null}
] AS row
CREATE (p:Project {uid: row.uid, acronym: row.acronym, status: row.status, start_date: row.start, end_date: row.start + duration('P3Y')})
CREATE (p)-[:HAS_NAME]->(:Literal:Embeddable {value: row.name, language: 'ul', type: 'project_name', embedding_status: 'pending'})
CREATE (p)-[:HAS_IDENTIFIER]->(:ProjectIdentifier {type: 'oscar', value: row.uid});
MATCH (p:Project {uid: 'pa-main'})
CREATE (wp:Project:WorkPackage {uid: 'pa-main-wp', code: 'WP1', acronym: 'PASHARED-WP', status: 'ongoing'})-[:IS_PART_OF]->(p)
CREATE (wp)-[:HAS_NAME]->(:Literal:Embeddable {value: 'Ageing chamber', language: 'ul', type: 'project_name', embedding_status: 'pending'})
CREATE (t:Project:Task {uid: 'pa-main-task', code: 'T1'})-[:IS_PART_OF]->(wp)
CREATE (t)-[:HAS_NAME]->(:Literal:Embeddable {value: 'Humidity cycles', language: 'ul', type: 'project_name', embedding_status: 'pending'});

UNWIND [
  {project: 'pa-main', kind: 'public', value: 'Public summary of the paint project'},
  {project: 'pa-main', kind: 'internal', value: 'mk-main internal description'},
  {project: 'pa-main', kind: 'generated', value: 'mk-main generated description'},
  {project: 'pa-main-wp', kind: 'public', value: 'Public summary of the work package'},
  {project: 'pa-main-wp', kind: 'internal', value: 'mk-main internal description of the work package'}
] AS row
MATCH (p:Project {uid: row.project})
CREATE (p)-[:HAS_DESCRIPTION {type: row.kind}]->(:TextLiteral:Embeddable {
  key: row.value, value: row.value, language: 'en', type: 'project_description', embedding_status: 'pending'});

// --- Fundings and applications ---
UNWIND [
  {uid: 'pa-funding-ongoing', project: 'pa-main', status: 'ongoing', amount: 111111.5, mark: 'mk-main'},
  {uid: 'mk-main-funding-refused', project: 'pa-main', status: 'not_granted', amount: 222222.5, mark: 'mk-main'},
  {uid: 'mk-main-funding-nostatus', project: 'pa-main', status: null, amount: 333333.5, mark: 'mk-main'},
  {uid: 'mk-main-funding-requested', project: 'pa-main', status: 'requested', amount: 555555.5, mark: 'mk-main'},
  {uid: 'mk-main-funding-planned', project: 'pa-main', status: 'planned', amount: 555555.5, mark: 'mk-main'},
  {uid: 'mk-main-funding-terminated', project: 'pa-main', status: 'terminated', amount: 555555.5, mark: 'mk-main'},
  {uid: 'pa-funding-wp', project: 'pa-main-wp', status: 'granted', amount: 0.0, mark: 'mk-main'},
  {uid: 'mk-prep-funding', project: 'mk-prep', status: 'requested', amount: 444444.5, mark: 'mk-prep'}
] AS row
MATCH (p:Project {uid: row.project})
CREATE (p)-[:FUNDED_BY]->(f:Funding {uid: row.uid, status: row.status, start_date: date('2024-01-01'), end_date: date('2026-12-31'),
  monetary_amount_value: row.amount, monetary_amount_currency: 'EUR'})
CREATE (f)-[:HAS_IDENTIFIER]->(:FundingIdentifier {type: 'oscar', value: row.uid})
CREATE (f)-[:HAS_IDENTIFIER]->(:FundingIdentifier {type: 'local', value: row.mark + '-local-' + row.uid})
CREATE (:FundingApplication {uid: row.mark + '-application-' + row.uid, status: 'submitted'})-[:REQUESTS]->(f);
UNWIND [
  {organization: 'pa-funder', funding: 'pa-funding-ongoing'},
  {organization: 'pa-funder', funding: 'pa-funding-wp'},
  {organization: 'mk-main-refused-funder', funding: 'mk-main-funding-refused'}
] AS row
MATCH (o:AuthorityOrganization {uid: row.organization}), (f:Funding {uid: row.funding})
CREATE (o)-[:PROVIDES {position: 'funder'}]->(f);
MATCH (:Funding {uid: 'pa-funding-ongoing'})<-[:REQUESTS]-(a:FundingApplication),
      (addressee:AuthorityOrganization {uid: 'mk-main-addressee'}), (applicant:AuthorityOrganization {uid: 'mk-main-applicant'})
CREATE (addressee)-[:IS_ADDRESSEE_OF {position: 'funder'}]->(a)
CREATE (applicant)-[:IS_REQUESTER_IN {position: 'coordinator'}]->(a);
MATCH (:Funding {uid: 'mk-prep-funding'})<-[:REQUESTS]-(a:FundingApplication),
      (addressee:AuthorityOrganization {uid: 'pa-funder'}), (applicant:Person {uid: 'pa-outsider'})
CREATE (addressee)-[:IS_ADDRESSEE_OF {position: 'funder'}]->(a)
CREATE (applicant)-[:IS_REQUESTER_IN {position: 'principal_investigator'}]->(a);

// --- Contributions ---
UNWIND [
  {agent: 'pa-unit', project: 'pa-main', role: 'host_structure', funding: 'pa-funding-ongoing'},
  {agent: 'pa-unit', project: 'pa-main', role: 'managing_structure', funding: null},
  {agent: 'pa-unit-grant', project: 'pa-main', role: 'beneficiary', funding: 'pa-funding-ongoing'},
  {agent: 'pa-unit-refused', project: 'pa-main', role: 'beneficiary', funding: 'mk-main-funding-refused'},
  {agent: 'mk-main-person', project: 'pa-main', role: 'project_member', funding: 'mk-main-funding-refused'},
  {agent: 'pa-partner', project: 'pa-main', role: 'associated_partner', funding: 'pa-funding-ongoing'},
  {agent: 'pa-two-roles', project: 'pa-main', role: 'principal_investigator', funding: null},
  {agent: 'pa-two-roles', project: 'pa-main-wp', role: 'project_manager', funding: null},
  {agent: 'pa-wp-contributor', project: 'pa-main-wp', role: 'project_member', funding: null},
  {agent: 'pa-task-contributor', project: 'pa-main-task', role: 'project_member', funding: null},
  {agent: 'pa-unit-sibling', project: 'pa-awaiting', role: 'host_structure', funding: null},
  {agent: 'pa-team', project: 'pa-completed', role: 'host_structure', funding: null},
  {agent: 'pa-member', project: 'pa-member-only', role: 'project_member', funding: null},
  {agent: 'pa-unit', project: 'mk-prep', role: 'host_structure', funding: 'mk-prep-funding'},
  {agent: 'pa-participant', project: 'mk-aborted', role: 'principal_investigator', funding: null},
  {agent: 'pa-unit-joint', project: 'mk-nostatus', role: 'host_structure', funding: null},
  {agent: 'pa-employee', project: 'mk-employee', role: 'principal_investigator', funding: null},
  {agent: 'pa-team', project: 'mk-team', role: 'host_structure', funding: null},
  {agent: 'pa-unit-sibling', project: 'mk-sibling', role: 'host_structure', funding: null},
  {agent: 'pa-participant-director', project: 'mk-sibling', role: 'project_member', funding: null},
  {agent: 'pa-colleague', project: 'mk-sibling', role: 'project_member', funding: null},
  {agent: 'pa-colleague', project: 'mk-nostatus', role: 'project_member', funding: null}
] AS row
MATCH (agent:Person|OrganizationUnit|AuthorityOrganization {uid: row.agent}), (p:Project {uid: row.project})
OPTIONAL MATCH (f:Funding {uid: row.funding})
CREATE (agent)-[:HAS_CONTRIBUTION]->(c:Contribution:ProjectContribution {
  uid: 'contribution-' + row.agent + '-' + row.project + '-' + row.role, role: row.role})
CREATE (c)-[:HAS_TARGET]->(p)
FOREACH (_ IN CASE WHEN f IS NULL THEN [] ELSE [1] END | CREATE (c)-[:ASSOCIATED_TO]->(f));

// --- Publication titles closer to a theme than any project (dimension 18) ---
// Slightly opposed to dimensions 0 to 2, used by the publication search tests, so as not to tie with their documents
UNWIND range(1, 150) AS i
CREATE (d:Document {uid: 'crowd-doc-' + i})
CREATE (d)-[:HAS_TITLE]->(:Literal:Embeddable {value: 'Crowding publication ' + i, language: 'en', type: 'document_title',
  embedding_status: 'success', embedding_model: 'bge-m3', embedding: [n IN range(0, 1023) | CASE WHEN n = 18 THEN 1.0 WHEN n <= 2 THEN -0.1 ELSE 0.0 END]});
