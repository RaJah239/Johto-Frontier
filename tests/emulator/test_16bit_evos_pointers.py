"""EvosAttacksPointers (dba: each mon's data bank) and EggMovePointers read by
16-bit species index (GetEvosAttacksPointer, GetEggMovesPointer) and
GetPreEvolution's search."""

import pytest

from harness import Game, NUM_POKEMON, SPECIES

EVOLVE_STAT = 5


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def pointer_table(game, label):
    mem = game.gb.memory
    bank, table = game.symbol(label)
    return bank, [mem[bank, table + 2 * i] | mem[bank, table + 2 * i + 1] << 8
                  for i in range(NUM_POKEMON)]


def evos_pointers(game):
    """EvosAttacksPointers as (bank, address) per species: dba entries."""
    mem = game.gb.memory
    bank, table = game.symbol("EvosAttacksPointers")
    return [(mem[bank, table + 3 * i], mem[bank, table + 3 * i + 1] | mem[bank, table + 3 * i + 2] << 8)
            for i in range(NUM_POKEMON)]


def test_get_evos_attacks_pointer(game):
    want = evos_pointers(game)
    for species in range(1, NUM_POKEMON + 1):
        regs = game.call("GetEvosAttacksPointer", A=game.mon_id(species), B=0x12, C=0x34, D=0x56,
                         E=0x78, writes={"hEvosAttacksBank": bytes([0])},
                         reads=[("hEvosAttacksBank", 1)])
        bank, addr = want[species - 1]
        assert (regs["A"], regs["HL"]) == (bank, addr), species
        assert regs["hEvosAttacksBank"][0] == bank, species
        assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)


def test_evos_attacks_data_in_its_sections(game):
    # The data is split over several "Evolutions and Attacks N" sections in their
    # own banks: each pointer's bank must be its data's, and not the tables' bank
    table_bank, _ = game.symbol("EvosAttacksPointers")
    banks = {bank for bank, _ in evos_pointers(game)}
    assert len(banks) >= 2 and table_bank not in banks
    for bank, addr in evos_pointers(game):
        assert 0x4000 <= addr < 0x8000


def test_get_egg_moves_pointer(game):
    _, want = pointer_table(game, "EggMovePointers")
    for species in range(1, NUM_POKEMON + 1):
        regs = game.call("GetEggMovesPointer", A=game.mon_id(species), B=0x12, C=0x34, D=0x56, E=0x78)
        assert regs["HL"] == want[species - 1], species
        assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)


def evolutions(game):
    """species -> list of species it evolves into, parsed from the ROM."""
    mem = game.gb.memory
    evos = {}
    for species, (bank, addr) in enumerate(evos_pointers(game), 1):
        targets = []
        while (method := mem[bank, addr]) != 0:
            addr += 2 if method == EVOLVE_STAT else 1
            addr += 1
            targets.append(mem[bank, addr] | mem[bank, addr + 1] << 8)
            addr += 2
        evos[species] = targets
    return evos


