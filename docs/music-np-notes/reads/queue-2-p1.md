# queue-2-p1 reads (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/queue-2-p1.c (1132 lines, read in one pass). Three functions. All three belong to `NowPlayingQueueViewController` (class from the caller comments in the source; the symbols are FUN_ names). Notes below report only what the code shows; anything else is marked "inferred" or "Unsure".

## 0x1002efb04 NowPlayingQueueViewController::collectionView:didSelectItemAtIndexPath: (body; symbol FUN_1002efb04)
- Does: Handles a queue row tap. Deselects the row, reads the tapped item from the diffable data source, and branches on the item's enum case. Three paths: (A) the "Up Next" header-style item is tapped, so it collects the song models of snapshot section 2 and hands the resulting `[MusicKit.Track]` to the delegate; (B) section identifier 0, so it builds a PlaybackIntentDescriptor and sends an insert command to the Player; (C) section identifier 2 to 4, so it sends a change command for the tapped item. Both B and C enqueue a MainActor Task. Returns 0 (nil) in most early exits.
- Fields r/w:
  - `NowPlayingQueueViewController::_playerResponse` (read; nil returns 0 immediately).
  - `NowPlayingQueueViewController::dataSource` (read; nil traps via SoftwareBreakpoint).
  - `NowPlayingQueueViewController::upNextSectionMinY` (read; passed to a scroll call).
  - `NowPlayingQueueViewController::currentSection` (write = 3 in paths B and C).
  - `NowPlayingQueueViewController::delegate` (weak load, read; if non-nil the delegate is called in path A).
- Calls out:
  - objc_stub::FUN_10101aea0(self, indexPath bridged, 1). Inferred: `deselectItem(at:animated:)`.
  - `UICollectionViewDiffableDataSource.itemIdentifier(for:)`, `.snapshot(for:)`, `.snapshot()`.
  - `NSDiffableDataSourceSnapshot.sectionIdentifiers`, `NSDiffableDataSourceSectionSnapshot.items`, `IndexPath.section`, `IndexPath._bridgeToObjectiveC`.
  - Equality helper FUN_100455014(item, tag-4 value). Inferred: `item == .<header case>`.
  - FUN_100451a10() returns Bool; false branch goes to the capability check. Inferred meaning.
  - `ApplicationCapabilities.shared` and FUN_10002aecc, then `local_f8[8] & 1` (a Bool flag from it).
  - FUN_1004518c8() returns an object; nil returns 0. Inferred: the queue's model object.
  - `SubscriptionUpsellPresenter.present(for:)` with Placement case 1.
  - Path A: `objc_stub::tracklist`, FUN_10101b300, `itemAtIndexPath:`, `metadataObject`, `innermostModelObject`, `_swift_dynamicCastObjCClass` to `MPModelSong`. The collected songs are converted to `MusicKit.Song`, `MusicKit.MusicVideo` (via `LegacyModelObjectConvertible` init), wrapped as `MusicKit.Track`, and appended to a new array.
  - Path A delegate call: `FUN_100734844(0, delegate, tracks, FUN_100300660, closure ctx)`. Inferred: a delegate callback with the tracks and `_playerResponse`.
  - Path B: FUN_1002ee974(valueBuf, indexPath) builds a PlaybackIntentDescriptor (inferred). `PlaybackIntentDescriptor.intent` gives `MPCPlaybackIntent`, then `OrderedSet(_uniqueElements:)` (FUN_1001e0a64 path). Player command witness `*(DAT_1014d28b8 + 0x2f8)` is called as a Bool-returning perform. Inferred: `Player.perform(_:)`. Also `Player.InsertCommand`, `Player.ChangeCommand`, `Player.PlaybackCommand` metadata.
  - Path C: item lookup with tracklist, FUN_10101b300, `itemAtIndexPath:` at 0, then `Player.ChangeCommand`.
  - Success path (B and C): FUN_1002d3678() gives an object, then objc_stub::FUN_101027320(obj, 0, upNextSectionMinY, animated). Inferred: scroll to the Up Next section. FUN_1002d47a0(oldSection) is called after the section is set to 3. Inferred: a section-changed helper.
  - Concurrency: `__sScM6sharedScMvgZ` (MainActor.shared), `Actor.unownedExecutor`, `swift_task_create`, `swift_allocObject` for the Task context.
  - Command array: `_swift_allocObject` of 0x70 bytes (path B, count 2, capacity 4, element stride 0x28) and 0x48 bytes (path C, count 1, capacity 2). Then `Player.perform` on a PlaybackCommand, and on success an append (FUN_100114a24 and FUN_100068cb4).
