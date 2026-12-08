#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/favorite-symbol-one-path.sh ZZFavoriteGuardProbe.swift 'let probe = UIImage(systemName: favorited ? "star.fill" : "star")'
[[ $code -ne 0 ]] || { print "favorite-symbol guard missed a raw star"; exit 1 }
probe_run scripts/favorite-symbol-one-path.sh Trackers/HomeExploreView.swift '                Image(systemName: isFav ? "star.fill" : "star")'
[[ $code -ne 0 ]] || { print "favorite-symbol guard let a conditional star through in HomeExploreView"; exit 1 }
scripts/favorite-symbol-one-path.sh || exit 1
