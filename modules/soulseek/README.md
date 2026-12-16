# Soulseek

Search Soulseek from Backroom and play or download what you find. It works through **slskd**, a Soulseek client you run yourself on a computer at home. Backroom never connects to Soulseek directly: your slskd does the searching and downloading, and Backroom plays the finished file from your computer.

Kept here until the owner creates `backroom-app/soulseek`; then this folder moves there as the repo's root. `node test-offline.mjs` checks the module against a stand-in slskd (the gate runs it as `scripts/tests/soulseek-module.test.sh`).

## What you need

- A computer that stays on at home (Mac, PC or NAS) running [slskd](https://github.com/slskd/slskd).
- A Soulseek account (slskd creates one the first time you sign in with a new name).
- slskd's downloads folder shared on your network. The `share-music.command` script from the Music Folder module does this on a Mac.

## Set it up

**1. Run slskd.** Follow [slskd's own setup](https://github.com/slskd/slskd#quick-start). With Docker it is one command:

```sh
docker run -d --name slskd -p 5030:5030 -p 50300:50300 -v "$HOME/slskd:/app" slskd/slskd
```

Open `http://localhost:5030`, sign in (default `slskd` / `slskd`, change it), and enter your Soulseek name and password in slskd's settings. Sharing some of your own music there is good manners on Soulseek, and many people only share with those who share.

**2. Give Backroom an API key.** Add this to slskd's `slskd.yml` (in `~/slskd` with the command above), using your own random text of 16 or more characters, then restart slskd:

```yaml
web:
  authentication:
    api_keys:
      backroom:
        key: paste-your-own-long-random-key-here
```

**3. Share slskd's downloads folder.** On a Mac, run the Music Folder module's `share-music.command` and drag slskd's downloads folder (`~/slskd/downloads` with the command above) into its window. Note the address it shows.

**4. In Backroom,** go to **Settings › Modules › Add Module** and paste:
`https://raw.githubusercontent.com/backroom-app/soulseek/main/modules/soulseek.js`

Then open **Soulseek** in the module list and fill in:

| Setting | What to type |
|---|---|
| slskd address | Your computer's address and slskd's port, like `http://my-mac.local:5030` or `http://192.168.1.20:5030` |
| slskd API key | The key from step 2 |
| Downloads folder address | The address from step 3 |
| Prefer | Lossless first, or MP3 320 first |

## How it behaves

- **Search** asks slskd and shows results after about five to nine seconds. Each song appears once, from the best copy: your preferred format first, then people with a free upload slot and a short queue.
- **Playing or downloading** a result asks slskd to download it. The song's loading ring spins while slskd waits in that person's queue and downloads; it plays as soon as the file is in your downloads folder. If it takes more than ten minutes, Backroom stops waiting; slskd keeps going, so try again later.
- If the person refuses or goes offline, the module asks once more, then says why it couldn't get the song. Try another result.

## Privacy and safety

- The module reaches only the two addresses you type. Your API key is sent only to your slskd, never to the downloads folder or anywhere else.
- Plain `http://` addresses work only on your home network. Away from home, put slskd behind `https://` (Tailscale works well).
- Soulseek is a file-sharing network. What you download, and whether you may, is up to you and the law where you live.
