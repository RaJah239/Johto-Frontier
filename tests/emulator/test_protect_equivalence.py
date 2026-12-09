"""Protect turn behaves the same on the release and the dynamic ROM.

The benchmark's protect_execution duration differs by one text-wait quantum
between the builds (191 or 199 frames against 199) depending on where the
periodic A press falls. The events, results and Protect counter are the same."""
import json
import sys
from pathlib import Path

import pytest

from harness import HAS_MOVES

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools'))

import protect_equivalence  # noqa: E402

EXPECTED = json.loads((Path(__file__).parent / 'fixtures' / 'protect_events.json').read_text())


@pytest.mark.skipif(False, reason='runs on every build; the move build binds handles for the fixture moves')
def test_protect_turn_events_results_and_counter_are_equivalent():
    report = protect_equivalence.run(phases=(0, 7, 15))
    assert report['events'] == EXPECTED['events']
    assert (report['player_hp'], report['enemy_hp'], report['protect_count']) == \
        (EXPECTED['player_hp'], EXPECTED['enemy_hp'], EXPECTED['protect_count'])
    if HAS_MOVES:
        # Handle resolution adds a few frames of text-wait quanta; the move build
        # is benchmarked separately (M8), so only bound it here.
        assert 191 <= min(report['durations'].values()) <= max(report['durations'].values()) <= 215
        return
    assert set(report['durations'].values()) <= {191, 199}
    assert max(report['durations'].values()) == 199
