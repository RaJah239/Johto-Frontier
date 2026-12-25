"""Test distribution for pytest-xdist's --dist loadgroup (make test-battle).

Every file's tests stay together on one worker, so its module fixtures run once,
except the files in SPLIT: their tests are spread over all workers (each worker
then sets up their module fixtures once). make test (--dist loadfile) ignores this.
"""

import os

import pytest

# Files too slow for one worker: each test is independent of the others.
SPLIT = {"test_battle.py"}


def pytest_collection_modifyitems(items):
    for item in items:
        name = os.path.basename(str(item.fspath))
        if name not in SPLIT:
            item.add_marker(pytest.mark.xdist_group(name))
