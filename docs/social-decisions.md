# Social: the owner's decisions (read before any Social work)

Every Social chat reads this first and adds each new owner decision here the moment it's made. Never drop or reinterpret a line. If the owner changes their mind, edit the line and date it.

## Concept
- Airbuds-style, not Untitled. There are no posts: listening is shared automatically with friends.
- Replies and reactions to a listen are private 1:1, never public threads. There are no like counts anywhere.
- Each feature gets a layout that fits it. Never copy Library's look. Hero moments, not compact rows. Share only the basics (glass, fonts, accent). Changed Dec 11 (owner): Find Friends is "identical to library, except it searches for friends" (Search's glass bar and rows), and names fade out like Library's instead of ending in dots.
- No stories, ever.
- Safety: no map or location, ever. Strangers can't message you. Follows need accepting.

## Pages
- Swipe pages: Library → Social → Settings (owner, Nov 29 night: Inbox is no longer a swipe page). No extra toolbar buttons. The top bar holds only your profile picture. Changed Nov 30 (owner picked A): a search button sits left of your picture in the Social top bar and opens Find Friends (search names, Add / Requested / Accept, your friends and requests).
- On Social the bottom-right floating circle is a bell (not Favorites). Tapping it is the only way into Inbox: Social slides down and Inbox comes down from above it, like a vertical page change (owner, Nov 29 night).
- Swipe down on a page = search (Social: find friends; chats: search chats). Social's swipe down now opens Inbox (owner, Nov 29 night).

## Social page
- Top row, Instagram Notes style: each note is the song's album art, the friend's profile picture small and floating on its bottom-left corner, hanging just below the art like the round 5-6 cards (owner, Nov 29: preferred that corner), then the song name and artist under it. NO friend names. No giant covers.
- Chats sit right under the notes. iMessage-style bubbles with no names. Glass on bubbles, album art and profile pictures. Swipe left to see exact times.
- NO unread dots anywhere.
- Tapping a listen opens a private reply as a half sheet that can be pulled up to full screen. The text box and reactions are liquid glass. What each person says sits under their name.
- Long-press a listen: Add to Favorites, Go to Artist, Add to Playlist, Share Song, Report. There's no Share button on listens.

## Inbox
- A vertical notifications-style list, NOT a grid. Only reactions and weekly recaps, no messages.
- Reactions: stamped big on the song's cover, with no words under them (approved). Custom reaction art may come later.
- Weekly recap: one special card that opens a reveal. The album of the week must feel like a surprise. "Share", not "Send to a friend". Top artists on a podium: #1 in the middle and biggest, #2 left and #3 right at the same size, with tracks played under each. Podium B (medals: gold, silver, bronze rings on a dark stage), no rising animation (owner, Nov 29). Reveal A, hidden until tapped (owner, Nov 29 night).

- Reactions land in the friend's Inbox: the cover fills the screen with the reaction stamped across it, with a Reply button.
- Reply sheet header: the friend's picture and name (no "Only <name> sees your reply" since Nov 29 night); quick reactions and a reply field at the bottom.
- Chats: your reply shows in the chat with the song it was about.

## Profile and school
- Ghost mode on your own profile: 1 h, 24 h, 48 h, or until off.
- People you haven't added: favorites, favorite 4, what they're known for, shared friends (rough draft approved). Profile song dropped (owner, Dec 11).
- School page approved: no footer, the school's own Top 50 (no global chart). Top tracks show who played them. Tap an artist to see its listeners with #1/#2/#3 badges, plays, time listened, and which of that artist's songs each person plays. Names are shown, with an opt-out switch in Settings.
- Settings approved: school rankings switch, friend requests, who can message, favorite 4. Profile song dropped (owner, Dec 11).

## Process
- Stills before building. ONE link: https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z. It shows only the current approved design (owner, Nov 29: no older rounds when scrolling). Every approved screen lives on it; old rounds are archived in docs/social-stills-archive/, not linked.
- Round 7 approved (owner, Nov 29: "the best it's been"). Build from the stills and this file, with the app's shared glass, fonts, spacing and corner radius, not the sketch's. The recap reveal is A, hidden until tapped.
- Change only what the owner asked. Design drift makes the owner angry.
- Keep the current icons for now (custom icons maybe later, app-wide).

## Approved for building (owner, Nov 29 night: "we're basically ready to put it on the device")
- Approved as is: Social, Inbox, friends list, pick a reaction, landing in Inbox, chats, school page, artist listeners, podium.
- Recap reveal is A, but hidden until tapped (cover face-down or blurred), then it lands with A's animation. Owner: A's landing is loved, but "it's not really a reveal".
- Send buttons are a message icon, never the word "Send". Superseded Nov 29 night: no send button, the keyboard's send key sends.
- "Favorite" / "favorite for you" wording is just "Favorites".
- Profile of someone you haven't added: no footer about listens and chat opening once you've added each other.
- The listen row (heart + reply) stays behind the long-press menu and the reply sheet.
- The reply sheet uses the big stamped reactions, not a small emoji row.
- Big reactions go to Inbox only, never full size in the chat.
- The recap keeps your sign (e.g. Night Owl), top 3 tracks and the top 5 artists podium (B).