- Values:
  - Section identifier comparisons: raw byte `bVar5`. `< 2` splits into 0 (path B) and 1 (return 0). `2..4` goes to path C. `>= 5` returns 0.
  - `snapshot(for:)` argument is literal `2` (path A, section 2).
  - Enum tag stored as `4` (`_swift_storeEnumTagMultiPayload(..., 4)`) before the equality check.
  - `currentSection` set to literal `3` in paths B and C.
  - Placement enum case `1` for `SubscriptionUpsellPresenter.present`.
  - Array element counts: path B header count 2, path C header count 1 (the 0x70 and 0x48 allocations).
  - Change-command payload literal `1` (path B, element 1 at offset 0x48).
  - `animated` argument: 1 for the deselect call and for the scroll in path B; 0 for the scroll in path C.
  - Task flags `0x1c00 | (TaskPriority byte)` (MainActor path). Inferred: task creation flags.
  - Enum case pattern: `2 < iVar8 - 2U` for multi-payload case tags 0 and 1 and >= 5 (path A).
- Unsure:
  - Exact enum type names for `DAT_101422ef0`, `FUN_100454964` (item type), and `FUN_100451a10`'s predicate.
  - Exact delegate method name (FUN_100734844 is unnamed).
  - Whether `PlaybackIntentDescriptor` intent is `Player.InsertCommand` or a different case.
  - The return type (returns 0 or a propagated value; likely void in Swift).
  - Async task bodies are referenced only as `DAT_1010ff0a8`, `DAT_1010ff0b0`, `DAT_1010ff080`, `DAT_1010ff090`.

## 0x1002fe2a8 NowPlayingQueueViewController::collectionView:willPerformPreviewActionForMenuWithConfiguration:animator: (by caller comment; symbol FUN_1002fe2a8)
- Does: Context-menu preview action handler. Takes the `identifier` of the UIContextMenuConfiguration, casts it to `IndexPath`, and checks an item via FUN_1002ee16c. If the check passes, it adds a completion block to the animator (weak self captured). Otherwise it calls the animator with nil.
- Fields r/w: none directly. Self is captured weakly (`_swift_unknownObjectWeakInit` on a new box, not a field).
- Calls out:
  - `objc_stub::identifier(configuration)`.
  - `_swift_dynamicCast` to the type at `DAT_10142edd0`. Inferred: `IndexPath`.
  - `_$s10Foundation9IndexPathVMa` metadata accessor, FUN_100005760.
  - FUN_1002ee16c(indexPath). Inferred: item validity check.
  - `objc_stub::FUN_101016b00(animator, block)`. Inferred: `addCompletion`.
  - `objc_stub::FUN_10102a300(animator, 0)` (fallback, always reached when cast or check fails). Inferred: animator call with nil.
  - Block: `__Block_copy`/`__Block_release`, invoke FUN_100300374, dispose FUN_10005604c.
- Values: block flags `0x42000000` (block literal header, ignore). No UI constants.
- Unsure: What FUN_1002ee16c checks. Exact animator selector.

## 0x1002fe560 NowPlayingQueueViewController::collectionView:contextMenuConfigurationForItemAtIndexPath:point: (by caller comment; symbol FUN_1002fe560)
- Does: Builds a UIContextMenuConfiguration for a queue row. Gets the item at the index path, converts its model to `MusicKitInternal.GenericItem`, sends a `MetricsEvent.Page` (`UpNext` / `NowPlaying`), reads GroupActivities state and the metrics context, builds a `ContextMenuPreview.ViewModel`, then creates the configuration with preview and action provider blocks. Returns the configuration object (ID), or 0 on early exit.
- Fields r/w:
  - `NowPlayingQueueViewController::dataSource` (read; nil traps).
  - `NowPlayingQueueViewController::delegate` is not read here, but self is captured strongly and weakly in closures (`_swift_unknownObjectWeakInit`).
  - Reads `_TtC9MusicCore22GroupActivitiesManager::maxParticipantsCount` (through `GroupActivitiesManager.shared`).
