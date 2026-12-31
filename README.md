# URLOpener

URLOpener is a small macOS utility app that receives an HTTP or HTTPS URL and opens it with a selected application.

This project was created with the help of **Rakuten AI**.

- **Application Name**: URLOpener
- **Bundle Identifier**: `com.cocolog-nifty.quicktimer.URLOpener`
- **Platform**: macOS
- **Framework**: SwiftUI

## Overview

URLOpener is designed for quickly opening a URL with a specific application installed on macOS.

The app displays a compact window with:

- a single-line URL input field
- a list of applications that can open HTTP URLs
- action buttons for common operations

It is intended as a lightweight utility for users who want to choose which browser or compatible app should open a given URL.

## Features

- Accepts HTTP / HTTPS URLs
- Opens a URL with a selected application
- Shows compatible applications in alphabetical order
- Selects the default application automatically
- Reads text from the clipboard
- Copies the current URL to the clipboard
- Saves the current URL as a `.webloc` file on the Desktop
- Accepts dropped `.webloc` files and extracts the URL
- Accepts dragged selected text and sets it as the URL
- Uses a compact fixed-size window UI

## UI Layout

The main window is designed as a compact utility window.

- Fixed window size: `560 x 360`
- Left side:
  - single-line URL field
  - list of compatible applications
- Right side:
  - Set
  - Open
  - Copy
  - Save
  - Quit

Toolbar buttons include:

- Help
- Close

If the last window is closed, the application terminates immediately.

## Behavior

- On launch, the app does not automatically open a URL
- If the clipboard contains text, it can be set into the URL field
- URL validation is intentionally permissive
- Even text without a scheme such as `www.example.com` can be handled
- Only the first line is used in the URL field
- File drop support is limited to `.webloc` files

## Saving WEBLOC Files

The app can save the current URL as a `.webloc` file to the Desktop.

Filename format:

```text
hostname_yyyymmdd.webloc
hostname_yyyymmdd 2.webloc
hostname_yyyymmdd 3.webloc
