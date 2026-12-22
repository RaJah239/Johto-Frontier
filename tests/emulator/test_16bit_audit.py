"""tools/16bit_audit.py --check: no source line uses a species or move constant
as a byte (cp, db, ld r8, loadmem...), where it would be an index, not an ID."""
import subprocess
import sys

from harness import ROOT


def test_no_8bit_id_uses_left():
    result = subprocess.run([sys.executable, "tools/16bit_audit.py", "--check"],
                            cwd=ROOT, capture_output=True, text=True)
    assert result.returncode == 0, result.stdout
