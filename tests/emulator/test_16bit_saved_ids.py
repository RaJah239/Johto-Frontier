"""Saved species and moves outside the party, Day-Care and boxes keep their
16-bit indexes: the egg, contest and roaming mons, the Bug-Catching Contest's
saved second party species, the Battle Tower's previous teams and mail.

IDs do not outlast a reset (the conversion tables are not saved), so each is
stored as its index. fake_indexes maps species index 300 and move index 301 to
stand-in IDs, so every store and load here crosses 255.
"""

import pytest

import fake_indexes
from harness import SPECIES, Game
from opening import reach_town
from test_16bit_battle_tower import POOLS, records
from test_16bit_storage import (EGG, HIGH, MOVE_INDEX, SPECIES_ID, SPECIES_INDEX,
                                STORED_MON, fake_mon)

PIKACHU = SPECIES["PIKACHU"]
FLOWER_MAIL = 0x9E


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        yield game.save_state()


@pytest.fixture
def game(town):
    with Game() as game:
        game.load_state(town)
        fake_indexes.install(game)
        yield game


def mem(game, name, length=1):
    bank, address = game.symbol(name)
    return bytes(game.gb.memory[bank, address:address + length])


def put(game, name, data):
    bank, address = game.symbol(name)
    game.gb.memory[bank, address:address + len(data)] = data


def test_egg_contest_and_roaming_mons_pack_and_unpack(game):
    # packed in place, as SaveGameData packs its copy of wPokemonData
    mons = {"wEggMon": fake_mon(game), "wContestMon": fake_mon(game)}
    species = {"wBugContestSecondPartySpecies": (SPECIES_ID, SPECIES_INDEX),
               "wRoamMon1Species": (game.mon_id(PIKACHU), PIKACHU),
               "wRoamMon2Species": (EGG, 0xFFFE),
               "wRoamMon3Species": (0xFF, 0xFFFF)}  # the party's -1 end, after a contest
    for name, ids in mons.items():
        put(game, name, ids)
    for name, (id_, _) in species.items():
        put(game, name, bytes((id_,)))
    party = mem(game, "wPokemonData", 0x100)

    game.call("PackSavedPokemonData", HL=game.symbol("wPokemonData")[1])
    for name in mons:
        assert mem(game, name, 6) == STORED_MON, name
        assert mem(game, f"{name}IndexHigh")[0] == HIGH, name
    highs = mem(game, "wBugContestSecondSpeciesHigh") + mem(game, "wRoamMonSpeciesHigh", 3)
    for (name, (_, index)), high in zip(species.items(), highs):
        assert mem(game, name)[0] == index & 0xFF, name
        assert high == (index >> 8) & 7, name
    assert MOVE_INDEX > 0xFF

    game.call("UnpackSavedPokemonData")
    for name, ids in mons.items():
        assert mem(game, name, 6) == ids, name
    for name, (id_, _) in species.items():
        assert mem(game, name)[0] == id_, name
    assert mem(game, "wPokemonData", 0x100) == party


def bt_words(game, name, count=3):
    data = mem(game, name, 2 * count)
    return [data[i] | data[i + 1] << 8 for i in range(0, len(data), 2)]


def bt_team(game, count=6):
    stride = game.symbol("wBT_OTMon2")[1] - game.symbol("wBT_OTMon1")[1]
    bank, first = game.symbol("wBT_OTMon1")
    return [game.mon_index(game.gb.memory[bank, first + n * stride]) for n in range(count)]


def test_battle_tower_avoids_and_saves_the_previous_teams(town):
    with Game() as game:
        game.load_state(town)
        bank, recs = records(game, *POOLS[0])
        pool = sorted({species for _, species, *_ in recs})
        assert len(pool) >= 12  # six new species around six banned ones
        banned = pool[:6]
        words = b"".join(index.to_bytes(2, "little") for index in banned)
        put(game, "sBTMonPrevTrainer1", words)
        put(game, "sNrOfBeatenBattleTowerTrainers", b"\x00")
        for _ in range(3):
            prev = bt_words(game, "sBTMonPrevTrainer1")
            banned = prev + bt_words(game, "sBTMonPrevPrevTrainer1")
            game.call("LoadOpponentTrainerAndPokemon",
                      writes={"wBTChoiceOfLvlGroup": b"\x01"})
            team = bt_team(game)
            assert len(set(team)) == 6, team
            assert not set(team) & set(banned), (team, banned)
            assert bt_words(game, "sBTMonPrevPrevTrainer1") == prev
            assert bt_words(game, "sBTMonPrevTrainer1") == team[:3]


