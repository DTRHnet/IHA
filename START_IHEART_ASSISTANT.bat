```bat
:: =========================================================
:: FILE: START_IHEART_ASSISTANT.bat
:: =========================================================
@echo off
title iHeart Voice Assistant Installer

:: =========================================================
:: REQUEST ADMIN RIGHTS
:: =========================================================

net session >nul 2>&1

if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"

echo.
echo ========================================================
echo iHeart Local Voice Assistant
echo ========================================================
echo.

:: =========================================================
:: CHECK INTERNET
:: =========================================================

ping google.com -n 1 >nul 2>&1

if %errorlevel% neq 0 (
    echo ERROR: Internet connection required.
    pause
    exit /b
)

:: =========================================================
:: CHECK PYTHON
:: =========================================================

python --version >nul 2>&1

if %errorlevel% neq 0 (

    echo Python not found.
    echo Downloading Python installer...

    powershell -Command ^
    "Invoke-WebRequest -Uri 'https://www.python.org/ftp/python/3.12.3/python-3.12.3-amd64.exe' -OutFile '%temp%\python_installer.exe'"

    if not exist "%temp%\python_installer.exe" (
        echo ERROR: Failed to download Python.
        pause
        exit /b
    )

    echo Installing Python...

    start /wait "" "%temp%\python_installer.exe" ^
    /quiet ^
    InstallAllUsers=1 ^
    PrependPath=1 ^
    Include_test=0

    timeout /t 10 >nul
)

:: =========================================================
:: VERIFY PYTHON
:: =========================================================

python --version >nul 2>&1

if %errorlevel% neq 0 (
    echo ERROR: Python installation failed.
    pause
    exit /b
)

echo Python detected successfully.
echo.

:: =========================================================
:: INSTALL/UPDATE PIP
:: =========================================================

python -m ensurepip --upgrade

python -m pip install --upgrade pip

:: =========================================================
:: INSTALL REQUIRED PACKAGES
:: =========================================================

echo Installing required packages...
echo.

python -m pip install --upgrade ^
playwright ^
speechrecognition ^
pyaudio ^
rapidfuzz

if %errorlevel% neq 0 (
    echo ERROR: Failed installing Python packages.
    pause
    exit /b
)

:: =========================================================
:: INSTALL PLAYWRIGHT CHROME SUPPORT
:: =========================================================

python -m playwright install chrome

if %errorlevel% neq 0 (
    echo ERROR: Failed installing browser support.
    pause
    exit /b
)

:: =========================================================
:: CHECK PYTHON SCRIPT
:: =========================================================

if not exist "%~dp0iheart_assistant.py" (

    echo.
    echo ERROR:
    echo iheart_assistant.py not found.
    echo.
    pause
    exit /b
)

:: =========================================================
:: CREATE STARTUP SHORTCUT OPTION
:: =========================================================

if not exist "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\iHeartAssistant.bat" (

    echo Creating startup shortcut...

    copy "%~f0" "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\iHeartAssistant.bat" >nul

)

:: =========================================================
:: START ASSISTANT
:: =========================================================

echo.
echo Launching assistant...
echo.

python "%~dp0iheart_assistant.py"

pause
```

---