- Calls out:
  - `itemIdentifier(for:)` on the diffable data source; `objc_stub::innermostModelObject`; FUN_1004518c8 (model object, nil returns 0).
  - `MusicKitInternal.GenericItem` init from MPModelObject (`_$s16MusicKitInternal07GenericA4ItemO01_abC12_MediaPlayerEyACSgSo13MPModelObjectCcfC`).
  - `_$s10Foundation3URLVMa` (URL metadata; a nil URL is stored).
  - `_$s9MusicCore12MetricsEventV4PageV14pageIdentifier...` init, FUN_100112ac4 (inferred: builder step).
  - `MetricsReportingController.shared`, `objc_stub::sharedApplication` (UIApplication.shared), FUN_100304bec (inferred: object from the app; cast to a protocol check with `TargetProtocolDescriptor_101190bd0`, then FUN_100930f74 returns a 16-byte pair).
  - `GroupActivitiesManager.shared` (once-init FUN_10036e818), `GroupActivitiesManager.hasJoined`, `.participantsCount`.
  - FUN_100194c70 and FUN_100223e98 (inferred: builder/initializer for the ViewModel).
  - `objc_stub::FUN_1010192a0(UIContextMenuConfiguration class, indexPath bridged, previewBlock, actionBlock)`. Inferred: `init(identifier:previewProvider:actionProvider:)`.
  - Blocks: preview FUN_100909710 / FUN_1002ff514; action FUN_100909758 / FUN_1002ffb24 (context lVar29).
  - `_swift_allocObject` closure contexts with strong self and weak self box.
- Values:
  - `MetricsEvent.Page` strings: `0x7478654e7055` plus length `0xe600000000000000`, decoded as "UpNext" (6 bytes). `0x6979616c50776f4e` plus `0xea0000000000676e`, decoded as "NowPlaying" (10 bytes). Inferred: pageIdentifier "UpNext", pageType "NowPlaying".
  - Writes `puVar23[1] = 6` and `puVar23[0] = 0` on the context struct. Unsure what 6 means.
  - Stores Bool `hasJoined` (`& 1`) at struct offset, then `participantsCount` and `maxParticipantsCount` (8-byte each) into the same struct (inferred: MetricsReportingContext). `ContextMenuPreview.ViewModel` written at field offset from `lVar21`.
  - Stack flag bytes `-8 = 2`, `-0x20 = 1`, `-0x18/-0x10 = 0` (Unsure: enum or optional tags).
  - Block flags `0x42000000` (ignore).
- Unsure:
  - What `TargetProtocolDescriptor_101190bd0` is.
  - Meaning of the pair from FUN_100930f74.
  - Exact MetricsEvent.Page labels (only the two strings are decoded).
  - Exact contents of the preview and action closures.

## Summary
- Classes covered: `NowPlayingQueueViewController` only (3 functions: didSelectItemAtIndexPath body, willPerformPreviewAction, contextMenuConfigurationForItemAtIndexPath). CarPlay code: none in this batch.
- Flows seen:
  1. Row tap (`didSelect`): deselect, then one of three paths. A: collect section-2 songs to `[Track]` and call the delegate. B: section 0 insert via PlaybackIntentDescriptor into Player, then scroll to Up Next and set `currentSection = 3`. C: section 2–4 change command for the tapped item, same scroll and section set. B and C enqueue a MainActor Task.
  2. Context menu build: item to GenericItem, MetricsEvent.Page("UpNext", "NowPlaying"), GroupActivities state, then `UIContextMenuConfiguration` with preview and action blocks.
  3. Context menu preview action: check item (FUN_1002ee16c), then add a completion to the animator, or call it with nil.
- Most important addresses:
  1. `0x1002efb04`: row tap dispatch (paths A, B, C).
  2. `0x1002fe560`: context menu configuration builder (metrics strings "UpNext"/"NowPlaying").
  3. `0x1002fe2a8`: preview action (animator completion).
  4. `0x1002f0584` region: path A exit (track array to delegate).
  5. `0x1002f0a54`: shared return/release tail for B and C (Player command, Task dispatch).
