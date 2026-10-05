#!/usr/bin/env python3
"""Fast rig: capture only the rest-0 still (skip the fade video).

Usage: python3 rest.py results/vNN
Rebuilds only if a source changed; otherwise just relaunches + captures.
"""
import sys
from pathlib import Path

import capture

if __name__ == '__main__':
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else capture.HERE / 'results' / 'rest'
    session = capture.VideoSession()
    session.request(out, 'rest', 0)
    print('rest-0 ->', out / 'rest-0.png', flush=True)