```python
# =========================================================
# FILE: iheart_assistant.py
# =========================================================

import os
import sys
import time
import traceback
import speech_recognition as sr

from rapidfuzz import process, fuzz

from playwright.sync_api import (
    sync_playwright,
    TimeoutError as PlaywrightTimeout
)

# =========================================================
# CONFIG
# =========================================================

PROFILE_DIR = os.path.join(os.getcwd(), "chrome_profile")

IHEART_HOME = "https://www.iheart.com/"

VOICE_TIMEOUT = 8

VOICE_PHRASE_LIMIT = 8

# =========================================================
# GLOBALS
# =========================================================

recognizer = sr.Recognizer()

playlists = []

# =========================================================
# LOGGING
# =========================================================

def log(message):

    print(f"[INFO] {message}")

def warn(message):

    print(f"[WARNING] {message}")

def error(message):

    print(f"[ERROR] {message}")

# =========================================================
# SAFE INPUT
# =========================================================

def safe_input(prompt=""):

    try:
        return input(prompt)
    except:
        return ""

# =========================================================
# SPEECH INPUT
# =========================================================

def listen():

    try:

        with sr.Microphone() as source:

            recognizer.adjust_for_ambient_noise(
                source,
                duration=1
            )

            log("Listening...")

            audio = recognizer.listen(
                source,
                timeout=VOICE_TIMEOUT,
                phrase_time_limit=VOICE_PHRASE_LIMIT
            )

        text = recognizer.recognize_google(audio)

        text = text.lower().strip()

        print(f"[HEARD] {text}")

        return text

    except sr.WaitTimeoutError:

        warn("Voice timeout.")

    except sr.UnknownValueError:

        warn("Could not understand audio.")

    except sr.RequestError:

        warn("Speech recognition unavailable.")

    except Exception as e:

        error(str(e))

    return ""

# =========================================================
# WAIT FOR PAGE
# =========================================================

def safe_wait(page, seconds=5):

    try:

        page.wait_for_load_state(
            "networkidle",
            timeout=seconds * 1000
        )

    except:
        time.sleep(seconds)

# =========================================================
# LOGIN CHECK
# =========================================================

def ensure_login(page):

    log("Checking login status...")

    try:

        page.goto(IHEART_HOME)

        safe_wait(page)

        url = page.url.lower()

        if "login" in url:

            warn("Login required.")

            print("")
            print("================================================")
            print("Please log into your iHeart account.")
            print("This only needs to happen once.")
            print("================================================")
            print("")

            safe_input("Press ENTER after login completes...")

            page.goto(IHEART_HOME)

            safe_wait(page)

        log("Login verified.")

    except Exception:

        traceback.print_exc()

# =========================================================
# SCRAPE PLAYLISTS
# =========================================================

def scrape_playlists(page):

    discovered = set()

    selectors = [
        "a",
        "[href*='playlist']",
        "[data-test*='playlist']",
        ".playlist",
        "button"
    ]

    log("Searching for playlists...")

    try:

        page.goto(IHEART_HOME)

        safe_wait(page, 8)

        for selector in selectors:

            try:

                locator = page.locator(selector)

                count = locator.count()

                for i in range(count):

                    try:

                        item = locator.nth(i)

                        text = item.inner_text().strip()

                        href = ""

                        try:
                            href = item.get_attribute("href")
                        except:
                            pass

                        if not text:
                            continue

                        if len(text) < 2:
                            continue

                        if len(text) > 80:
                            continue

                        combined = f"{text} {href}".lower()

                        if "playlist" in combined:

                            cleaned = text.strip()

                            if cleaned:
                                discovered.add(cleaned)

                    except:
                        pass

            except:
                pass

    except Exception:

        traceback.print_exc()

    final_list = sorted(list(discovered))

    return final_list

# =========================================================
# SHOW PLAYLISTS
# =========================================================

def display_playlists():

    if not playlists:

        warn("No playlists detected.")

        return

    print("")
    print("================================================")
    print("PLAYLISTS FOUND")
    print("================================================")

    for i, playlist in enumerate(playlists):

        print(f"{i+1}. {playlist}")

    print("================================================")
    print("")

# =========================================================
# CHOOSE PLAYLIST
# =========================================================

def choose_playlist():

    while True:

        print("")
        print("Say playlist number or name.")
        print("Or type manually.")
        print("")

        spoken = listen()

        if not spoken:

            spoken = safe_input("Playlist selection: ").lower().strip()

        if not spoken:
            continue

        # NUMBER MATCH

        if spoken.isdigit():

            index = int(spoken) - 1

            if 0 <= index < len(playlists):

                return playlists[index]

        # FUZZY MATCH

        if playlists:

            match = process.extractOne(
                spoken,
                playlists,
                scorer=fuzz.ratio
            )

            if match:

                matched_name = match[0]
                confidence = match[1]

                if confidence >= 50:

                    return matched_name

        return spoken

# =========================================================
# PLAY PLAYLIST
# =========================================================

def play_playlist(page, playlist_name):

    log(f"Searching for playlist: {playlist_name}")

    search_url = (
        f"https://www.iheart.com/search/?q="
        f"{playlist_name}"
    )

    try:

        page.goto(search_url)

        safe_wait(page, 8)

    except PlaywrightTimeout:

        warn("Search page timeout.")

    except Exception:

        traceback.print_exc()

    # MULTIPLE BUTTON STRATEGIES

    strategies = [
        lambda: page.get_by_role("button", name="Play"),
        lambda: page.locator("button"),
        lambda: page.locator("[aria-label*='Play']"),
        lambda: page.locator("text=Play")
    ]

    clicked = False

    for strategy in strategies:

        try:

            locator = strategy()

            count = locator.count()

            for i in range(count):

                try:

                    element = locator.nth(i)

                    text = ""

                    try:
                        text = element.inner_text().lower()
                    except:
                        pass

                    if "play" in text or text == "":

                        element.click(timeout=3000)

                        clicked = True

                        break

                except:
                    pass

            if clicked:
                break

        except:
            pass

    if clicked:

        log("Playback started.")

    else:

        warn("Automatic playback failed.")
        warn("Manual click may be required.")

# =========================================================
# MAIN
# =========================================================

def main():

    global playlists

    print("")
    print("================================================")
    print(" iHeart Local Voice Assistant")
    print("================================================")
    print("")

    with sync_playwright() as p:

        browser = p.chromium.launch_persistent_context(
            PROFILE_DIR,
            headless=False,
            channel="chrome"
        )

        page = browser.new_page()

        ensure_login(page)

        playlists = scrape_playlists(page)

        display_playlists()

        while True:

            try:

                selected = choose_playlist()

                if not selected:
                    continue

                print("")
                log(f"Selected playlist: {selected}")
                print("")

                play_playlist(page, selected)

                print("")
                log("Ready for another request.")
                print("")

            except KeyboardInterrupt:

                print("")
                log("Exiting assistant.")
                break

            except Exception:

                traceback.print_exc()

                time.sleep(3)

# =========================================================
# ENTRY
# =========================================================

if __name__ == "__main__":

    try:

        main()

    except Exception:

        traceback.print_exc()

        safe_input("Press ENTER to exit...")
```