def test_mail_keeps_the_species_index(town):
    with Game() as game:
        game.load_state(town)
        fake_indexes.install(game, sections=(fake_indexes.SECTION, "bank11"))  # GivePokeMail
        check_mail(game)


def check_mail(game):
    mail = game.symbol("sPartyMail")
    # as call writes, so game code cannot change them first
    game.call("GivePokeMail", B=FLOWER_MAIL, writes={"wPartyCount": b"\x01"},
              raw_writes={"wCurPartySpecies": bytes([SPECIES_ID])})
    nationality = mem(game, "sPartyMon1MailNationality", 2)
    assert nationality == bytes((SPECIES_INDEX >> 8, 0))
    assert mem(game, "sPartyMon1MailSpecies")[0] == SPECIES_INDEX & 0xFF
    assert mem(game, "sPartyMon1MailType")[0] == FLOWER_MAIL
    author = mem(game, "sPartyMon1MailAuthor", 8)
    assert author == mem(game, "wPartyMonOTs", 8)
    assert mem(game, "sPartyMon1MailAuthorID", 2) == mem(game, "wPartyMon1ID", 2)

    regs = game.call("ReadAnyMail.LoadGFX", D=mail[1] >> 8, E=mail[1] & 0xFF,
                     raw_writes={"wCurPartySpecies": b"\x00"},
                     reads=[("wCurMailAuthorID", 2)])
    assert regs["A"] is not None
    assert game.read_raw("wCurPartySpecies")[0] == SPECIES_ID
    assert regs["wCurMailAuthorID"] == mem(game, "wPartyMon1ID", 2)


def test_hall_of_fame_prints_the_species_index(town):
    # the dex number is the species index (it printed the 8-bit ID)
    celebi = 251
    with Game() as game:
        game.load_state(town)
        hof = game.symbol("wHallOfFameTempMon1")
        mon = celebi.to_bytes(2, "big") + bytes((0x12, 0x34, 0, 0x55, 0x55, 50)) + b"\x50" * 10
        put(game, "wHallOfFameTempMon1", mon)
        assert game.mon_id(celebi) != celebi & 0xFF  # else this would not tell them apart

        def lcd_off(_):  # the pic then loads without waiting for VBlank
            game.gb.memory[0xFF40] &= 0x7F

        game.gb.hook_register(*game.symbol("DisplayHOFMon"), lcd_off, None)
        regs = game.call("DisplayHOFMon", HL=hof[1], limit=60, reads=[("wTilemap", 20 * 18)])
        row = regs["wTilemap"][13 * 20:14 * 20]
        assert row[3:6] == bytes(0xF6 + int(d) for d in "251")


def test_index_300_outlasts_a_reset_with_the_real_tables(town):
    # No fakes: the real tables give index 300 (species) and 301 (move) IDs;
    # the save packs their indexes, and after a reset (empty tables, other IDs
    # taken first) the load gives them new IDs for the same indexes.
    with Game() as game:
        game.load_state(town)
        if game.identity_ids:
            pytest.skip("identity mode has no tables")
        count = game.read("wPartyCount")[0]
        assert count
        put(game, "wPartyMon1Species", bytes((game.mon_id(300),)))
        put(game, "wPartySpecies", bytes((game.mon_id(300),)))
        put(game, "wPartyMon1Moves", bytes((game.move_id(301),)))
        species = [game.mon_index(s) for s in mem(game, "wPartySpecies", count)]
        moves = [game.move_index(m) for m in mem(game, "wPartyMon1Moves", 4) if m]
        assert species[0] == 300 and moves[0] == 301
        game.call("PackSavedPokemonData", HL=game.symbol("wPokemonData")[1])

        bank, tables = game.symbol("wPokemonIndexTable")
        end = game.symbol("wPokemonIndexTablePresenceEnd")[1]  # tables, GC scratch, presence
        game.gb.memory[bank, tables:end] = bytes(end - tables)  # a reset
        taken = [game.mon_id(n) for n in (1, 2, 3)] + [game.move_id(n) for n in (1, 2, 3)]
        assert all(taken)

        game.call("UnpackSavedPokemonData")
        ids = mem(game, "wPartySpecies", count)
        assert [game.mon_index(s) for s in ids] == species
        assert mem(game, "wPartyMon1Species")[0] == ids[0]
        assert [game.move_index(m) for m in mem(game, "wPartyMon1Moves", 4) if m] == moves