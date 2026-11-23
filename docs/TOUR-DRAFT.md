# Guided tour: rough draft

Each step lists where it points (the name the code uses), the text the user reads, and whether the user must act. Every step also advances with a swipe right, so that is not listed again.

1. **Points at:** tab `AppTab.home` ("Home", HomeExploreView)
   **Text:** Home is where you find new music to explore.
   **User action:** No

2. **Points at:** tab `AppTab.radio` ("Stats", RadioView)
   **Text:** Stats shows what you play most, by song, album and artist.
   **User action:** No

3. **Points at:** tab `AppTab.library` ("Library", LibraryView)
   **Text:** Everything you add lives here, sorted into albums, artists and playlists.
   **User action:** No

4. **Points at:** album row opened from Library (LocalAlbumView)
   **Text:** Tap any album to see its songs and play them.
   **User action:** Yes, the tour waits for the user to tap an album.

5. **Points at:** search, opened by pulling down on Library (SearchView)
   **Text:** Pull down on Library to search songs, albums and artists.
   **User action:** Yes, the user pulls down to open search. See question 2.

6. **Points at:** mini player bar (LNPopup bar, `MiniBarFrame`)
   **Text:** The bar above the tabs is your player. Swipe it to skip.
   **User action:** Yes, a song must be playing for the bar to show. Otherwise this step has no spotlight.

7. **Points at:** full player (NowPlayingView)
   **Text:** Tap the bar to open the full player with queue and playback options.
   **User action:** Yes, the user taps the bar. The tour can press it for them.

8. **Points at:** lyrics pane (LyricsPane), inside the full player's queue (QueueListView)
   **Text:** Lyrics follow along as songs play, and you can add your own file.
   **User action:** Yes, the user opens the queue. Exact entry point is not yet confirmed in code.

9. **Points at:** Settings (BackendSettingsView), opened by pulling down on Library
   **Text:** Settings holds your accounts, look, files and modules.
   **User action:** Yes, the user pulls down on Library and taps Settings. See question 2.

10. **Points at:** Files row in Settings (DirectoryListingView, "Files")
    **Text:** Files holds your songs. Use Import audio to add more.
    **User action:** No

11. **Points at:** Modules row in Settings (ModulesScreen)
    **Text:** Modules add extra sources, like lyrics and search.
    **User action:** No

12. **Points at:** tab `AppTab.create` ("Create", CreateView)
    **Text:** Upload your own tracks, keep every version, and share them privately.
    **User action:** Yes, sign-in is needed before the user can upload. See question 1.

13. **Points at:** Library tab, where the tour ends (`TourController.finish`)
    **Text:** You're all set. Swipe once more to start listening.
    **User action:** No

## Questions for the owner

1. Create needs sign-in. Keep the Create step with a sign-in action, or drop Create from the tour?
2. The tour cannot pull down. Search and Settings can be text-only with no press, or the tour can open them for the user. Which?
3. Start the tour on Home, or on Library as the placeholder does?
4. Keep Modules, or cut it to keep the tour short?
