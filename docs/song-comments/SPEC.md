# Backroom: Song comments system (owner's spec, Dec 8 2026)

Kept as the owner wrote it, except the app name: it was written as BACKD00R, and the app is Backroom again (Dec 8). The interactive concepts in the original were drawn as prototypes; their text is kept below as plain lists. Decisions made later live in `docs/song-comments/README.md`.

Since profiles and Friends are done, and Send to Friend is being implemented, you already have most of the user-facing social foundation.

The difficult part of comments isn't the comment interface. It's **making sure every user ends up in the correct discussion, regardless of how their music is stored, named or obtained.**

I'd build one universal discussion per song, with individual recording versions connected through the carousel. Comments should never be tied directly to a user's local file or a specific provider.

## 1. Separate songs, recordings and local files

Concept drawing:
- **Canonical song**: one community discussion across all versions. General comments · Likes · Replies.
- **Version 1**: Original · 3:12. Timestamp references.
- **Version 2**: Alternate · 2:48. Timestamp references.
- **Version 3**: Extended · 4:26. Timestamp references.
- Under the versions: Local MP3, Tracker-linked file, Provider recording.

Each song gets a permanent Backroom ID. Each recording gets its own ID underneath that song. Multiple files and provider references can resolve to the same recording.

This means:

- Renaming a local song doesn't disconnect its comments.
- Deleting and reimporting a file can restore its association.
- Different audio formats of the same recording share timestamped comments when their timelines match.
- Different versions share the general discussion without incorrectly sharing timestamps.
- Switching audio providers doesn't reset community engagement.
- Users can participate in the discussion even when they don't have a playable copy.

## 2. Intelligent song matching

This is where the system needs to be smart enough that users rarely have to manually associate anything.

Use a matching hierarchy, in order of reliability.

| Priority | Matching method | Action |
| --- | --- | --- |
| 1 | Previously confirmed local association | Automatically link |
| 2 | Known tracker recording ID | Automatically link |
| 3 | Verified provider recording mapping | Automatically link |
| 4 | Audio fingerprint and timeline match | Automatically link if sufficiently reliable |
| 5 | Artist, title, duration, album and version metadata | Suggest a match |
| 6 | Partial or conflicting metadata | Ask user to choose |
| 7 | No match whatsoever | Offer to create a post |

Tracker and provider identifiers should be namespaced by their source, so two modules using the same ID don't accidentally identify different songs as identical.

### Matching interface

Concept drawing, "Community match found" (fictional recording information):
- Your local recording: **Song Title (alt take).mp3**, Artist · 3:12.
- Possible matches: Song Title — V2, 3:12 · Alternate recording · 84 comments, Strong match. Song Title — V1, 2:54 · Original recording · 84 comments, Possible match. Song Title — V3, 3:48 · Extended recording · 84 comments, Possible match.
- Buttons: Link Recording. None of these match.

**Do not show this prompt every time someone imports music.** Only show it when they open the comments of an ambiguously matched song, or when reviewing their import report.

### Matching edge cases

| Scenario | Handling |
| --- | --- |
| Same song, MP3 vs. FLAC | Same recording if audio and timeline match |
| Renamed file | Preserve existing association |
| Misspelled song title | Normalize metadata and search aliases |
| Unreleased song has multiple names | Maintain aliases under canonical song |
| Two unrelated songs with identical names | Check artist, recording evidence and identifiers |
| Different verse or featured artist | Separate recording under the song when appropriate |
| Clean vs. explicit | Separate versions |
| Slowed, sped-up or pitched | Derived recording with its own timeline |
| Fan remix or mashup | Separate recording or song with relationships to originals |
| Extra silence at beginning | Apply a verified timeline offset |
| Trimmed studio session | Map retained sections when possible; otherwise separate version |
| Entire session containing multiple songs | Session object with links to individual songs |
| Unknown recording of a known song | Link general discussion; leave recording unresolved |
| Completely unknown song | Offer to create a community post |

That second-to-last edge case is important. **Users shouldn't need to identify the exact recording to read or write general comments.** Only timestamped functionality requires recording-level identification.

## 3. The comments interface

I'd put a comments button alongside Lyrics and Queue in Now Playing.

Concept drawing, "Comments" (interactive prototype; switch versions, filter comments or post a simulated comment; nothing is submitted to a server):
- Header: Song Title · 4 comments in preview. Version switcher V1 V2 V3. Filter: All versions / This version. Sort: Top.
- @archive: "this should've made the album" · 142 · Reply
- @session, V1 · 0:48: "the original verse is so much better" · 86 · Reply
- @untitled, V2 · 1:24: "this beat switch is insane" · 64 · Reply
- @vault, V3 · 0:00: "skip the studio chatter at the beginning" · 32 · Reply
- Composer: Attach timestamp · V2 · 1:24

The key behavior is that the comment section stays mounted when the user swipes between recordings. Only the waveform, relevant timestamps and version filter change.

