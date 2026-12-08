import contextlib
import io
import shutil
import tempfile
import unittest
from pathlib import Path

import content_tools


REPO = Path(__file__).resolve().parents[1]


def fixture_root(root: Path, base_file: str) -> None:
    (root / "tools").mkdir()
    (root / "constants").mkdir()
    (root / "data/pokemon").mkdir(parents=True)
    shutil.copy(REPO / "tools/consts.py", root / "tools/consts.py")
    (root / "constants/pokemon_constants.asm").write_text(
        "\tconst_def 1\n\tconst ALPHA\n\tconst BETA\nDEF NUM_POKEMON EQU const_value - 1\n\tconst OTHER_ENUM\n",
        encoding="utf-8",
    )
    (root / "data/pokemon/base_stats.asm").write_text(
        'BaseData::\nINCLUDE "data/pokemon/base_stats/alpha.asm"\n'
        'INCLUDE "data/pokemon/base_stats/beta.asm"\n', encoding="utf-8"
    )
    (root / "data/pokemon/base_stats").mkdir()
    (root / "data/pokemon/base_stats/alpha.asm").write_text(base_file, encoding="utf-8")
    (root / "data/pokemon/base_stats/beta.asm").write_text(
        "db BETA ; 002\n\tdb 20, 21, 22, 23, 24, 25\n\tevs 0, 1, 2, 3, 0, 1\n",
        encoding="utf-8",
    )


class ContentToolTests(unittest.TestCase):
    def test_validator_accepts_consistent_fixture_and_rejects_bad_species_id(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            fixture_root(root, "db ALPHA ; 001\n\tdb 10, 11, 12, 13, 14, 15\n\tevs 0, 1, 2, 3, 0, 1\n")
            self.assertEqual(content_tools.validate(root), [])
            (root / "data/pokemon/base_stats/alpha.asm").write_text(
                "db ALPHA ; 002\n\tdb 10, 11, 12, 13, 14, 15\n\tevs 0, 1, 2, 3, 0, 1\n",
                encoding="utf-8",
            )
            self.assertTrue(any("ALPHA is ID 1" in e for e in content_tools.validate(root)))
            (root / "data/pokemon/base_stats/alpha.asm").write_text(
                "db ALPHA ; 001\n\tdb 10, 11, 12, 256, 14, 15\n\tevs 0, 1, 2, 3, 0, 1\n",
                encoding="utf-8",
            )
            self.assertTrue(any("db bytes" in e for e in content_tools.validate(root)))
            (root / "data/pokemon/base_stats/alpha.asm").write_text(
                "db ALPHA ; 001\n\tdb 10, 11, 12, 13, 14, 15\n\tevs 0, 1, 4, 3, 0, 1\n",
                encoding="utf-8",
            )
            self.assertTrue(any("EV values" in e for e in content_tools.validate(root)))

    def test_stat_editor_defaults_to_no_write_and_apply_preserves_rest(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            fixture_root(root, "db ALPHA ; 001\n\tdb  10,  11,  12,  13,  14,  15 ; stats\n\tevs 0, 1, 2, 3, 0, 1\n")
            path = root / "data/pokemon/base_stats/alpha.asm"
            original = path.read_text(encoding="utf-8")
            original = original.replace("\n", "\r\n")
            path.write_bytes(original.encode("utf-8"))
            with contextlib.redirect_stdout(io.StringIO()):
                content_tools.edit_stat(path, "ALPHA", "speed", 99, False, root)
            self.assertEqual(path.read_bytes().decode("utf-8"), original)
            with contextlib.redirect_stdout(io.StringIO()):
                content_tools.edit_stat(path, "ALPHA", "speed", 99, True, root)
            updated = path.read_bytes().decode("utf-8")
            self.assertIn("db  10,  11,  12,  99,  14,  15 ; stats", updated)
            self.assertIn("evs 0, 1, 2, 3, 0, 1", updated)

    def test_packed_base_identity_validation_and_editing(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            fixture_root(root, "base_species ALPHA ; 001\n\tdb 10, 11, 12, 13, 14, 15\n\tevs 0, 1, 2, 3, 0, 1\n")
            self.assertEqual(content_tools.validate(root), [])
            path = root / "data/pokemon/base_stats/alpha.asm"
            with contextlib.redirect_stdout(io.StringIO()):
                content_tools.edit_stat(path, "ALPHA", "speed", 99, True, root)
            self.assertIn("base_species ALPHA ; 001", path.read_text())
            self.assertIn("10, 11, 12, 99, 14, 15", path.read_text())
            path.write_text(path.read_text().replace("ALPHA ; 001", "ALPHA ; 002"))
            self.assertTrue(any("ALPHA is ID 1" in e for e in content_tools.validate(root)))

    def test_stat_editor_refuses_ambiguous_rows_and_out_of_range_value(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            fixture_root(root, "db ALPHA ; 001\n\tdb 1, 2, 3\n")
            path = root / "data/pokemon/base_stats/alpha.asm"
            with self.assertRaisesRegex(ValueError, "unambiguous"):
                content_tools.edit_stat(path, "ALPHA", "speed", 20, False, root)
            with self.assertRaisesRegex(ValueError, "0..255"):
                content_tools.edit_stat(path, "ALPHA", "speed", 256, False, root)


class SpeciesIdentityTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        fixture_root(self.root, "db ALPHA ; 001\n\tdb 10, 11, 12, 13, 14, 15\n\tevs 0, 1, 2, 3, 0, 1\n")

    def tearDown(self):
        self.tmp.cleanup()

    def test_roster_names_and_words_resolve(self):
        self.assertEqual(content_tools.resolve_species(self.root, "BETA"), 2)
        self.assertEqual(content_tools.resolve_species(self.root, "1"), 1)

    def test_installed_extended_words_are_accepted(self):
        ext = frozenset({256, 331, 512})
        for word in ext:
            self.assertEqual(content_tools.resolve_species(self.root, str(word), ext), word)

    def test_unavailable_words_are_rejected_not_substituted(self):
        ext = frozenset({256, 331, 512})
        for token in ("3", "255", "257", "332", "511"):
            with self.assertRaises(ValueError, msg=token):
                content_tools.resolve_species(self.root, token, ext)

    def test_malformed_identities_are_rejected(self):
        for token in ("", "0", "513", "-1", "12x", "0x14b", "3.0", "NOPE", "BETA OTHER", "65536"):
            with self.assertRaises(ValueError, msg=token):
                content_tools.resolve_species(self.root, token, frozenset({256}))

    def test_cli_exit_codes(self):
        err = io.StringIO()
        with contextlib.redirect_stdout(io.StringIO()) as out, contextlib.redirect_stderr(err):
            ok = content_tools.main(["species", "331", "--extended", "331", "--root", str(self.root)])
            bad = content_tools.main(["species", "331", "--root", str(self.root)])
        self.assertEqual((ok, bad), (0, 2))
        self.assertEqual(out.getvalue().strip(), "331")


if __name__ == "__main__":
    unittest.main()