PORTED_EVOLUTIONS = [
    ("TREECKO", "GROVYLE"), ("TORCHIC", "COMBUSKEN"), ("MUDKIP", "MARSHTOMP"), ("RALTS", "KIRLIA"),
    ("ROWLET", "DARTRIX"), ("DARTRIX", "DECIDUEYE"), ("LITTEN", "TORRACAT"),
    ("TORRACAT", "INCINEROAR"), ("POPPLIO", "BRIONNE"), ("BRIONNE", "PRIMARINA"),
    ("ARON", "LAIRON"), ("LAIRON", "AGGRON"), ("DUSKULL", "DUSCLOPS"), ("BAGON", "SHELGON"),
    ("SHELGON", "SALAMENCE"), ("BELDUM", "METANG"), ("METANG", "METAGROSS"),
    ("VULPIX_A", "NINETALES_A"), ("VOLTORB_H", "ELECTRODE_H"), ("GROWLITHE_H", "ARCANINE_H"),
    ("DIGLETT_A", "DUGTRIO_A"), ("ELEKID", "ELECTABUZZ"), ("ELECTABUZZ", "ELECTIVIRE"),
    ("MAGBY", "MAGMAR"), ("SMOOCHUM", "JYNX"), ("EXEGGCUTE", "EXEGGUTOR"),
    ("NIDORAN_F", "NIDORINA"), ("NIDORINA", "NIDOQUEEN"), ("NIDORAN_M", "NIDORINO"),
    ("NIDORINO", "NIDOKING"), ("CLEFFA", "CLEFAIRY"), ("PICHU", "PIKACHU"), ("GIBLE", "GABITE"),
    ("SPEAROW", "FEAROW"),
    ("TANGELA", "TANGROWTH"),
    ("GRAVELER_A", "GOLEM_A"),
    ("GEODUDE_A", "GRAVELER_A"),
    ("PONYTA_G", "RAPIDASH_G"),
    ("SLOWPOKE_G", "SLOWKING_G"),
    ("SLOWPOKE_G", "SLOWBRO_G"),
    ("SNEASEL_H", "SNEASLER"),
    ("BUDEW", "ROSELIA"),
    ("ZWEILOUS", "HYDREIGON"),
    ("DEINO", "ZWEILOUS"),
    ("DRAKLOAK", "DRAGAPULT"),
    ("DREEPY", "DRAKLOAK"),
    ("FRAXURE", "HAXORUS"),
    ("AXEW", "FRAXURE"),
    ("LAMPENT", "CHANDELURE"),
    ("LITWICK", "LAMPENT"),
    ("NATU", "XATU"),
    ("KARRABLAST", "ESCAVALIER"),
    ("SHELMET", "ACCELGOR"),
    ("MUNCHLAX", "SNORLAX"),
    ("RIOLU", "LUCARIO"),
    ("MAREANIE", "TOXAPEX"),
    ("SOLOSIS", "DUOSION"),
    ("BOLDORE", "GIGALITH"),
    ("ROGGENROLA", "BOLDORE"),
    ("HAPPINY", "CHANSEY"),
    ("SKIPLOOM", "JUMPLUFF"),
    ("HOPPIP", "SKIPLOOM"),
    ("AZURILL", "MARILL"),
    ("LOMBRE", "LUDICOLO"),
    ("LOTAD", "LOMBRE"),
    ("HELIOPTILE", "HELIOLISK"),
    ("ELECTRIKE", "MANECTRIC"),
    ("LUXIO", "LUXRAY"),
    ("SHINX", "LUXIO"),
    ("KROKOROK", "KROOKODILE"),
    ("SANDILE", "KROKOROK"),
    ("SURSKIT", "MASQUERAIN"),
    ("CROAGUNK", "TOXICROAK"),
    ("WAILMER", "WAILORD"),
    ("VIBRAVA", "FLYGON"),
    ("TRAPINCH", "VIBRAVA"),
    ("MAKUHITA", "HARIYAMA"),
    ("SKITTY", "DELCATTY"),
    ("BONSLY", "SUDOWOODO"),
    ("EELEKTRIK", "EELEKTROSS"),
    ("TYNAMO", "EELEKTRIK"),
    ("CLAUNCHER", "CLAWITZER"),
    ("CRABRAWLER", "CRABOMINABLE"),
    ("GROTLE", "TORTERRA"),
    ("TURTWIG", "GROTLE"),
    ("PRINPLUP", "EMPOLEON"),
    ("PIPLUP", "PRINPLUP"),
    ("MONFERNO", "INFERNAPE"),
    ("CHIMCHAR", "MONFERNO"),
    ("LOUDRED", "EXPLOUD"),
    ("WHISMUR", "LOUDRED"),
    ("SLIGGOO", "GOODRA"),
    ("GOOMY", "SLIGGOO"),
    ("AMAURA", "AURORUS"),
]


@pytest.mark.parametrize("species,into", PORTED_EVOLUTIONS)
def test_ported_evolutions(game, species, into):
    assert SPECIES[into] in evolutions(game)[SPECIES[species]]


def test_electivire_only_from_electabuzz(game):
    # Electabuzz's EvosAttacks label used to share one placeholder block
    # with many other species, so an evolution added there leaked to all of them
    evos = evolutions(game)
    pre = [s for s, targets in evos.items() if SPECIES["ELECTIVIRE"] in targets]
    assert pre == [SPECIES["ELECTABUZZ"]]


def test_get_pre_evolution(game):
    evos = evolutions(game)
    assert any(evos.values())
    for species in range(1, NUM_POKEMON + 1):
        pre = next((s for s in range(1, NUM_POKEMON + 1) if species in evos[s]), None)
        regs = game.call("GetPreEvolution", writes={"wCurPartySpecies": [species]},
                         reads=[("wCurPartySpecies", 1)])
        if pre is None:
            assert not regs["carry"], species
            assert regs["wCurPartySpecies"][0] == species
        else:
            assert regs["carry"], species
            assert regs["wCurPartySpecies"][0] == pre, species
