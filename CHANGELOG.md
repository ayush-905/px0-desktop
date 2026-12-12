# Changelog

## 0.1.0 (2026-12-12)

The first release.

- px0 in native macOS windows and tabs: one tab per folder or pull request, each running its own px0. Tabs come back when you relaunch.
- Start page with Open Folder, Open Pull Request and recent items.
- px0's shortcuts work as in an editor: ⌘W closes px0's file tab, ⇧⌘W closes the app tab.
- Asks before closing a tab or quitting while px0 has unsaved edits or an agent is still writing.
- Finds git, gh, language servers and agents through your login shell's PATH, even when started from the Dock.
- Every px0 stops when its tab closes or the app quits, even after a crash.
- Pull requests opened from px0's command palette open in a new tab.
- Two extra px0 themes: Cursor Dark Modern and Cursor Dark.
- Works with px0 0.1.20 and later, which print their startup lines without a colon.
