"""Skip the dormant-era static-ID tests on builds with runtime handles.

static_baseline.txt lists tests that feed one-byte static IDs straight into
routines that take live species bytes, or that guard the dormant index
reservation as untouched. They remain the behaviour baseline for the static
build (make static, JF_ROM=johtofrontier_static.gbc); the production build is
covered by test_dynamic, test_m3d4b3 and the suites that already use handles.
"""
import os
from pathlib import Path

import pytest

from harness import IS_DYNAMIC

_LIST = {l.strip() for l in (Path(__file__).with_name("static_baseline.txt")).read_text().splitlines() if l.strip()}


def pytest_collection_modifyitems(config, items):
    if not IS_DYNAMIC or os.environ.get("JF_RUN_BASELINE"):
        return
    skip = pytest.mark.skip(reason="static-ID baseline test; runs on the static build")
    for item in items:
        if item.nodeid.split("/", 2)[-1] in _LIST:
            item.add_marker(skip)
