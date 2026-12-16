#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
scripts/list-box-gap.py || { print "list-box-gap: the app itself breaks the rule (above); the probes below run on the same tree"; exit 1 }
probe_run scripts/list-box-gap.py ZZGapProbe.swift 'let probe = Form { Section { Text("a") } }'
[[ $code -ne 0 ]] || { print "list-box-gap guard missed a grouped list without the shared gap"; exit 1 }
probe_run scripts/list-box-gap.py ZZGapProbe.swift 'let probe = Form { Section { Text("a") } }.listBoxGap().listSectionSpacing(20)'
[[ $code -ne 0 ]] || { print "list-box-gap guard missed a hand-set gap"; exit 1 }
probe_run scripts/list-box-gap.py ZZGapProbe.swift $'let a = Form { Section { Text("a") } }.listBoxGap()\nlet b = List { Section { Text("b") } }'
[[ $code -ne 0 ]] || { print "list-box-gap guard missed a second grouped list without the shared gap"; exit 1 }
probe_run scripts/list-box-gap.py ZZGapProbe.swift $'enum Design {\n    enum List {\n        static let side: CGFloat = 16\n    }\n}'
[[ $code -eq 0 ]] || { print "list-box-gap guard took a type named List (Design.List) for a grouped list"; exit 1 }
