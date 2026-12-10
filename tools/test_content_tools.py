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


MOVE_FILES = (
    "tools/consts.py", "constants/move_constants.asm", "constants/item_constants.asm",
    "data/moves/moves.asm", "data/moves/names.asm", "data/moves/descriptions.asm",
    "data/moves/animation_pointers.asm", "data/pokemon/evos_attacks.asm",
    "data/pokemon/egg_moves.asm", "data/pokemon/evolution_moves.asm",
    "data/battle_tower/parties.asm", "data/trainers/parties.asm",
)
EXTENDED = frozenset((254, 255, 256, 257, 511, 512, 4095))


class MoveValidationTests(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)
        for name in MOVE_FILES:
            if (REPO / name).is_file():
                (self.root / name).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(REPO / name, self.root / name)

    def tearDown(self):
        self._tmp.cleanup()

    def edit(self, name, old, new):
        path = self.root / name
        text = path.read_text(encoding="utf-8")
        self.assertIn(old, text)
        path.write_text(text.replace(old, new, 1), encoding="utf-8")

    def test_production_and_fixtures_data_both_validate(self):
        # fixture-only blocks are skipped in production, checked against the extended words
        self.assertEqual(content_tools.validate_moves(self.root), [])
        self.assertEqual(content_tools.validate_moves(self.root, EXTENDED), [])

    def test_fixture_words_are_still_rejected_in_production_data(self):
        egg = "data/pokemon/egg_moves.asm"
        self.edit(egg, "IF DEF(SPECIES_FIXTURES)", "IF !DEF(SPECIES_FIXTURES)")
        errors = content_tools.validate_moves(self.root)
        self.assertTrue(any("not installed" in e for e in errors), errors)

    def test_unlisted_word_outside_fixture_block_fails_both_modes(self):
        self.edit("data/pokemon/evos_attacks.asm", "IF DEF(DYNAMIC_SPECIES)", "learn 5, 4095\nIF DEF(DYNAMIC_SPECIES)")
        for extended in (frozenset(), frozenset((255, 256, 257, 512))):
            errors = content_tools.validate_moves(self.root, extended)
            self.assertTrue(any("move word 4095 is not installed" in e for e in errors), errors)

    def test_bounds_terminator_and_malformed_operands_are_rejected(self):
        for token, text in (("4096", "above 4095"), ("$ffff", "terminator"), ("0x10", None), ("-3", None)):
            self.setUp()
            self.edit("data/pokemon/evos_attacks.asm", "IF DEF(DYNAMIC_SPECIES)", f"learn 5, {token}\nIF DEF(DYNAMIC_SPECIES)")
            errors = content_tools.validate_moves(self.root, EXTENDED)
            self.assertTrue(errors, token)
            if text:
                self.assertTrue(any(text in e for e in errors), (token, errors))

    def test_egg_list_without_terminator_is_rejected(self):
        egg = (self.root / "data/pokemon/egg_moves.asm").read_text(encoding="utf-8")
        label = next(line for line in egg.splitlines() if line.endswith("EggMoves:"))
        self.edit("data/pokemon/egg_moves.asm", label, "DummyEggMoves:\n\tdw ABSORB\n" + label)
        errors = content_tools.validate_moves(self.root)
        self.assertTrue(any("terminator" in e for e in errors), errors)

    def test_learnsets_and_egg_lists_beyond_the_menu_capacity_are_rejected(self):
        full = "\n".join("\tlearn 5, TACKLE" for _ in range(content_tools.MOVE_LIST_MAX))
        self.edit("data/pokemon/evos_attacks.asm", "IF DEF(DYNAMIC_SPECIES)", full + "\nIF DEF(DYNAMIC_SPECIES)")
        self.assertTrue(any("more than 250 learnset entries" in e for e in content_tools.validate_moves(self.root)))
        self.setUp()
        egg = (self.root / "data/pokemon/egg_moves.asm").read_text(encoding="utf-8")
        label = next(line for line in egg.splitlines() if line.endswith("EggMoves:"))
        body = "\n".join("\tdw TACKLE" for _ in range(content_tools.MOVE_LIST_MAX + 1))
        self.edit("data/pokemon/egg_moves.asm", label, "DummyEggMoves:\n" + body + "\n\tdw -1\n" + label)
        self.assertTrue(any("more than 250 entries" in e for e in content_tools.validate_moves(self.root)))

    def test_tutormove_operands_are_validated(self):
        script = self.root / "maps/town/asm"
        script.mkdir(parents=True)
        (script / "Tutor.asm").write_text("\ttutormove ABSORB\n\ttutormove 4095\n\ttutormove MT01_MOVE\n", encoding="utf-8")
        errors = content_tools.validate_moves(self.root)
        self.assertEqual(len(errors), 1, errors)
        self.assertIn("Tutor.asm:2: move word 4095 is not installed", errors[0])
        self.assertEqual(content_tools.validate_moves(self.root, EXTENDED), [])
        for token, text in (("0", "no move"), ("$ffff", "terminator"), ("NOPE", "unknown move")):
            (script / "Tutor.asm").write_text(f"\ttutormove {token}\n", encoding="utf-8")
            self.assertTrue(any(text in e for e in content_tools.validate_moves(self.root, EXTENDED)), token)

    def test_record_and_table_counts_are_checked(self):
        self.edit("data/moves/descriptions.asm", "\tassert_table_length NUM_ATTACKS", "\tdw MoveFEDescription\n\tassert_table_length NUM_ATTACKS")
        self.assertTrue(any("descriptions" in e for e in content_tools.validate_moves(self.root)))

    def test_resolve_move_words(self):
        self.assertEqual(content_tools.resolve_move(self.root, "ABSORB"), 1)
        self.assertEqual(content_tools.resolve_move(self.root, "4095", EXTENDED), 4095)
        for token in ("4095", "$ffff", "0", "4096", "ZZZ"):
            with self.assertRaises(ValueError):
                content_tools.resolve_move(self.root, token)
