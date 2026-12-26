# Sift Changelog

## v1.7.3 (2026-12-26)

- Renamed parts of Sift in plainer words. Config is now Options, Surfaces is now Chat Types, Allowlist is now Allowed Players, the Blocked list is now Blocked Players, My Keywords is now Blocked Phrases and Never Block is now Allowed Phrases. Your lists and settings are kept.
- Fixed an issue that could restore a message, and sometimes allow its sender, by accident when clicking quickly between messages in History.

## v1.7.2 (2026-12-15)

- Renamed the History filter from “Today” to “Last 24 hours” to reflect the time it covers.
- Fixed an issue that could show chat bubbles for blocked Say and Yell messages when using multiple chat windows.
- Fixed an issue that could show an allowed player’s old name after a character rename.
- Fixed an issue that could cause Sift to miscount characters when adding a phrase.
- Fixed an issue that kept search results in memory after clearing a search for blocked players.
- Fixed an error that could occur when History failed to load the message list.

## v1.7.1 (2026-12-11)

- History issues: 3 fixed

## v1.7.0 (2026-12-02)

- Sift now needs the Foundry-1.0 addon, version 1.0.116 or newer. The CurseForge app installs it for you; if you install by hand, get Foundry-1.0 too.

## v1.6.2 (2026-11-27)

- **The next version of Sift will require the Foundry-1.0 addon to be installed.** Sift includes its own copy today and lists the standalone Foundry-1.0 addon as optional. From the next version it will use the standalone addon instead. You can install Foundry-1.0 from CurseForge now to be ready.
- Fixed Sift not starting on WoW Forever.
- The Blocked list search now narrows as you type. A Clear button and Escape undo the search, and a search that matches nothing says so.
- Config messages in Allowlist and Blocked now appear next to the control you used.
- The Sift window now opens in front of the game's Options panel.
- History labels and buttons no longer overlap when text is long.
- Updated the bundled Foundry-1.0 library to v1.0.116.

## v1.6.1 (2026-10-31)

- Updated the bundled Foundry-1.0 library to v1.0.114.

## v1.6.0 (2026-10-13)

- Blocking a player by hand now also hides their guild, officer and community chat in your chat windows. Their messages still show in the guild and Communities window.
- Guild Discord chat from a blocked player stays visible unless you turn on "Hide players you blocked in guild Discord chat" in Config > Blocked. It is off by default and only appears on clients that have guild Discord chat.
- History labels these rows Guild, Officer and Guild (Discord). Community rows show the community's name, or Community when the name is not available. The stats line now counts Guild.
- The block confirmation on the guild and community roster now says which chats are hidden and which still show.
- Updated for patch 12.1.5.

## v1.5.1 (2026-10-07)

- Removed the developer section from Config and the /bdev commands. They were meant for testing Sift.
- Reset Settings now sits in the UI section of Config.

## v1.5.0 (2026-10-05)

- Reworded the Config and History tooltips, help text and navigation hints in plainer English, and the History stats line label now reads OTHER.
- The keyword detail line in History shows only the phrase you typed.
- Reworded the "Always allow" and "Restore + Always allow" tooltips, and the empty Allowlist message and the /sift rebuildstats message. The Report entry in the History row menu now uses the same label as the detail pane.
- The "Filtering by" sender chip in History now has its own row instead of covering the column header and the first row.

## v1.4.1 (2026-09-29)

- Sift supports WoW Forever, alongside Retail, Classic Era, Anniversary and MoP Classic.
- Upgrading from BawrSpam now brings your allowlist, blocked list, settings and History across to Sift. Anything you already changed in Sift stays as it is, and players you blocked by hand stay marked as blocked by you.
- A small "Sift (legacy data)" entry now appears in your addon list. It runs no code and only holds your old BawrSpam saves so Sift can bring them across.
- Added "Block (Sift)" to the guild and community roster right-click menus, with a confirmation before it blocks.
- Right-clicking the name of someone you just blocked in chat now shows them as blocked, instead of showing Block as unavailable.
- Config > Blocked now marks the players Sift blocked on its own, and long names are shortened so they no longer run under the Remove button.
- Added hover tooltips across the History window, and reworded the Config and History tooltips in plainer language.
- Tidied the History and Config layout: column headers and buttons size to their own text, the category filter chips wrap to a second row, the window shrinks to fit the Config tab and returns to full size for History, and the Config status line is larger.
- Pressing Enter in Add from History now adds the name.
- The Report action in History now works. It opens the game's report window with the sender and chat line already filled in.
- On WoW Forever, Sift now shows players by first name and surname, and Add from History and /sift allow accept the full name.
- Updated the bundled Foundry-1.0 library to v1.0.106.

## v1.4.0 (2026-09-19)

- Sift is the new name for BawrSpam.

## v1.3.1 (2026-08-14)

- Updated for patch 12.1. BawrSpam is flagged compatible with the current retail client again, so it loads and shows as up to date.
- Classic Era and Anniversary are updated for their current clients too. No other changes.

## v1.3.0 (2026-06-20)

- Mists of Pandaria Classic is now supported.
- General stability and behind-the-scenes improvements.

## v1.2.0 (2026-06-13)

- Group Finder filtering has been removed — Sift now focuses on keeping your chat clean.
- General stability and behind-the-scenes improvements.

## v1.1.2 (2026-05-26)

- Rebuilt the Config panel on native Blizzard widgets.
- Set the History window to a fixed size for consistent layout.
- Fixed the Settings panel "Open Sift Config" button.
- Fixed several History detail-pane layout issues.

## v1.1.1 (2026-05-21)

- Multi-client support: now runs on Retail, Classic Era, and Burning Crusade Classic.
- New repeat-message (flood) detection.
- Expanded and tuned spam pattern coverage.
- Performance and stability improvements.