## Owner, first phone look (Nov 29 night)
- The notes row scrolls sideways.
- Notes are newest first, latest on the left. Tapping a note shows when they listened ("Now" or a time).
- Every tappable thing gives press feedback. Holding a chat bubble lifts it with the system press and opens a menu.
- No send button next to a text field: the keyboard's send key sends. (Replaces "message icon" for send.)
- In a chat's top bar the person's name sits to the right of their picture, not under it.
- Every element on Social, Inbox and chats responds to a tap; anything not built yet opens a simple placeholder, never nothing.

## Owner, build 11:40pm (Nov 29 night)
- Swipe up and down between Social and Inbox (Inbox above Social); the bell still toggles. This replaces pull down on Social = find friends (find friends needs a new place).
- Bell: outline with no notifications, filled when there are, with the count next to it.
- Library Favorites star: filled when you have favorites, outline when not.
- Reply sheet: twice the padding around the reply field so its glass never overlaps the sheet's edge when touched.
- No "Only <name> sees your reply" text.
- Tapping someone's name or picture anywhere opens their profile.
- Reaction glass circles are bigger.
- Tapping a song anywhere in Social (a note's song, a chat's song card, a reaction's cover) plays it in the app's player: from the library if it's there; otherwise the full song through online playback on a paid plan, or Search's 30-second preview on free. Until plans exist, Debug treats everyone as paid.

## Backend (approved by the owner Nov 30 via ab-13; phone alerts wait for the paid Apple account, the bell count stays in-app until then; each rule is tested with a throwaway user before the live backend changes)
- Where: the existing Supabase database holds everything Social, with per-row read rules. Cloudflare runs timed jobs (weekly recap every Sunday, cleanup) and push sending, and holds profile pictures next to the app's other files. Emailit sends email only (friend request and weekly recap emails, each with an unsubscribe link). Phone push needs Apple's push service, which needs the paid Apple account.
- Stored: profiles grow a display name, profile song, favorite 4, school, ghost-mode end time and settings (school rankings opt-out, who can message, friend requests on/off). Friends: one row per request, pending until the other person accepts; accepted both ways = friends. Live listening: one "now playing" row per person (song, time), replaced on each song, never a history beyond the week the recap needs; nothing saved while ghost mode is on. Replies and reactions: private rows between two friends about one listen. Chats: messages between two friends only. Notifications: one row per reaction or recap, with a seen time; the bell count is the unseen ones. Recaps: built Sunday from the week's plays (sign, top 3 tracks, top 5 artists). Schools: membership by picking a school; rankings count plays only of people who didn't opt out.
- Safety: no location stored or asked for, ever. Only friends (accepted both ways) can see your listening, reply, react or message; strangers see only your public profile (favorites, profile song, favorite 4, known-for, shared friends). Every follow needs accepting. Block hides you both from each other everywhere and ends the friendship; report sends a listen, message or profile to a review list. Each person reads only their own rows and rows shared with them; the server alone writes recaps and rankings.
- Safety (owner, Nov 30 via ab-3b): keep sensitive data off the backend (Supabase). Store only what Social needs: no passwords, tokens, emails beyond the sign-in itself, no location, no listening history beyond what the recap needs.

## Owner, Nov 30 (via ab-07)
- "Settings looks fine": Settings › Social approved as in the still (rankings switch with its note, School, Friend requests, Messages from, Favorite four). Profile song dropped (owner, Dec 11).

## Owner, Dec 8: links, QR codes and sending songs
- Asked for links and QR codes on Social profiles; Supabase work waits until the connector is signed in. Built Debug-only on branch claude/social-profile-links-qr-abhw74: profile links `joinbackroom.app/u/<code>` (the account id, so a name change keeps the link), a QR card with Copy Link, Save Image and More, profile links opening in the app, and a web page for the link.
- Sharing shows Backroom's own share card first; the system share sheet stays one tap away (More).
- Draft of sending songs to friends and link previews: https://claude.ai/artifact/9B5Ut2syN8afGjsThGpFqP. Waiting on the owner's picks (sending A or B, preview A or B) and on where song audio comes from, so song links are not built yet.
- A song link's web page never plays a store preview or points to another music service (owner: "that's dumb"). The owner's own Create uploads can play in full there.
## Owner, Dec 8 (song comments, round 1 notes)
- Song comments in Now Playing show like counts. Social itself keeps no like counts.

## Owner, Dec 11 (bug list, docs/BUGS-2026-12-11.md items 55-76)
- No Profile Song: "you should be able to pick like, okay, what are the 4 favorites that you just pick any song for those, right? Well then this like my song thing is kind of pointless." The favorite four are the songs on a profile. The backend column stays; the app no longer shows, reads or sets it.
- Profile layout: picture on the left, name on the right, the school and other info under the name, no colorful background and no black outline. The message button is just an icon to the right. The favorite four sit below.
- Tapping a song on a profile plays it and opens it in album view. Tapping the mutual friends opens a picker like a song's artists; picking one opens that profile.
- Profiles and Find Friends open as half sheets that can grow, on the sheet's own background (never a hard-coded black).
- Friend states are symbols that show added / requested / add, never the words "Friend", "Friends" or "Add".
- Names fade out like Library's instead of ending in dots, and use all the room up to the button.
- Messages stay black, and the black runs under the keyboard.
