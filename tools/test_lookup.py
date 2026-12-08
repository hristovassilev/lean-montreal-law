import unittest
from lookup import fold, inspect, search

class LookupTests(unittest.TestCase):
    def setUp(self):
        self.rows = {'a': {'title_fr': 'Règlement 1488', 'title_en':'Pension 1488',
                           'geographicalApplication':'Verdun', 'type':'Règlement',
                           'competentAuthority':'Arrondissement',
                           'modifiedBylaws':"{'id': '0000000000000000000000ff'}"}}

    def test_bilingual_accent_insensitive_search(self):
        self.assertEqual(fold('RÈGLEMENT'),'reglement')
        self.assertEqual(search(self.rows,'reglement','verDun'), ['a'])
        self.assertEqual(search(self.rows,'pension','Lasalle'), [])

    def test_missing_target_preserves_incoming_record(self):
        k = '0000000000000000000000ff'
        self.assertFalse(inspect(self.rows,{k:['a']},'a')['listedTargets'][0]['inSnapshot'])
        result = inspect(self.rows,{k:['a']},k)
        self.assertFalse(result['record']['inSnapshot'])
        self.assertEqual(result['recordsLinkingHere'][0]['id'],'a')
