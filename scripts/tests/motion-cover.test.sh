#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
body() {
  [[ -f $2 ]] || return 0
  awk -v name="$1" '
    $0 ~ "func " name "\\(" { copying = 1 }
    copying { print }
    copying && /^    }$/ { exit }
  ' $2
}
need() {
  print -r -- "$1" | grep -qF -- "$2" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  print -r -- "$1" | grep -qF -- "$2" && { print -r -- "FAIL $3"; fail=1 }
}
motion=$app/Backend/Artwork/AnimatedArtworkService.swift
found=$(body videoURL $motion)
need "$found" 'let url = URL(string: string), ArtworkLimits.isMotionAddress(url) {' "a module's motion cover address is used without the https check"
never "$found" 'hasPrefix("http")' "a module's plain http motion cover address is used"
movie=$(body movieData $motion)
need "$movie" 'guard ArtworkLimits.isMotionAddress(remote) else' "a motion cover is downloaded from an address that is not https"
need "$movie" 'var reads = ArtworkLimits.MotionReads(' "a motion cover's playlists and pieces have no total byte limit"
calls=$(print -r -- "$movie" | grep -c 'fetch(')
counted=$(print -r -- "$movie" | grep -c 'reads: &reads')
[[ $calls -ge 4 && $calls -eq $counted ]] || { print -r -- "FAIL a motion cover's playlist or piece is read outside the cover's total"; fail=1 }
times() {
  grep -oF -- "$1" $motion | wc -l | tr -d ' '
}
[[ $(times 'ArtworkDownload.') -eq 1 && $(times 'URLRequest(') -eq 1 ]] || { print -r -- "FAIL a motion cover is read outside fetch, past the cover's 50 MB total and its network rules"; fail=1 }
[[ $(times 'MotionReads(') -eq 1 ]] || { print -r -- "FAIL a motion cover's playlist or piece is read against a second total"; fail=1 }
[[ $(times 'fetch(') -eq $(( $(times 'reads: &reads') + 1 )) ]] || { print -r -- "FAIL a motion cover's playlist or piece is read outside the cover's total"; fail=1 }
[[ $(times 'AVURLAsset(') -eq 2 && $(times 'AVURLAsset(url: file)') -eq 2 && $(times 'hasVideoTrack(') -eq 3 ]] || { print -r -- "FAIL a motion cover address is opened by AVFoundation outside the saved file, past the capped read"; fail=1 }
never "$(cat $motion)" 'AVAsset(url:' "a motion cover address is opened by AVFoundation outside the saved file, past the capped read"
[[ $(times 'callAny(') -eq 1 ]] || { print -r -- "FAIL the module is asked for a motion cover outside askModule, with no time limit"; fail=1 }
fetch=$(body fetch $motion)
need "$fetch" 'ArtworkDownload.outcome(for: request, limit: reads.limit(playlist: playlist), onlyTooBigRefused: true, within: nil)' "a motion cover read is not capped at what the cover has left, or one that times out, is cancelled or gets a 4xx page is refused for a week"
need "$fetch" 'guard reads.took(data.count) else { return .refused }' "a motion cover read does not count against the cover's total"
need "$fetch" 'guard !data.isEmpty else { return .failed }' "an empty motion cover answer is refused for a week"
download=$app/Backend/Artwork/ArtworkDownload.swift
outcome=$(body answer $app/Backend/Support/BoundedFetch.swift)
need "$outcome" 'var intake = BoundedIntake(limit: limit, onlyTooBigRefused: onlyTooBigRefused, within: within, from: Reader.now)' "a motion cover read can't tell a size refusal from a stall, a cancel or a 4xx page"
need "$outcome" 'Answer(outcome: intake.finish(failed: true, cancelled: true)' "a motion cover read cancelled before it starts is refused for a week"
need "$outcome" 'let reader = Reader(intake)' "a motion cover read can't tell a size refusal from a stall, a cancel or a 4xx page"
need "$(body outcome $download)" 'await BoundedFetch.answer(for: request, limit: limit, onlyTooBigRefused: onlyTooBigRefused, within: within).outcome' "ArtworkDownload.outcome drops onlyTooBigRefused on the way to answer, so a motion cover read that times out, is cancelled or gets a 4xx page is refused for a week"
need "$outcome" 'static func answer(for request: URLRequest, limit: Int, onlyTooBigRefused: Bool, within: TimeInterval? = nil) async -> Answer {' "BoundedFetch.answer picks onlyTooBigRefused for a caller that does not say it, so a caller can drop it unseen"
need "$(body pieces $motion)" 'files.count <= ArtworkLimits.motionPieces' "a motion cover's media playlist may list any number of files"
need "$(body pieces $motion)" 'guard entries <= ArtworkLimits.motionPieces else { return nil }' "a motion cover's media playlist may list any number of entries of the same few files"
never "$(cat $motion)" 'maxMovieFiles' "AnimatedArtworkService keeps its own piece limit next to ArtworkLimits"
track=$(body hasVideoTrack $motion)
need "$track" 'ArtworkLimits.isMotionLength(seconds: CMTimeGetSeconds(asset.duration))' "a motion cover video of any length is saved and cropped"
print -r -- "$track" | grep -A1 -F 'guard AddressCheck.isFile(file, inside: folder) else { return false }' | grep -qF 'let asset = AVURLAsset(url: file)' || { print -r -- "FAIL the motion cover check opens an address with AVFoundation without checking it is a file in the folder it was saved to"; fail=1 }
need "$track" 'ArtworkLimits.isMotionVideo(width: Double(size.width), height: Double(size.height))' "a motion cover video of any pixel size is kept"
crop=$(body crop $motion)
need "$crop" 'let limit = CMTime(seconds: ArtworkLimits.motionSeconds, preferredTimescale: 600)' "the motion cover crop does not stop at the length limit"
print -r -- "$crop" | grep -A1 -F 'guard AddressCheck.isFile(file, inside: folder) else { return .failed }' | grep -qF 'let asset = AVURLAsset(url: file)' || { print -r -- "FAIL the motion cover crop opens an address with AVFoundation without checking it is a file in the scratch folder"; fail=1 }
need "$(cat $motion)" 'nonisolated static var motionFolder: URL { cacheFolder }' "the lyric video cannot check that a motion cover file is in the motion cover folder"
need "$crop" 'let length = ArtworkLimits.isKnownLength(seconds: CMTimeGetSeconds(asset.duration)) ? CMTimeMinimum(asset.duration, limit) : limit' "the motion cover crop does not stop at the length limit, or crops a cover that reports no length to nothing"
need "$crop" 'instruction.timeRange = CMTimeRange(start: .zero, duration: length)' "the motion cover crop draws past the length limit"
need "$crop" 'session.timeRange = CMTimeRange(start: .zero, duration: length)' "the motion cover crop writes past the length limit"
never "$crop" 'duration: asset.duration)' "the motion cover crop runs over the whole video, whatever its length"
localize=$(body localizeVideo $motion)
need "$localize" 'switch await crop(scratch, in: FileManager.default.temporaryDirectory, aspect: aspect, output: final) {' "the motion cover crop is not told which folder its scratch file is in"
fetched=$(print -r -- "$localize" | grep -nF 'await movieData(' | head -1 | cut -d: -f1)
room=$(print -r -- "$localize" | grep -nF 'FolderTrim.makeRoom(for: movie.count, in: folder, limit: ArtworkLimits.motionCacheBytes, keeping: isShown)' | head -1 | cut -d: -f1)
written=$(print -r -- "$localize" | grep -nF 'movie.write(to: scratch' | head -1 | cut -d: -f1)
cropped=$(print -r -- "$localize" | grep -nF 'await crop(' | head -1 | cut -d: -f1)
pruned=$(print -r -- "$localize" | grep -nF 'pruneCache(in: folder)' | tail -1 | cut -d: -f1)
checkedAt=$(print -r -- "$localize" | grep -nF 'guard hasVideoTrack(scratch, in: FileManager.default.temporaryDirectory) else {' | head -1 | cut -d: -f1)
[[ -n $fetched && -n $room && -n $written && $fetched -lt $room ]] || { print -r -- "FAIL a motion cover is saved without making room for it in the motion cover budget first"; fail=1 }
[[ -n $written && -n $checkedAt && -n $room && -n $cropped && $written -lt $checkedAt && $checkedAt -lt $room && $room -lt $cropped ]] || { print -r -- "FAIL older motion covers are deleted to make room for a movie that is then refused for its pixel size or length"; fail=1 }
need "$localize" 'let scratch = FileManager.default.temporaryDirectory.appendingPathComponent("scratch_\(UUID().uuidString).mp4")' "the new movie's scratch copy counts against the motion cover budget it makes room in"
[[ -n $cropped && -n $pruned && $pruned -gt $cropped ]] || { print -r -- "FAIL the motion cover folder is not trimmed again after a new cover is moved or cropped into it"; fail=1 }
need "$(body pruneCache $motion)" 'FolderTrim.trim(folder, limit: ArtworkLimits.motionCacheBytes, keeping: isShown)' "the motion cover folder is trimmed to a limit other than ArtworkLimits.motionCacheBytes, or the trim deletes the cover on the lock screen"
[[ -n $room ]] || { print -r -- "FAIL making room for a new motion cover deletes the cover on the lock screen"; fail=1 }
need "$(body isShown $motion)" 'shown.withLock { $0.contains(file.lastPathComponent) }' "the motion cover trim does not know which covers the lock screen shows"
[[ $(grep -cF 'didSet { Self.keepShown([localVideoURL, pinnedArtwork?.file]) }' $motion) -eq 2 ]] || { print -r -- "FAIL the motion cover trim is not told when the lock-screen or pinned cover changes"; fail=1 }
need "$(body keepShown $motion)" 'shown.set(Set(files.compactMap { $0?.lastPathComponent }))' "the motion cover trim is not told when the lock-screen or pinned cover changes"
print -r -- "$(body prepare $motion)" | grep -A1 -F 'pinned.key == choice.id' | grep -qF 'FileManager.default.fileExists(atPath: pinned.file.path)' || { print -r -- "FAIL the pinned lock-screen motion cover is kept after its file is gone"; fail=1 }
never "$(cat $motion)" '200_000_000' "AnimatedArtworkService keeps its own motion cover budget next to ArtworkLimits"
need "$crop" 'session.fileLengthLimit = Int64(ArtworkLimits.motionBytes)' "a cropped motion cover can be bigger than the motion cover byte limit"
variants=$(body bestVariant $motion)
need "$variants" 'if let best = withinCap.max(by: { $0.longEdge < $1.longEdge }) { return best }' "the motion cover's best variant is not the largest within the side limit"
never "$variants" 'codecs.min(' "a motion cover whose every variant is over the side limit is downloaded and then refused"
need "$variants" 'return nil' "a motion cover whose every variant is over the side limit is downloaded and then refused"
print -r -- "$localize" | grep -qE 'func localizeVideo\(.*\) async -> Saved \{' || { print -r -- "FAIL localizeVideo does not tell a refused motion cover from a failed download"; fail=1 }
need "$localize" 'case .refused: return Task.isCancelled ? .failed : .refused' "a motion cover save cancelled at its time limit is refused for a week, or one refused for its size or address is remembered like a network miss"
print -r -- "$localize" | grep -A3 -F 'guard hasVideoTrack(scratch, in: FileManager.default.temporaryDirectory) else {' | grep -qF 'return .refused' || { print -r -- "FAIL a motion cover video refused for its pixel size or length is remembered like a network miss"; fail=1 }
resolved=$(body resolvedMotion $motion)
memo=$(print -r -- "$resolved" | grep -nF 'if await recentlyMissed(misses) { return nil }' | head -1 | cut -d: -f1)
asked=$(print -r -- "$resolved" | grep -nF 'await askModule(' | head -1 | cut -d: -f1)
[[ -n $memo && -n $asked && $memo -lt $asked ]] || { print -r -- "FAIL a motion cover that was refused or missed is asked for again before the memo is checked"; fail=1 }
need "$resolved" 'case .refused: remember(misses, refused: true)' "a refused motion cover is not remembered as refused"
need "$resolved" 'case .failed: remember(misses, refused: false)' "a motion cover whose download failed is not remembered"
print -r -- "$resolved" | grep -A1 -F 'guard let remote = await askModule(module, albumID: albumID, type: type) else {' | grep -qF 'if Task.isCancelled { return nil }' || { print -r -- "FAIL a motion cover lookup cancelled while the module is asked (a quick album skip in Now Playing) is remembered as a 15-minute miss, so the album shows no moving cover anywhere for 15 minutes"; fail=1 }
need "$(body prepare $motion)" 'let misses = ArtworkLimits.motionMissKeys(albumID: albumID, album: target.albumTitle,' "the lock screen remembers a refused motion cover under a key Now Playing never checks"
need "$(body prepare $motion)" 'misses: misses)' "the lock screen does not check or record its misses"
album=$(body albumMotionVideo $motion)
need "$album" 'ArtworkLimits.motionMissKeys(albumID: nil, album: albumTitle, artist: artist, type: type)' "Now Playing and album pages do not check a refusal the lock screen recorded"
need "$album" 'ArtworkLimits.motionMissKeys(albumID: albumID, album: albumTitle, artist: artist, type: type)' "Now Playing and album pages remember a refused motion cover under a key the lock screen never checks"
print -r -- "$album" | grep -A1 -F 'guard let albumID else {' | grep -qF 'if Task.isCancelled { return nil }' || { print -r -- "FAIL an album page or Now Playing lookup cancelled while the Apple album is looked up is remembered as a 15-minute miss"; fail=1 }
remembered=$(body remember $motion)
need "$remembered" 'refusals.put(true, for: key)' "a motion cover refused for its size is remembered only in memory, so every launch downloads it again"
need "$remembered" 'noMotion.missed(key, now: Date())' "a motion cover that could not be fetched is not remembered"
missed=$(body recentlyMissed $motion)
need "$missed" 'if !noMotion.mayTry(key, now: now) { return true }' "a missing motion cover is not checked before the module is asked"
need "$(body freshMisses $motion)" 'CacheMisses(firstWait: ArtworkLimits.motionMissSeconds, longestWait: ArtworkLimits.motionMissSeconds)' "a missing motion cover is remembered for no set time"
need "$(cat $motion)" 'private var noMotion = AnimatedArtworkService.freshMisses()' "a missing motion cover is remembered for no set time"
need "$missed" 'await refusals.restore(key)' "a refusal saved in an earlier launch is not read back"
restoring=$(body restoring $app/Backend/Store/Cache.swift)
need "$restoring" 'memory.peek(key) == nil, !notSaved.contains(key)' "a lookup with no refusal in memory reads the disk again for the same key every time"
need "$restoring" 'notSaved.insert(key)' "a lookup with no refusal in memory reads the disk again for the same key every time"
need "$(body keep $app/Backend/Store/Cache.swift)" 'notSaved.remove(key)' "a refusal recorded after its key was read from disk is not read back once memory drops it"
need "$(cat $motion)" 'isFresh: { _, age in age < ArtworkLimits.motionRefusalSeconds }' "a motion cover refused for its size is remembered for no set time"
shared=$(body sharedSave $motion)
need "$shared" 'if let shared = running[name] {' "a second download of the same motion cover starts while the first one runs"
need "$shared" 'running[name] = SaveJob(job: job, waiting: 1)' "a running motion cover download is not shared with a second caller"
need "$shared" 'running[name]?.waiting += 1' "a caller that joins a running motion cover save is not counted, so the first caller's time limit cancels the save under it and the second caller records a week-long refusal"
need "$shared" 'saving.withLock' "the running motion cover downloads are not kept in Locked"
need "$shared" 'await localizeVideo(remote, aspect: aspect, name: name, wifiOnly: wifiOnly, moduleID: moduleID)' "the shared motion cover download does not save the cover, or does not know which module it is for"
need "$resolved" 'await Self.sharedSave(remote, aspect: aspect, name: name, wifiOnly: wifiOnly, moduleID: module.moduleID)' "the lock screen and Now Playing download the same motion cover twice at once"
[[ $(grep -c 'localizeVideo(' $motion) -eq 2 ]] || { print -r -- "FAIL a motion cover is saved outside sharedSave, so two callers can download the same cover at once"; fail=1 }
checked=$(body checkedMotion $motion)
need "$checked" 'let found = await check.value' "a second lookup of an old motion cover being checked gets nothing instead of waiting for the check"
need "$checked" 'running[name] = check' "a running motion cover check is not shared with a second lookup"
never "$checked" '.inserted }) else { return nil }' "a second lookup of an old motion cover being checked gets nothing instead of waiting for the check"
sweep=$(body sweepMotionFiles $motion)
need "$sweep" 'await keepOwners(of: present)' "the motion cover owner list keeps an entry for every cover ever saved, and rewrites settings.json for each new one"
listed=$(print -r -- "$sweep" | grep -nF 'let present = Set(' | head -1 | cut -d: -f1)
checks=$(print -r -- "$sweep" | grep -nF '_ = await checkedMotion(name)' | tail -1 | cut -d: -f1)
[[ -n $listed && -n $checks && $checks -lt $listed ]] || { print -r -- "FAIL the motion cover owner list is pruned before the launch check removes refused old covers"; fail=1 }
need "$(body keepOwners $motion)" 'owners.filter { present.contains($0.key) || FileManager.default.fileExists(atPath: motionFile($0.key).path) }' "the motion cover owner list keeps entries whose files are gone"
print -r -- "$sweep" | grep -A2 -F 'if FileManager.default.fileExists(atPath: motionFile(name).path) {' | grep -qF 'try? FileManager.default.removeItem(at: file)' || { print -r -- "FAIL an old motion_ file is kept next to its checked motion2_ copy, and the sweep visits it on every launch"; fail=1 }
bake=$(cat $app/Backend/Artwork/BakeSelfTest.swift)
waited=$(print -r -- "$bake" | grep -nF 'await AnimatedArtworkService.checkedMotion("test")' | head -1 | cut -d: -f1)
looked=$(print -r -- "$bake" | grep -nF 'FileManager.default.fileExists(atPath: motion.path)' | head -1 | cut -d: -f1)
[[ -n $waited && -n $looked && $waited -lt $looked ]] || { print -r -- "FAIL the bake test looks for its motion file before the launch sweep's check of it ends"; fail=1 }
asking=$(body askModule $motion)
need "$asking" 'try? await Work.deadline(.seconds(ArtworkLimits.motionCallSeconds)) { @MainActor in' "a module that never answers getAnimatedArtwork keeps the motion cover lookup waiting for the whole session"
need "$asking" '"getAnimatedArtwork"' "the module call with a time limit does not ask for the motion cover"
[[ $(grep -c '"getAnimatedArtwork"' $motion) -eq 1 ]] || { print -r -- "FAIL the module is asked for a motion cover outside askModule, with no time limit"; fail=1 }
need "$shared" 'await Work.value(of: job, within: .seconds(ArtworkLimits.motionSaveSeconds))' "a motion cover host that never finishes keeps the lock-screen prepare busy for the whole session"
print -r -- "$shared" | grep -A2 -F 'guard let saved else {' | grep -qF 'if alone { job.cancel() }' || { print -r -- "FAIL a motion cover save that ran past one caller's time limit is cancelled while another caller still waits on it (that caller records a week-long refusal), or one no caller waits on keeps downloading"; fail=1 }
need "$shared" 'guard shared.waiting > 1 else {' "a motion cover save is cancelled at one caller's time limit while another caller still waits on it"
need "$fetch" 'request.allowsConstrainedNetworkAccess = false' "a motion cover downloads in Low Data Mode"
need "$fetch" 'request.allowsExpensiveNetworkAccess = !reads.wifiOnly' "a motion cover downloads over cellular when Only preload on Wi-Fi is on"
need "$movie" 'var reads = ArtworkLimits.MotionReads(wifiOnly: wifiOnly)' "a motion cover's reads do not know whether Only preload on Wi-Fi is on"
need "$resolved" 'let wifiOnly = ModSettings.shared.preloadWifiOnly' "a motion cover lookup does not read Only preload on Wi-Fi"
gate=$(print -r -- "$resolved" | grep -nF 'guard NetworkPath.mayPreload(wifiOnly: wifiOnly), NetworkPath.isConstrained != true else { return nil }' | head -1 | cut -d: -f1)
[[ -n $gate && -n $asked && $gate -lt $asked ]] || { print -r -- "FAIL a motion cover is asked for on cellular when Only preload on Wi-Fi is on, or in Low Data Mode (each read then fails and the module is asked again every 15 minutes)"; fail=1 }
network=$(cat $app/Backend/Playback/NetworkPath.swift)
need "$network" 'let constrained = path.isConstrained' "the app does not know when Low Data Mode is on"
print -r -- "$network" | grep -A2 -F 'static var isConstrained: Bool? {' | grep -qF 'return lowData.current' || { print -r -- "FAIL the app does not know when Low Data Mode is on"; fail=1 }
tall=$(awk '/\.task\(id: .*modSettings\.animatedCovers/ { copying = 1 } copying { print } copying && /^        }$/ { exit }' $app/Views/NowPlaying/NowPlayingView.swift)
need "$tall" 'if modSettings.animatedCovers, let track = currentTrack,' "Now Playing fetches the tall motion cover when animated covers are off"
print -r -- "$localize" | grep -A2 -F 'guard await claim(name, by: moduleID) else {' | grep -qF 'if made { try? FileManager.default.removeItem(at: file) }' || { print -r -- "FAIL a motion cover saved after its module was uninstalled stays on the phone, or a save whose claim fails deletes a cover another save made (files are named by album, not by module)"; fail=1 }
need "$localize" 'made = (try? FileManager.default.moveItem(at: scratch, to: final)) != nil' "a save whose move failed because the cover is already there deletes that cover when its claim fails"
print -r -- "$localize" | grep -A1 -F 'case .cropped(let cropped, let moved):' | grep -qF 'made = moved' || { print -r -- "FAIL a cropped save whose move failed because the cover is already there deletes that cover when its claim fails"; fail=1 }
need "$crop" 'let moved = (try? FileManager.default.moveItem(at: staged, to: output)) != nil' "the motion cover crop does not say whether it made the saved file"
need "$crop" 'return FileManager.default.fileExists(atPath: output.path) ? .cropped(output, made: moved) : .failed' "the motion cover crop does not say whether it made the saved file"
claimed=$(body claim $motion)
need "$claimed" 'guard serves(moduleID) else { return false }' "a motion cover saved after its module was uninstalled is recorded as that module's"
need "$claimed" 'own(name, by: moduleID)' "a saved motion cover does not record which module it came from"
need "$(body serves $motion)" 'ModuleRegistry.shared.installed.contains { $0.moduleID == moduleID }' "a motion cover save does not check its module is still installed"
[[ $(times 'own(name, by: ') -eq 1 ]] || { print -r -- "FAIL a motion cover's owner is recorded outside the save, so a cover whose caller gave up gets none"; fail=1 }
print -r -- "$resolved" | grep -A1 -F 'case .file(let local):' | grep -qF 'guard Self.serves(module.moduleID) else { return nil }' || { print -r -- "FAIL Now Playing records an album entry for a motion cover whose module was uninstalled during the save"; fail=1 }
print -r -- "$(body prepare $motion)" | grep -A1 -F 'let preview = await ArtworkLoader.uiImage(from: target.artworkURL)' | grep -qF 'guard Self.serves(module.moduleID) else { return }' || { print -r -- "FAIL the lock screen shows a motion cover whose module was uninstalled while its preview loaded"; fail=1 }
uninstall=$(body uninstall $app/Backend/Modules/ModuleRegistry.swift)
removed=$(print -r -- "$uninstall" | grep -nF 'installed.removeAll { $0.moduleID == moduleID }' | head -1 | cut -d: -f1)
forgot=$(print -r -- "$uninstall" | grep -nF 'Covers.forgetMotion(moduleID: moduleID, servedMotion: servedMotion)' | head -1 | cut -d: -f1)
served=$(print -r -- "$uninstall" | grep -nF 'let servedMotion = installed.first(where: { $0.moduleID == moduleID })?.hasCapability("animatedArtwork")' | head -1 | cut -d: -f1)
[[ -n $served && -n $removed && $served -lt $removed ]] || { print -r -- "FAIL uninstalling a module that never served motion covers removes every motion cover when the artwork module failed to load"; fail=1 }
[[ -n $removed && -n $forgot && $removed -lt $forgot ]] || { print -r -- "FAIL an uninstalled module's motion covers stay on the phone"; fail=1 }
forget=$(body forget $motion)
misses=$(body forgetMisses $motion)
need "$misses" 'refusals.invalidateAll()' "a motion cover refused under one module stays refused for a week after another module that could serve it is installed"
need "$misses" 'noMotion = Self.freshMisses()' "a motion cover missed under one module is not asked for from the module installed next"
cleared=$(print -r -- "$forget" | grep -nF 'if servedMotion != false || left.changes { forgetMisses() }' | head -1 | cut -d: -f1)
early=$(print -r -- "$forget" | grep -nF 'guard left.changes else { return }' | head -1 | cut -d: -f1)
[[ -n $cleared && -n $early && $cleared -lt $early ]] || { print -r -- "FAIL uninstalling the motion cover module keeps its refusals for a week"; fail=1 }
installing=$(body installModule $app/Backend/Modules/ModuleRegistry.swift)
need "$installing" 'if info.hasCapability("animatedArtwork") { Covers.forgetMotionMisses() }' "installing a module that serves motion covers keeps another module's refusals for a week"
store=$app/Backend/Store/Cache.swift
all=$(body invalidateAll $store)
need "$all" 'clears += 1' "a refusal read back from disk while the motion refusals are cleared comes back"
need "$all" 'memory = LRUCache(limit: policy.memoryLimit)' "clearing a Store keeps its values in memory"
need "$all" 'loads = [:]' "clearing a Store keeps its running loads"
need "$all" 'Work.io.write { disk.removeAll() }' "clearing a Store keeps its saved files"
need "$(body removeAll $app/Backend/Store/StoreDisk.swift)" 'for url in names where url.pathExtension == "json" {' "clearing a Store's saved files leaves some of them"
need "$forget" 'ArtworkLimits.motionLeft(forgetting: moduleID, servedMotion: servedMotion,' "uninstalling a module does not work out which motion covers were its own, or removes them for a module that never served any"
need "$forget" '|| registry.failedToLoad.contains { $0.moduleID != moduleID }' "uninstalling a module removes every motion cover while the artwork module failed to load and may serve them again"
need "$forget" 'guard left.changes else { return }' "uninstalling a module that never served motion covers drops the lock-screen motion cover"
never "$forget" '        noMotion = [:]' "uninstalling a module clears the motion cover misses outside forgetMisses"
need "$forget" 'FileDefaults.shared.set(left.albums, forKey: Self.albumMotionKey)' "Now Playing still points at an uninstalled module's motion covers"
need "$forget" 'FileDefaults.shared.set(left.owners, forKey: Self.motionOwnersKey)' "the uninstalled module is still listed as the owner of motion covers"
need "$forget" 'Work.later(.utility) { Self.removeMotionFiles(left) }' "an uninstalled module's motion cover files stay on the phone"
need "$(body removeMotionFiles $motion)" 'guard let name = motionName(file), left.removes(name) else { continue }' "uninstalling the module that served motion covers keeps the files saved before owners were recorded"
need "$forget" 'MusicBackend.shared.player.republishNowPlaying()' "the lock screen keeps showing a motion cover whose file was removed"
need "$(body cachedArtwork $motion)" 'showsAlbum(of: track)' "the lock screen drops the motion cover between two songs of one album"
preload=$(body preloadNext $app/Backend/Artwork/LyricVideoStore.swift)
need "$preload" 'renderUnlessReady(track: track, lyrics: lyrics, duration: duration, motion: motionFor(track: track, motion: AnimatedArtworkService.shared.motionAssetURL(for: track)))' "the lyric video for the next song of a moving-cover album pre-renders cover clips it never shows, and renders its first motion clip on the spot at the song change"
never "$preload" 'motion: nil)' "the lyric video for the next song of a moving-cover album pre-renders cover clips it never shows"
need "$(body motionAssetURL $motion)" 'showsAlbum(of: track)' "the lyric video loses the motion cover between two songs of one album"
need "$(body showsAlbum $motion)" 'artworkShown?.shows(album: Self.albumKey(for: track), address: track.artworkURL?.absoluteString, storeID: track.appleStoreID,' "two songs of one album do not share the motion cover, or a song of another album with the same title and artist (a self-titled album) keeps it with no lookup"
never "$(cat $motion)" 'artworkAlbum' "the lock screen matches a song to its moving cover by album title and artist alone, so a self-titled album keeps another's cover"
need "$(body albumKey $motion)" 'ArtworkLimits.motionAlbumKey(album: track.albumTitle, artist: track.coverArtist, type: type)' "the lock-screen album key is spelled apart from ArtworkLimits"
prepared=$(body prepare $motion)
same=$(print -r -- "$prepared" | grep -nF 'target.id == artworkKey || showsAlbum(of: target)' | head -1 | cut -d: -f1)
busy=$(print -r -- "$prepared" | grep -nF 'preparing = true' | head -1 | cut -d: -f1)
[[ -n $same && -n $busy && $same -lt $busy ]] || { print -r -- "FAIL the next song of an album with a motion cover asks the module again and restarts the cover"; fail=1 }
print -r -- "$prepared" | grep -A1 -F 'target.id == artworkKey || showsAlbum(of: target)' | grep -qF 'FileManager.default.fileExists(atPath: local.path)' || { print -r -- "FAIL the next song of an album keeps a motion cover whose file is gone"; fail=1 }
named=$(print -r -- "$prepared" | grep -nF 'if name == artworkName, let current = artwork, let local = localVideoURL,' | head -1 | cut -d: -f1)
cleared=$(print -r -- "$prepared" | grep -nE '^        clear\(\)$' | head -1 | cut -d: -f1)
[[ -n $named && -n $cleared && $named -lt $cleared ]] || { print -r -- "FAIL a song of the same album under another artist spelling drops and restarts the lock-screen motion cover"; fail=1 }
need "$prepared" 'artworkName = name' "the lock screen does not remember which motion cover it shows"
[[ $(print -r -- "$prepared" | grep -cF 'showing(target, albumID: albumID)') -eq 2 ]] || { print -r -- "FAIL the lock screen does not remember which songs and which Apple album its motion cover belongs to, or forgets a song the lookup found to be of the same album"; fail=1 }
print -r -- "$prepared" | grep -A3 -F 'if name == artworkName, let current = artwork, let local = localVideoURL,' | grep -qF 'showing(target, albumID: albumID)' || { print -r -- "FAIL a song the lookup found to be of the shown album is looked up again on every play"; fail=1 }
showing=$(body showing $motion)
need "$showing" 'artworkShown.flatMap { $0.albumID == albumID ? $0 : nil } ?? ArtworkLimits.MotionShown(albumID: albumID)' "the songs shown with one moving cover are kept when another album's cover replaces it"
need "$showing" 'shown.add(album: Self.albumKey(for: target), address: target.artworkURL?.absoluteString, storeID: target.appleStoreID)' "the lock screen does not remember which songs its motion cover belongs to"
need "$(body clear $motion)" 'artworkShown = nil' "a cleared moving cover keeps the songs it was shown with"
saved=$(print -r -- "$resolved" | grep -nF 'if let saved = await Self.checkedMotion(name) {' | head -1 | cut -d: -f1)
[[ -n $saved && -n $asked && $saved -lt $asked ]] || { print -r -- "FAIL a motion cover already saved on the phone is asked for from the module again on every song"; fail=1 }
need "$(body markUsedOnce $motion)" '.insert(file.lastPathComponent).inserted' "a motion cover file's date is written on every lookup"
[[ $(grep -c 'markUsed(' $motion) -eq 2 ]] || { print -r -- "FAIL a motion cover file's date is written outside markUsedOnce, on every lookup"; fail=1 }
exit $fail
