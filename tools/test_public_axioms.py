import unittest

from check_public_axioms import verify_output


class PublicProofChecks(unittest.TestCase):
    def test_rejects_admitted_custom_and_unreported_results(self):
        verify_output("'Model.ok' depends on axioms: [propext,\n Quot.sound]", ["Model.ok"])
        for name in ["sorryAx", "Model.legalConclusion", "Lean.trustCompiler"]:
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, "unapproved"):
                verify_output(f"'Model.ok' depends on axioms: [{name}]", ["Model.ok"])
        with self.assertRaisesRegex(ValueError, "Missing"):
            verify_output("", ["Model.ok"])
