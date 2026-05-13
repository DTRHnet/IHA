# iHeart Local Voice Assistant

A fully automated local Windows voice assistant that fixes one of the most frustrating problems with Amazon Echo Dot and iHeartRadio integration:

> Alexa often refuses to properly play personal iHeart playlists.

Instead of relying on broken or limited Alexa integrations, this project directly automates the browser locally on the user’s PC, giving reliable playlist discovery and playback with voice commands.

---

# The Problem This Project Solves

Many users experience the following behavior with Alexa devices:

* Alexa plays Amazon Music instead of iHeart playlists
* Alexa cannot find personal playlists
* Alexa misinterprets playlist names
* Alexa only supports stations, artists, or podcasts reliably
* iHeart playlist commands fail randomly
* Playlist support behaves inconsistently across devices
* Alexa defaults to Amazon ecosystem services even when iHeart is linked

Typical user experience:

> “Alexa, play my Driving Playlist on iHeartRadio.”

Result:

* wrong playlist
* wrong service
* random station
* “I can’t find that”
* or Amazon Music starts instead

This happens because the integration between:

* Amazon
* and iHeartMedia

does not expose robust playlist-level functionality to Alexa devices.

Alexa is primarily optimized for:

* Amazon Music
* Spotify
* Apple Music

iHeart playlist support has historically been limited and inconsistent.

---

# How This Project Fixes It

This project bypasses Alexa entirely.

Instead of relying on Alexa’s cloud intent system, this assistant:

1. Runs locally on Windows
2. Opens Chrome directly
3. Maintains a persistent logged-in iHeart session
4. Scrapes playlists from the user’s account
5. Allows voice or keyboard selection
6. Searches and plays playlists directly through browser automation

This eliminates:

* Alexa skill limitations
* Amazon Music overrides
* playlist intent confusion
* broken cloud integrations

---

# What Makes This Different

Traditional Alexa flow:

```text id="hhb65s"
Voice → Alexa Cloud → Amazon Intent System → iHeart Skill → Failure
```

This project:

```text id="m3kn2v"
Voice → Local PC → Browser Automation → iHeart Direct Playback
```

The result is significantly more reliable playlist handling.

---

# Features

## Fully Automated Setup

The included Windows batch launcher automatically:

* requests administrator privileges
* installs Python if missing
* installs all dependencies
* installs browser automation support
* creates startup shortcuts
* launches the assistant

No manual terminal setup required.

---

# Voice Playlist Selection

Users can say:

```text id="t7azuh"
Play playlist 2
```

or:

```text id="0xknha"
Driving Mix
```

or:

```text id="e1v9b5"
Classic Rock
```

---

# Automatic Playlist Discovery

The assistant:

* logs into iHeart once
* scans the account
* discovers playlists automatically
* displays numbered selections
* supports fuzzy matching

Example:

```text id="w2ww63"
1. Driving Mix
2. Country Roads
3. Sleep Music
4. Morning Coffee
5. Classic Rock
```

---

# Persistent Login Sessions

The assistant stores:

* browser sessions
* cookies
* authentication

Users normally only log in once.

---

# Robust Error Handling

The assistant includes:

* dependency recovery
* browser recovery
* timeout handling
* fuzzy matching fallback
* keyboard fallback
* verbose logging
* multiple playback strategies

If automatic playback fails, the browser remains open for manual interaction instead of crashing.

---

# Why Browser Automation Was Chosen

iHeartRadio does not currently expose a stable public consumer playlist API suitable for local voice assistant integration.

Because of this, browser automation provides the most reliable solution.

Advantages:

* works with real user accounts
* mimics standard browser usage
* bypasses Alexa restrictions
* avoids API limitations
* resilient across account types

---

# Technologies Used

| Technology                 | Purpose                  |
| -------------------------- | ------------------------ |
| Python                     | Main application runtime |
| Playwright                 | Browser automation       |
| SpeechRecognition          | Voice input              |
| RapidFuzz                  | Fuzzy playlist matching  |
| Chrome Persistent Profiles | Session persistence      |

---

# Requirements

* Windows 10 or Windows 11
* Google Chrome installed
* Internet connection
* Microphone

---

# Installation

Place these files together:

```text id="4k4dcb"
START_IHEART_ASSISTANT.bat
iheart_assistant.py
```

Then double-click:

```text id="2szh3r"
START_IHEART_ASSISTANT.bat
```

The launcher automatically:

* checks admin privileges
* installs Python
* installs dependencies
* installs Playwright
* launches the assistant

---

# First Launch

On first launch:

1. Chrome opens
2. User logs into iHeart
3. Login session is saved
4. Playlists are discovered automatically

After that:

* simply launch the batch file
* speak playlist requests

---

# Example Workflow

## User says:

```text id="j48zpw"
Play playlist 3
```

## Assistant:

* matches playlist
* opens iHeart
* searches playlist
* presses Play automatically

---

# Startup Automation

The installer optionally creates a Windows Startup shortcut so the assistant launches automatically after reboot.

---

# Project Goals

This project was designed to:

* remove Alexa dependency
* simplify iHeart playlist playback
* support non-technical users
* provide reliable local automation
* reduce setup complexity
* eliminate repeated troubleshooting

---

# Known Limitations

Because this project depends on browser automation:

* major iHeart website redesigns may require selector updates
* automatic playback button detection may occasionally fail
* some playlists may require manual confirmation clicks

Fallback mechanisms are included whenever possible.

---

# Future Improvements

Potential future additions:

* graphical interface
* wake word support
* local LLM integration
* multi-service support
* Spotify support
* YouTube Music support
* Home Assistant integration
* local semantic music search
* touchscreen mode
* tray icon controls

---

# Disclaimer

This project is intended for personal automation and accessibility purposes only.

Users are responsible for:

* complying with platform terms of service
* complying with local laws
* securing their own accounts and devices

No affiliation with:

* Amazon
* iHeartMedia
* or any associated services.