### Three types of comments

| Type | Example |
| --- | --- |
| General | "This should've made the album." |
| Version-specific | "V2 has better production." |
| Timestamped | "This verse at 1:24 is insane." |

All three exist in the same discussion.

The default feed should show all versions. The **This version** filter includes general comments and comments relevant to the selected recording.

When a user taps a timestamp:

- Same recording: seek immediately.
- Another available recording: offer to switch and seek.
- Recording unavailable: show which version the comment refers to.
- Unknown recording: don't seek to a potentially incorrect position.
- Recording with a verified timeline offset: translate the timestamp.

Never replace the entire listening queue just because someone taps a comment.

## 4. Creating new community posts

You don't want five separate posts for the same song because five users imported it with different names.

I'd use **lazy post creation**.

Every song can display a comments button, but the server doesn't have to create a discussion record for every imported file.

When the first person wants to comment on an unmatched song:

1. Search for existing song identities using its metadata and available identifiers.
2. Present potential matches.
3. If none are correct, offer to create a new community post.
4. Validate the proposed metadata and check for duplicates again on the server.
5. Create the canonical song and publish the comment in a single transaction.

Use database uniqueness constraints for known source identifiers. This prevents two users simultaneously creating separate posts from the same tracker entry.

Unknown songs without reliable identifiers can still have provisional posts. They can be reconciled later.

### What happens when two posts are duplicates?

Authorized community curators or administrators should be able to merge them.

When merging:

- Preserve comments, replies, likes and original authors.
- Preserve recording-specific timestamps.
- Redirect old IDs to the surviving post.
- Update local associations when clients next connect.
- Store the merge in an audit history so it can be reversed.

Incorrect merges are arguably worse than duplicates. Don't automatically merge entire discussions based on fuzzy metadata alone.

If a post needs to be split because two unrelated songs were incorrectly grouped, use the original recording associations to redistribute comments. Ambiguous general comments require review.

This is another place where your Git-style philosophy makes sense: community metadata changes should be reversible.

## 5. Jev moderation pipeline

You already intend to use Jev, so I'd separate **permission to publish** from **eligibility for rewards**.

A comment can be perfectly acceptable without contributing enough to earn Pro.

Pipeline: User submits comment → **Backend validation** (Authentication · Rate limits · Duplicate checks) → **Jev evaluation** (Abuse · Spam · Relevance · Reward quality) → one of: **Publish**, reward eligible; **Publish**, no reward; **Hold or reject**, review if uncertain.

Give Jev contextual information rather than evaluating raw comment text in isolation.

| Input | Purpose |
| --- | --- |
| Comment text | Evaluate content |
| Song and artist | Establish relevance |
| Recording/version metadata | Understand version references |
| Parent comment | Understand replies |
| Recent comments from the account | Identify repetitive behavior |
| Timestamp or annotation | Understand the contribution type |

Treat all user-generated text as untrusted input. Jev's classification criteria should remain separate from instructions contained in comments.

### Example moderation decisions

| Comment | Publish | Reward |
| --- | --- | --- |
| "fire" | Yes | No |
| "the beat switch at 1:24 is crazy" | Yes | Potentially |
| "V2 has the longer outro" | Yes | Potentially |
| "this song is terrible" | Yes | Depends on substance |
| Funny, relevant joke | Yes | Potentially |
| Same comment pasted across 20 songs | Reject or limit | No |
| Targeted harassment | No | No |
| Unauthorized download solicitation | No | No |

Jev can judge whether a comment appears relevant, but it cannot establish whether a timestamp claim is factually correct solely from the text. Community feedback and reports handle that distinction.

Don't moderate negative music opinions simply because they're negative.

## 6. Edge cases involving users

These matter once people actually start interacting.

| Scenario | Expected behavior |
| --- | --- |
| User changes username | Existing comments reflect current username |
| User deletes comment with replies | Display a deleted-comment placeholder |
| User edits a comment | Show edited indicator and reevaluate moderation |
| User edits a timestamp | Validate against recording duration |
| User blocks another person | Hide interactions in both directions |
| User unfollows a friend | Comments remain; friend prioritization disappears |
| User deletes account | Remove personal identity and associated data according to deletion policy |
| User reports comment | Send to moderation queue; offer immediate local hiding |
| User posts while offline | Save locally as pending and submit when connected |
| User taps submit twice | Idempotency key prevents duplicate publication |
| User loses connection while posting | Retry without creating duplicates |
| User is suspended | Disable posting server-side |
| User has no account | Allow public reading; require account to participate |
| Private listening session | Do not automatically publish listening activity |
| User deletes local audio | Their public comments remain |
| User has explicit content restrictions | Apply appropriate visibility settings |

For replies, I'd use one level of visual nesting, with deeper replies referencing the user being addressed. Unlimited nested threads are awkward inside a music player.

Also reuse your existing notification system for comment replies, mentions and reactions. Group notifications so a popular comment receiving 200 likes doesn't generate 200 alerts.

## 7. Comment discovery and ranking

Don't default to purely chronological ordering. The best comments on an old song could have been written months ago.

Offer sorting options for **Top, Newest, Friends and Timeline**.

For Top, combine likes, unique engagement, freshness and version relevance. Avoid ranking purely by likes because the earliest comments would otherwise dominate permanently.

Friends should receive a visibility boost, but not overwhelm relevant community discussion.

### While listening

The waveform can show a small number of relevant comment markers. When playback reaches a marker, optionally display a subtle comment preview.

For a recording with thousands of comments:

- Cluster nearby timestamps.
- Load comments only near the current playback region when needed.
- Display the highest-ranked comment in each cluster.
- Let users expand the cluster to read more.

Don't render thousands of profile pictures across a three-minute waveform.

## 8. Prepare for studio-session annotations now

Even if structured annotations aren't launching immediately, allow comments to reference an optional time range.

Concept drawing, "Studio Session" · 12:48:
- **Studio chatter**: 0:00–1:55 · Community annotation · Skip
- **First complete take**: 1:55–4:52

You only need two optional fields initially: `start_ms` and `end_ms`.

Later, annotations can become structured chapters, recommended skips, verse markers and recording highlights without fundamentally changing the comments database.

Keep these annotations advisory. A malicious user shouldn't be able to make everyone automatically skip half a song.

## 9. Suggested database structure

Assuming you're using your existing Supabase backend, I'd use something along these lines.

| Table | Responsibility |
| --- | --- |
| `songs` | Canonical song identities |
| `song_aliases` | Alternate titles and naming variations |
| `recordings` | Individual recording versions |
| `recording_sources` | Tracker and provider identifier mappings |
| `song_redirects` | References from merged identities |
| `comments` | General, version-specific and timestamped comments |
| `comment_reactions` | Likes and other reactions |
| `comment_reports` | User reports |
| `moderation_events` | Jev decisions and review history |
| `contribution_events` | Future Pro reward progress |

Local file associations can remain on-device, with optional private cloud synchronization.

The main comment object would look approximately like this:

```
type Comment = {
  id: string
  song_id: string
  recording_id: string | null
  author_id: string
  parent_id: string | null

  body: string

  start_ms: number | null
  end_ms: number | null

  status: "pending" | "published" | "hidden" | "deleted"

  created_at: string
  updated_at: string
}
```

The important constraints:

- A recording must belong to the specified song.
- A timestamp requires a recording ID.
- A timestamp cannot exceed the recording duration when known.
- An ending timestamp cannot precede its starting timestamp.
- A reply must belong to the same discussion as its parent.
- Users can modify only their own comments.
- Moderation status and reward eligibility cannot be manipulated by clients.
- Each user can react only once per reaction type per comment.

Enforce these on the backend, not just SwiftUI.

Use Supabase row-level security for access controls, and keep moderation, rewards and canonical identity changes behind trusted server-side operations.

## 10. Keeping operating costs low

Jev isn't likely to be your biggest expense here. Database reads, realtime traffic, notifications and potentially fingerprint matching become more important as usage increases.

I'd implement the following behavior:

- Load comment counts in batches rather than requesting them individually for every song.
- Fetch the first 20–30 comments when the comments view opens.
- Use cursor-based pagination.
- Cache previously viewed discussions locally.
- Subscribe to realtime updates only for discussions currently being viewed.
- Fetch timestamp markers separately from full comment objects.
- Calculate reaction counts on the backend.
- Run Jev when comments are created or materially edited, not when they are read.
- Evaluate reward eligibility separately so repeated edits cannot generate multiple credits.
- Keep audio files out of the comments infrastructure.

A user importing 10,000 songs shouldn't automatically trigger 10,000 independent network requests.

## 11. What to implement first

1. **Canonical song identity** (critical dependency): Song IDs, recording IDs, tracker mappings, local associations, aliases.
2. **Basic comments backend**: Create, read, edit, delete, reply, like, report and block. Jev moderation.
3. **Now Playing integration**: Comments sheet, shared discussion, commenter profiles and version filtering.
4. **Timestamp interactions**: Waveform markers, seek actions, alternate recording handling and time ranges.
5. **Community identity management**: Duplicate post merging, incorrect associations, moderation tools and audit history.
6. **Growth mechanics**: Twenty-song Pro challenge, shareable comments, friend prioritization and structured annotations.

I'd hold off on building an advanced audio fingerprinting engine initially. Your tracker mappings and manually confirmed associations are enough to test the core experience. Add fingerprinting once actual unmatched recordings demonstrate the need.

This specification assumes your existing accounts, profiles and social infrastructure can be reused; I haven't inspected your current implementation or database schema.

**The fundamental design rule: a file is replaceable, a recording is identifiable, and a song is a permanent community object.** Get that relationship right and your comments, annotations, carousels, lyrics, AutoMix posts and import reports can all build on the same foundation.
