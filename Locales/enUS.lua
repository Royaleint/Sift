-- Base locale. Stable lookup keys can differ from the English text for each
-- player-visible string that reaches an L[] lookup, directly or through a table
-- or helper parameter. An unlisted key still reads back unchanged.
--
-- A future translation file loads after this one and overrides individual
-- values without touching any call site, e.g. Locales/deDE.lua:
--
--   if GetLocale() ~= "deDE" then return end
--   local _, NS = ...
--   local L = NS.L
--   L["Restore"] = "Wiederherstellen"

local _, NS = ...

-- Pass-through only; never stores into L, or player-supplied text (sender
-- names, keywords) concatenated into a key would accumulate in the table.
local L = setmetatable({}, {
  __index = function(_, k) return k end,
})
NS.L = L

-- History panel: window chrome and section headers
L["Sift History"] = "Sift History"
L["DETECTION STATS"] = "MESSAGES CAUGHT"
L["BY SURFACE"] = "BY CHAT TYPE"
L["BY CATEGORY"] = "BY CATEGORY"
L["OTHER"] = "OTHER"
L["Character"] = "Character"
L["Account"] = "Account"
L["Refresh"] = "Refresh"
L["History list is unavailable in this client."] = "History list is unavailable in this client."
L["Left-click to toggle the History panel."] = "Left-click to show or hide the History window."
L["Right-click for the Pause-surface menu and config."] = "Right-click to pause a chat type or open Options."

-- History panel: category / stat-tile / pause-pill display labels, reached
-- via table lookups keyed by internal category or surface names
L["Gold selling"] = "Gold selling"
L["My Keywords"] = "Blocked Phrases"
L["Boosting"] = "Boosting"
L["Carrying"] = "Carrying"
L["DETECTED"] = "CAUGHT"
L["BLOCKED"] = "BLOCKED"
L["PASS-THRU"] = "LEFT IN CHAT"
L["RESTORED"] = "RESTORED"
L["FALSE POSITIVES"] = "RESTORE RATE"
L["Chat"] = "Chat"
L["Whisp"] = _G.WHISPER or "Whisper"
L["Bnet"] = "Blizzard"

-- History panel: category badges not remapped by CATEGORY_BADGE_LABELS --
-- the retired categories display their own internal name as-is
L["Anti"] = "Anti"
L["Casino"] = "Casino"
L["Commercial"] = "Commercial"
L["Phishing"] = "Phishing"

-- History panel: breakdown-chip labels for signal keys that aren't a content
-- category (CATEGORY_BADGE_LABELS). Flood reuses "Spam wave" and Throttle
-- reuses "Repeat", both below.
L["Blocked sender"] = "Blocked player"
L["Manual block"] = "Blocked by you"

-- History panel: row badges and detail-pane status text
L["You"] = "You"
L["Spam wave"] = "Spam Wave"
L["Repeat"] = "Repeat"
L["Repeats"] = "Repeats"
L["Bubbles suppressed"] = "Bubbles suppressed"
L["Spam wave (recent)"] = "Spam Wave (recent)"
L["contains item link"] = "contains item link"
L["PASSED THROUGH"] = "LEFT IN CHAT"
L["surface paused"] = "paused"
L["blocked by you"] = "blocked by you"
L["caught by your keyword"] = "matched your blocked phrase"
L["%s entries filtered out."] = "%s entries filtered out."
L["%s lifetime detections; retained history is empty."] = "Total caught: %s. History is empty."
L["0 detections recorded."] = "No messages caught yet."
L["In History: %d   \194\183   First seen: %s   \194\183   Last seen: %s"] = "In History: %d   \194\183   First seen: %s   \194\183   Last seen: %s"
L["No blocks yet."] = "No blocks yet."
L["No matching messages."] = "No matching messages."
L["Select a message."] = "Select a message."
L["Sift is watching."] = "Sift is watching."
L["0 blocks recorded."] = "0 blocks recorded."
L["%ds"] = "%ds"
L["%dm"] = "%dm"
L["%dh"] = "%dh"
L["%dd"] = "%dd"
L["(pass-thru)"] = "(left in chat)"
L["(truncated)"] = "(truncated)"

-- History panel: hover tooltips for the row badges, column headers,
-- breakdown chips, legend swatches, and stats lines.
L["How long ago Sift caught this message. Entries older than 90 days show the date instead."] = "How long ago Sift caught this message. Entries older than 90 days show the date instead."
L["The player who sent the message. A check mark means you restored it, and (pass-thru) means it was left in chat."] = "The player who sent the message. A check mark means you restored it. Messages marked (left in chat) stayed visible in chat."
L["The kind of spam Sift found. Spam wave means a flood of the same spam, and You means you blocked the sender yourself."] = "The spam category. Spam Wave means the same spam showing up again and again. You means you blocked the sender yourself."
L["How suspicious the message looked to Sift. Higher means more suspicious."] = "How suspicious the message looked to Sift. Higher means more suspicious."
L["You blocked this player yourself with Block (Sift) on their right-click menu."] = "You blocked this player yourself with Block (Sift) on their right-click menu."
L["Sift caught this as part of a spam wave, sent by one player or many."] = "Sift caught this as part of a spam wave, sent by one player or many."
L["Kind of spam not saved"] = "Category not saved"
L["Sift caught this but didn't save which kind of spam it was. Older versions of Sift sometimes left that out."] = "Sift caught this message but didn't save its category. Older versions sometimes left it out."
L["A kind of spam Sift still catches, but it no longer has its own button to pause it or filter by it."] = "Sift still catches this spam category, but it no longer has a button to pause it or filter by it."
L["Part of why Sift caught this message."] = "Part of why Sift caught this message."
L["This player is on your Blocked list."] = "This player is on your Blocked Players list."
L["You blocked this player yourself, so Sift caught this message no matter what it said."] = "You blocked this player yourself, so Sift caught this message no matter what it said."
L["This message was part of a spam wave."] = "This message was part of a spam wave."
L["This message repeated one Sift had already caught from the same sender."] = "This message repeated one Sift had already caught from the same sender."
L["Gray marks messages Sift caught as part of a spam wave, with no spam category of their own. Players you blocked yourself, and entries marked ?, also show in gray."] = "Gray marks messages Sift caught as part of a spam wave, with no spam category of their own. Players you blocked yourself, and entries marked ?, also show in gray."
L["Lifetime detections split by where they came from: Chat, Whisper, Bnet whisper, and Guild. Guild also covers officer and community chat, and only counts players you blocked yourself. Shows this character or the whole account, depending on the Character or Account button."] = "Messages caught by chat type for the selected character or account. Guild includes officer and community chat and counts only messages from players you blocked yourself."
L["Lifetime detections split by spam category, for this character or the whole account. A gray number means that category is currently Paused or Off."] = "Messages caught by category for the selected character or account. A gray number means the category is Paused or Off."
L["Repeats counts messages that repeat spam Sift already caught from the same sender. Bubbles suppressed counts the times Sift hid a chat bubble for a blocked Say or Yell. Spam wave (recent) counts blocked messages still in your History that were caught only as part of a spam wave, so it drops as old entries are removed."] = "Repeats counts messages that repeat spam Sift already caught from the same sender. Bubbles suppressed counts the times Sift hid a chat bubble for a blocked Say or Yell. Spam Wave (recent) counts blocked messages still in your History that were caught only as part of a spam wave, so it drops as old entries are removed."

-- History panel: detail-pane action buttons
L["\226\156\147 Restored"] = "\226\156\147 Restored"
L["Allowlisted"] = "Allowed"
L["Block retroactively"] = "Block Retroactively"
L["Always allow"] = "Always Allow"
L["Restore"] = "Restore"
L["Restore + Always allow"] = "Restore + Always Allow"
L["Restore only"] = "Restore Only"
L["Sender name (Ctrl+C to copy):"] = "Sender name (Ctrl+C to copy):"
L["%s removed your manual block on %s."] = "%s removed your block on %s."
L["that player"] = "that player"
L["Filter by this sender"] = "Filter by this sender"
L["Copy sender name"] = "Copy sender name"

-- History panel: detail-pane action tooltips (RenderActions' tipTitle /
-- tipBody, read by ActionOnEnter through L[self.tipTitle] / L[self.tipBody])
L["This block has already been undone. No further action needed."] = "You already restored this message."
L["This sender is on the allowlist. Sift won't block messages from them."] = "This sender is on your Allowed Players list. Sift won't block their messages."
L["Mark this message as blocked. It already appeared in chat and stays there, but Sift opens Blizzard's report window for it when it can."] = "Mark this message as blocked. It already appeared in chat and stays there, but Sift opens Blizzard's report window for it when it can."
L["Add this sender to the allowlist. Sift won't block messages from them."] = "Add this sender to Allowed Players. Sift won't block their messages."
L["Undo this block. The message won't reappear in chat, only here in History, and you can no longer report it."] = "Restore this message in History. It won't reappear in chat, and you can no longer report it."
L["Report"] = "Report"
L["Open Blizzard's report window for this message."] = "Open Blizzard's report window for this message."
L["Undo this block. The message won't reappear in chat, and the sender is already on the allowlist."] = "Restore this message in History. It won't reappear in chat. The sender is already on your Allowed Players list."
L["Undo this block and add the sender to the allowlist. The message won't reappear in chat."] = "Restore this message in History and add the sender to Allowed Players. The message won't reappear in chat."
L["Undo this block without changing the allowlist. The message won't reappear in chat."] = "Restore this message in History without changing Allowed Players. The message won't reappear in chat."
L["Undo this block. The message won't reappear in chat, and this surface can't be allowlisted."] = "Restore this message in History. It won't reappear in chat. You can't add senders to Allowed Players from this chat type."

-- History panel: pause-surface right-click menu; the cycle-hint line is
-- shared with the Config panel's per-row pause tooltips below
L["Sift"] = "Sift"
L["Pause surface"] = "Pause Chat Type"
L["Open config"] = _G.OPTIONS or "Options"
L["Left-click cycles forward \194\183 Right-click cycles back."] = "Left-click cycles forward \194\183 Right-click cycles back."

-- History panel: pause state itself, and the pill/menu tooltip sentences it drives
L["active"] = "active"
L["paused"] = "paused"
L["off"] = "off"
L["Active \194\183 detected spam is blocked from chat."] = "Active · Sift hides spam it catches."
L["Paused \194\183 detected spam is logged to History but stays in chat."] = "Paused · Sift records spam in History and leaves it in chat."
L["Off \194\183 Sift won't block messages on this surface."] = "Off · Sift won't block messages of this chat type."

-- History panel: char/account stats-scope button tooltips
L["Show detection stats for this character only."] = "Show totals for this character."
L["Show detection stats summed across every character on this account."] = "Show totals for all characters on this account."

-- History panel: stat-tile tooltips (STATS_TILE_TOOLTIPS title/body pairs)
L["Detected"] = "Caught"
L["Lifetime count of messages Sift caught, including messages from players you blocked yourself. Includes blocked, pass-thru, and restored entries."] = "All messages Sift has caught, including those from players you blocked yourself. Counts blocked messages, messages left in chat and messages you restored."
L["Lifetime count of messages Sift blocked. Messages left in chat because a category or surface was Paused are not counted, unless you later used Block retroactively on them."] = "Lifetime count of messages Sift blocked. Messages left in chat because a category or chat type was Paused are not counted, unless you later used Block Retroactively on them."
L["Pass-thru"] = "Left in Chat"
L["Caught as spam but left in chat because the surface or category was set to Paused. Still logged to History for review."] = "Sift recorded this message in History and left it in chat because the chat type or category was Paused."
L["Blocks you have undone in History. These count toward the false-positive rate."] = "Messages you restored in History. These count toward the Restore Rate."
L["False positives"] = "Restore Rate"
L["Restored \195\183 Blocked. A rough false-positive rate. Lower is better."] = "Restored ÷ Blocked. The percentage of blocked messages you restored in History."

-- History panel: category filter chips (CHIP_FULL_NAMES + the two hover bodies)
L["Gold selling (real-money trading)"] = "Gold selling (real-money trading)"
L["Boosting (paid leveling and other services)"] = "Boosting (paid leveling and other services)"
L["Carrying (paid raid, Mythic+, and dungeon runs)"] = "Carrying (paid raid, Mythic+, and dungeon runs)"
L["My Keywords (phrases you added yourself)"] = "Blocked Phrases (phrases you added yourself)"
L["Currently included in the list. Click to hide entries in this category."] = "Currently included in the list. Click to hide entries in this category."
L["Currently hidden from the list. Click to show entries in this category."] = "Currently hidden from the list. Click to show entries in this category."

-- History panel: tab buttons, filter dropdowns, and their tooltips
L["History"] = "History"
L["View blocked, restored, and pass-thru detections."] = "Review messages Sift blocked, messages you restored and messages left in chat."
L["Config"] = _G.OPTIONS or "Options"
L["Adjust blocking, categories, surfaces, allowlist, and history settings."] = "Choose what to block and manage categories, chat types, Allowed Players and History."
L["Clear sender filter"] = "Clear sender filter"
L["Remove the active sender filter and show entries from all senders again."] = "Remove the active sender filter and show entries from all senders again."
L["Surface"] = "Chat Type"
L["Restrict the list to detections from one chat surface. \"All\" clears the filter."] = "Show messages from one chat type. Choose All to clear the filter."
L["Time"] = "Time"
L["Restrict the list to detections inside a recent time window."] = "Show messages Sift caught during a recent time period."
L["Outcome"] = "Outcome"
L["Blocked means hidden from chat. Restored means you undid the block. Pass-thru means it looked like spam but was left in chat because its surface or category was Paused."] = "Blocked means Sift hid the message. Restored means you restored it in History. Left in Chat means the chat type or category was Paused, so the message stayed visible."
L["Sort"] = "Sort"
L["Newest first \194\183 by Score (highest first) \194\183 by Sender (groups repeat offenders)."] = "Newest first \194\183 by Score (highest first) \194\183 by Sender (groups repeat offenders)."
L["Reload the list to show messages Sift caught since you opened this window, or after clearing History."] = "Reload the list to show messages Sift caught since you opened this window, or after clearing History."
L["|cff58a0ffFiltering by:|r %s"] = "|cff58a0ffFiltering by:|r %s"

-- History panel: dropdown value labels (SURFACE_LABELS / TIME_WINDOW_VALUES /
-- OUTCOME_VALUES / SORT_LABELS -- the display text for each dropdown's options)
L["All"] = "All"
L["Whisper"] = "Whisper"
L["Bnet whisper"] = "Blizzard Whisper"
L["Guild"] = "Guild"
L["Last hour"] = "Last hour"
L["Last 24 hours"] = "Last 24 hours"
L["Last 7 days"] = "Last 7 days"
L["Blocked"] = "Blocked"
L["Restored"] = "Restored"
L["Newest"] = "Newest"
L["Score"] = "Score"
L["Sender"] = "Sender"
-- History panel: list column header (the other three columns in this
-- header reuse Score/Sender/Time above)
L["Category"] = "Category"

-- History panel: chat-event channel fallback labels (CHAT_EVENT_LABELS).
-- Used only when entry.channelName wasn't captured live.
L["Say"] = "Say"
L["Yell"] = "Yell"
L["Emote"] = "Emote"
L["DND auto-response"] = "DND auto-response"
L["AFK auto-response"] = "AFK auto-response"
L["Channel"] = "Channel"
L["Officer"] = "Officer"
L["Community"] = "Community"
L["Guild (Discord)"] = "Guild (Discord)"

-- Config panel: window chrome
L["Sift Config"] = "Sift Options"
L["Close"] = "Close"

-- Config panel: Interface Options launcher stub (RegisterInterfaceOptions)
L["Sift Configuration"] = "Sift Options"
L["Open Sift Config..."] = "Sift Options"

-- Config panel: remove-row tooltips (format strings -- the row's own text,
-- a sender label or a keyword, is a %s argument, never part of the key)
L["Take %s off the allowlist. Use Undo above to revert."] = "Remove %s from Allowed Players. Use Undo above to put them back."
L["Take %s off the Blocked list."] = "Remove %s from Blocked Players."
L["Take \"%s\" out of this list."] = "Remove \"%s\" from this list."
L["Remove"] = "Remove"

-- Config panel: left-nav section names and their hover tooltips (SECTIONS / NAV_TOOLTIPS)
L["Detection"] = "Detection"
L["How readily Sift blocks spam, and how it handles spam waves."] = "How readily Sift blocks spam, and how it handles spam waves."
L["Categories"] = "Categories"
L["Toggle each spam category between Active (block), Paused (log only), and Off (ignore)."] = "Toggle each spam category between Active (block), Paused (log only), and Off (ignore)."
L["Surfaces"] = "Chat Types"
L["Choose how Sift handles each kind of chat: Chat, Whisper, and Bnet whisper. Also has the option to hide chat bubbles for blocked messages."] = "Choose how Sift handles Chat, Whisper and Blizzard Whisper. You can also hide chat bubbles for blocked messages."
L["Allowlist"] = "Allowed Players"
L["Players whose messages Sift won't block. Add them from History or import a saved list. If you also block one of them yourself, your block wins."] = "Players whose messages Sift won't block. Add them from History or import a saved list. If you also block one of them yourself, your block wins."
L["Players Sift has blocked before, plus anyone you blocked yourself."] = "Players Sift has blocked before, plus anyone you blocked yourself."
L["Your own words and phrases to block, on top of Sift's filter."] = "Phrases you want Sift to block in addition to its own filter."
L["Never Block"] = "Allowed Phrases"
L["Your own words and phrases that let a message through, even past Sift's filter. They don't override players you blocked yourself."] = "Messages containing these phrases get through unless you blocked the sender yourself."
L["How much History Sift keeps, your lifetime totals, and the button to clear it."] = "How much History Sift keeps, your lifetime totals, and the button to clear it."
L["UI"] = "UI"
L["Show or hide the minimap button, reset the Config and History panels to their default size and position, or put every setting back to its default."] = "Show or hide the minimap button, reset the shared Options and History window, or reset all settings."

-- Config panel: Detection section sliders
L["Block threshold"] = "Block threshold"
L["How sure Sift must be before it blocks a message. A lower number blocks more messages, and a higher number blocks fewer."] = "How sure Sift must be before it blocks a message. A lower number blocks more messages, and a higher number blocks fewer."
L["Reset"] = "Reset"
L["Spam wave window (seconds)"] = "Spam wave window (seconds)"
L["Reset this setting to its default (%s)."] = "Reset this setting to its default (%s)."
L["How long Sift watches for the same spam showing up again and again. A longer window catches slower spam waves, and a shorter one only catches quick bursts. Leave at %d unless spam waves are getting through."] = "How long Sift watches for the same spam showing up again and again. A longer window catches slower spam waves, and a shorter one only catches quick bursts. Leave at %d unless spam waves are getting through."
L["Choose how readily Sift blocks spam."] = "Choose how readily Sift blocks spam."

-- Config panel: per-surface / per-category pause rows (AddAxisPauseRow's
-- displayLabel dedupes against the History-panel entries above; the Paused
-- body reuses the History-panel key above verbatim)
L["Active \194\183 detected spam on this surface is blocked from chat."] = "Active · Sift hides spam it catches in this chat type."
L["Active \194\183 messages in this category are blocked."] = "Active \194\183 messages in this category are blocked."
L["Off \194\183 Sift won't block anything on this surface."] = "Off · Sift won't block messages of this chat type."
L["Off \194\183 Sift ignores this category."] = "Off \194\183 Sift ignores this category."

-- Config panel: Surfaces section
L["Filter bubbles"] = "Filter bubbles"
L["Also hides the chat bubble for blocked Say and Yell messages. To do this, Sift briefly turns off the game's chat bubbles, then turns them back on with the next chat message and when you log out."] = "Also hides the chat bubble for blocked Say and Yell messages. To do this, Sift briefly turns off the game's chat bubbles, then turns them back on with the next chat message and when you log out."
L["Three states per category: Active (block) / Paused (detect + log, don't hide) / Off (ignore)."] = "Active blocks spam in this category. Paused records it in History and leaves it in chat. Off ignores it."
L["Three states per surface: Active (block) / Paused (detect + log, don't hide) / Off (do nothing)."] = "Active blocks spam in this chat type. Paused records it in History and leaves it in chat. Off ignores it."

-- Config panel: Allowlist section
L["Type part of a name or realm, then click Apply to filter the list below. You can also search the word shown under each name: manual, history, or import."] = "Type part of a name or realm, then click Apply to filter the list below. You can also search the word shown under each name: manual, history, or import."
L["Type part of a name, then click Apply to filter the list below. You can also search the word shown under each name: manual, history, or import."] = "Type part of a name, then click Apply to filter the list below. You can also search the word shown under each name: manual, history, or import."
L["Apply"] = "Apply"
L["Apply the search box to the allowlist below and reset to page 1."] = "Search Allowed Players and return to the first page."
L["Export"] = "Export"
L["Open a window with your entire allowlist as text you can copy and save."] = "Open a window where you can copy and save your Allowed Players list."
L["Import"] = "Import"
L["Paste in a previously exported allowlist to add those entries to your current one."] = "Add players from a previously exported Allowed Players list."
L["Add from History"] = "Add from History"
L["Enter as Name-Realm. The sender must already appear in your History. You can't allowlist arbitrary names, only ones Sift has actually seen."] = "Enter Name-Realm for a sender already in your History."
L["Enter the player's full name, first name and surname. The sender must already appear in your History. You can't allowlist arbitrary names, only ones Sift has actually seen."] = "Enter the first name and surname of a sender already in your History."
L["Add"] = "Add"
L["Add the Name-Realm in the box to the allowlist."] = "Add the Name-Realm in the box to Allowed Players."
L["Add the player named in the box to the allowlist."] = "Add the player named in the box to Allowed Players."
L["Undo"] = "Undo"
L["Restore the entry you just removed."] = "Put the player you just removed back on the list."
L["Prev"] = "Prev"
L["Show the previous page of allowlist entries."] = "Show the previous page of Allowed Players."
L["Next"] = "Next"
L["Show the next page of allowlist entries."] = "Show the next page of Allowed Players."
L["Enter a sender by their full name."] = "Enter a sender by their full name."
L["Sift can only manually allow players already present in History."] = "You can only add players who appear in History."
L["Enter a sender as Name-Realm."] = "Enter a sender as Name-Realm."
L["Allowlist API is unavailable."] = "Allowed Players is unavailable. Type /reload and try again."
L[" Manual block removed."] = " Your block was removed."
L["Added %s."] = "Added %s."
L["%s is already allowlisted."] = "%s is already on your Allowed Players list."
L["Removed %s."] = "Removed %s."
L["Restored %s."] = "Put %s back on the list."
L["Import text is empty."] = "Import text is empty."
L["Line %s is not key=value."] = "Line %s is not key=value."
L["Duplicate format line."] = "Duplicate format line."
L["Duplicate version line."] = "Duplicate version line."
L["Duplicate exportedAt line."] = "Duplicate exportedAt line."
L["Line %s must have 6 entry fields."] = "Line %s must have 6 entry fields."
L["Line %s has an invalid GUID."] = "Line %s has an invalid GUID."
L["Line %s repeats a GUID."] = "Line %s repeats a GUID."
L["Line %s has invalid name fields."] = "Line %s has invalid name fields."
L["Line %s has an invalid source."] = "Line %s has an invalid source."
L["Line %s has invalid addedAt."] = "Line %s has invalid addedAt."
L["Line %s has invalid lastSeenAt."] = "Line %s has invalid lastSeenAt."
L["Line %s has an unknown key."] = "Line %s has an unknown key."
L["Import format must be Sift-allowlist."] = "Import format must be Sift-allowlist."
L["Import version must be 1."] = "Import version must be 1."
L["exportedAt must be positive."] = "exportedAt must be positive."
L["Import contains no entries."] = "Import contains no entries."
L["Imported %s entries%s%s."] = "Imported %s entries%s%s."
L["; skipped %s"] = "; skipped %s"
L["; lifted %s manual blocks"] = "; removed %s of your blocks"
L["Import includes entries that are already allowlisted. Overwrite matching entries?"] = "Some players are already on your Allowed Players list. Overwrite their entries?"
L["Overwrite"] = "Overwrite"
L["%s - added %s - seen %s"] = "%s - added %s - seen %s"
L["Page %s of %s"] = "Page %s of %s"
L["Sift Allowlist Export"] = "Export Allowed Players"
L["Sift Allowlist Import"] = "Import Allowed Players"
L["Manage senders that Sift should trust."] = "Manage players whose messages Sift should allow."
L["No allowlist entries"] = "No allowed players yet"
L["Use Restore + Always allow in History, or import."] = "Use Restore + Always Allow in History, or import a list."
L["Entries: %s"] = "Entries: %s"
L["manual"] = "manual"
L["history"] = "history"
L["import"] = "import"

-- Config panel: Blocked section
L["Type part of a name to filter the list below. Press Escape to clear the search."] = "Type part of a name to filter the list below. Press Escape to clear the search."
L["Clear the search and show the whole Blocked list."] = "Clear the search and show all blocked players."
L["Clear All"] = "Remove All"
L["Remove every player from the Blocked list. Confirmation required."] = "Remove everyone from Blocked Players. Sift asks you to confirm first."
L["Show the previous page of the Blocked list."] = "Show the previous page of Blocked Players."
L["Show the next page of the Blocked list."] = "Show the next page of Blocked Players."
L["%s (blocked by you)"] = "%s (blocked by you)"
L["%s (blocked by Sift)"] = "%s (blocked by Sift)"
L["Removed blocked actor."] = "Player removed from Blocked Players."
L["Blocked actors cleared."] = "Removed all players from Blocked Players."
L["Clear all blocked actors?"] = "Remove everyone from Blocked Players?"
L["Clear"] = "Clear"
L["Blocked actors: %s"] = "Blocked players: %s"
L["Blocked actors: %s of %s"] = "Blocked players: %s of %s"
L["No blocked players match \"%s\""] = "No blocked players match \"%s\""
L["Clear the search to see the whole list."] = "Clear the search to see the whole list."
L["blocked by you - blocks %s - last %s"] = "blocked by you - blocks %s - last %s"
L["blocked by Sift - blocks %s - last %s"] = "blocked by Sift - blocks %s - last %s"
L["Review actors currently tracked as blocked."] = "Review players blocked by you or by Sift."
L["Add a manual block"] = "Block a Player"
L["Hide players you blocked in guild Discord chat"] = "Hide players you blocked in guild Discord chat"
L["Guild Discord chat from players you blocked yourself is hidden too. Off by default, so those messages still show until you turn this on."] = "Guild Discord chat from players you blocked yourself is hidden too. Off by default, so those messages still show until you turn this on."
L["Right-click a player name in chat and choose Block (Sift)."] = "Right-click a player name in chat and choose Block (Sift)."
L["No blocked actors"] = "No blocked players"
L["Nothing to manage."] = "Nothing to manage."

-- Config panel: My Keywords / Never Block sections (KEYWORD_SECTIONS)
L["Block phrase"] = "Block phrase"
L["Type a word or phrase to block. Sift hides messages that contain it."] = "Type a word or phrase to block. Sift hides messages that contain it."
L["Allow phrase"] = "Allow phrase"
L["Type a word or phrase that should always come through, unless you blocked the sender yourself."] = "Type a word or phrase that should always come through, unless you blocked the sender yourself."
L["Search"] = "Search"
L["Type to match by phrase. Click Apply to filter the list below."] = "Type to match by phrase. Click Apply to filter the list below."
L["Apply the search box to the list below and reset to page 1."] = "Apply the search box to the list below and reset to page 1."
L["Remove All"] = "Remove All"
L["Remove every phrase in this list. Asks for confirmation first."] = "Remove every phrase in this list. Asks for confirmation first."
L["Add the phrase in the box to this list."] = "Add the phrase in the box to this list."
L["Show the previous page."] = "Show the previous page."
L["Show the next page."] = "Show the next page."
L["Removed %s phrase(s)."] = "Removed %s phrase(s)."
L["Remove every phrase from your keyword block list (%d in total)? This cannot be undone."] = "Remove all phrases from Blocked Phrases (%d in total)? This cannot be undone."
L["Remove every phrase from your never-block list (%d in total)? This cannot be undone."] = "Remove all phrases from Allowed Phrases (%d in total)? This cannot be undone."
L["Keyword rules are unavailable."] = "Phrase lists are unavailable. Type /reload and try again."
L["Added \"%s\"."] = "Added \"%s\"."
L["That matches \"%s\", already in this list."] = "That matches \"%s\", already in this list."
L["This list is full (%d maximum). Remove something first."] = "This list is full (%d maximum). Remove something first."
L["Enter a word or phrase."] = "Enter a word or phrase."
L["That phrase is too short. Try a longer one."] = "That phrase is too short. Try a longer one."
L["Nothing to remove."] = "Nothing to remove."
L["added %s"] = "added %s"
L["Removed \"%s\"."] = "Removed \"%s\"."
L["Could not remove \"%s\"."] = "Could not remove \"%s\"."
L["Words and phrases you want hidden. Messages containing them are blocked even when Sift's own filter would let them through."] = "Messages containing these phrases are blocked even when Sift's own filter would let them through."
L["A phrase also catches longer text that contains it, so \"tank lf\" also catches \"tank lfm dungeon\". Use distinctive phrases. Anything blocked this way stays in History."] = "A phrase also catches longer text that contains it, so \"tank lf\" also catches \"tank lfm dungeon\". Use distinctive phrases. Anything blocked this way stays in History."
L["No keywords yet"] = "No blocked phrases yet"
L["Add a word or phrase above to start blocking it."] = "Add a word or phrase above to start blocking it."
L["Words and phrases that protect a message. Anything containing one is never blocked, unless you blocked the sender yourself."] = "Messages containing these phrases get through unless you blocked the sender yourself."
L["|cffff6060Careful:|r these win over Sift's own filter, so a spammer who guesses one of your phrases can put it in a message and walk straight through. Use long, distinctive phrases, not common words. Only your Allowlist and the players you have blocked yourself outrank this."] = "|cffff6060Careful:|r these win over Sift's own filter, so a spammer who guesses one of your phrases can put it in a message and walk straight through. Use long, distinctive phrases, not common words. Only your Allowed Players list and the players you have blocked yourself outrank this."
L["No never-block phrases"] = "No allowed phrases yet"
L["Sift's filter decides on its own until you add one."] = "Sift's filter decides on its own until you add one."
L["Unavailable"] = "Unavailable"
L["Keyword rules failed to load."] = "Sift couldn't load your phrase lists. Type /reload and try again."

-- Config panel: History section
L["Total detections"] = "Total Caught"
L["Every message Sift has caught on this character, including messages from players you blocked yourself, ones left in chat because a category or surface was Paused, and ones you restored. Clearing History does not reset this."] = "Every message Sift has caught on this character, including messages from players you blocked yourself, ones left in chat because a category or chat type was Paused, and ones you restored. Clearing History does not reset this."
L["Total blocks"] = "Total blocks"
L["Messages Sift blocked on this character, including messages from players you blocked yourself. Messages left in chat because a category or surface was Paused are not counted, unless you later used Block retroactively on them."] = "Messages Sift blocked on this character, including messages from players you blocked yourself. Messages left in chat because a category or chat type was Paused are not counted, unless you later used Block Retroactively on them."
L["Total restores"] = "Total Restored"
L["Blocked messages you restored in History on this character."] = "Blocked messages you restored in History on this character."
L["Maximum history entries"] = "Maximum History Entries"
L["The most History entries Sift keeps for each character. The oldest are removed first, and lifetime totals are not affected."] = "The most History entries Sift keeps for each character. The oldest are removed first, and lifetime totals are not affected."
L["Account total"] = "Account total"
L["The most History entries Sift keeps across all your characters combined. If lowering it would remove entries, Sift asks first and then trims the oldest right away. The limit is also checked each time you log in."] = "The most History entries Sift keeps across all your characters combined. If lowering it would remove entries, Sift asks first and then trims the oldest right away. The limit is also checked each time you log in."
L["Clear History"] = "Clear History"
L["Delete all retained History entries. Lifetime stats counters are preserved. Confirmation required."] = "Clear all entries from History. Your lifetime totals stay the same. Sift asks you to confirm first."
L["History cleared."] = "History cleared."
L["History clear API is unavailable."] = "Sift can't clear History. Type /reload and try again."
L["History trimmed to %s entries per character."] = "History trimmed to %s entries per character."
L["History trim API is unavailable."] = "Sift can't shorten History. Type /reload and try again."
L["History trimmed account-wide to %s total entries."] = "History trimmed account-wide to %s total entries."
L["Clear all Sift history?"] = "Clear all Sift History?"
L["Trim history on every character down to the new maximum?"] = "Trim History on every character to the new maximum?"
L["Trim"] = "Trim"
L["Trim history across all characters down to the new account-wide maximum?"] = "Trim History across all characters to the new account maximum?"
L["Retained entries: %s"] = "Retained entries: %s"
L["Account-wide records: %s"] = "Account-wide records: %s"
L["Control retained block history."] = "Choose how much History to keep."

-- Config panel: UI section
L["Show minimap button"] = "Show minimap button"
L["Toggle the Sift launcher icon on the minimap."] = "Toggle the Sift launcher icon on the minimap."
L["Reset History Panel"] = "Reset History Window"
L["Move this panel back to the middle of the screen at its normal size. History and Config share one panel, so this resets both."] = "Move the window back to the center of the screen at its normal size. History and Options share this window."
L["Reset Config Panel"] = "Reset Options Window"
L["Move this panel back to the middle of the screen at its normal size. Config and History share one panel, so this does the same as Reset History Panel."] = "Move the window back to the center of the screen at its normal size. This does the same thing as Reset History Window."
L["History panel position reset."] = "History window position reset."
L["History panel reset API is unavailable."] = "Sift can't reset the History window. Type /reload and try again."
L["Config panel position reset."] = "Options window position reset."
L["Panel size and position, the minimap button, and resetting all settings."] = "Window size and position, the minimap button and all settings."

-- Config panel: UI section, Reset Settings
L["Reset Settings"] = "Reset These Settings"
L["Puts every setting back to its default, and asks first. Your Allowlist, Blocked list, My Keywords, and Never Block are kept, but if you had raised Maximum history entries or Account total, History entries over the default limit are removed right away, oldest first."] = "Sift asks before resetting all settings. Your Allowed Players, Blocked Players, Blocked Phrases and Allowed Phrases lists stay intact. If resetting Maximum History Entries or Account total lowers a limit, Sift removes excess entries right away, oldest first."
L["Settings reset to defaults."] = "Settings reset to defaults."
L["Settings API is unavailable."] = "Settings API is unavailable."
L["Reset Sift settings to defaults?"] = "Reset Sift settings to defaults?"

-- Config panel: resize handle
L["Resize panel"] = "Resize Window"
L["Drag to resize the Config panel."] = "Drag to resize the Options window."
L["Minimum size: 600 \195\151 400."] = "Minimum size: 600 \195\151 400."

-- FirstRunChooser panel
L["Sift: choose what to hide"] = "Sift: choose what to hide"
L["Pick what Sift hides. You can change these any time with /sift config."] = "Pick what Sift hides. You can change these any time with /sift config."
L["Keep current settings"] = "Keep current settings"
L["%s (paused)"] = "%s (paused)"
L["Filter choices not saved. Sift will ask again next login; change them any time with /sift config."] = "Filter choices not saved. Sift will ask again next login; change them any time with /sift config."

-- Player menu: block confirmation on a guild or character-community roster row
L["Block %s? Sift will hide their messages in your chat windows: say, yell, whispers, emotes, channels, and guild, officer and community chat. Their messages still show in the chat inside the guild and Communities window, and in party, raid and instance chat."] = "Block %s? Sift will hide their messages in your chat windows: say, yell, whispers, emotes, channels, and guild, officer and community chat. Their messages still show in the chat inside the guild and Communities window, and in party, raid and instance chat."
L["Guild Discord chat stays visible unless you turn it on in /sift config > Blocked."] = "Guild Discord chat stays visible unless you turn it on in /sift config > Blocked Players."
L["Block"] = "Block"
L["Cancel"] = "Cancel"
L["this player"] = "this player"
L["Blocked %s. Undo in /sift config > Blocked."] = "Blocked %s. To unblock them, type /sift config and remove them from Blocked Players."
L["%s is already blocked."] = "%s is already blocked."
L["Block (Sift) - unavailable for this message"] = "Block (Sift) - unavailable for this message"
L["Blocked (Sift)"] = "Blocked (Sift)"
L["Block (Sift)"] = "Block (Sift)"
L["Blocked Players"] = "Blocked Players"
L["Confirm"] = "Confirm"

-- DB.lua: keyword-phrase merge notice
L["%d of your %s phrases matched another phrase already in the list, so we combined the duplicates. What gets filtered has not changed."] = "%d of your %s matched another entry in the list. Sift combined the duplicates."

-- Init.lua: /sift command output
L["history panel is unavailable."] = "the History window is unavailable. Type /reload and try again."
L["config panel is unavailable."] = "the Options window is unavailable. Type /reload and try again."
L["allow requires a sender from History, by their full name."] = "allow requires a sender from History, by their full name."
L["allow requires a sender from History, formatted as Name-Realm."] = "allow requires a sender from History, formatted as Name-Realm."
L["sender is already allowlisted or cannot be allowlisted."] = "this sender is already on your Allowed Players list or can't be added."
L[" Your manual block on them was removed."] = " Your block on them was removed."
L["allowlisted %s."] = "added %s to Allowed Players."
L["rebuild API unavailable."] = "rebuild API unavailable."
L["stats rebuilt from retained history: %s entries counted. Reload or reopen the History panel to refresh the stats display."] = "rebuilt totals from History. Entries counted: %s. Reopen the History window to see the updated totals."
L["usage: %s"] = "usage: %s"
L["brought your BawrSpam data back, but a follow-up step failed. A /reload should finish it."] = "brought your BawrSpam data back, but a follow-up step failed. A /reload should finish it."
L["could not bring back your BawrSpam data this time. It will try again next login."] = "could not bring back your BawrSpam data this time. It will try again next login."

-- DB.lua: chat notices
L["enforcing new account-wide history cap: trimmed %d records (%d per-char excess, %d global). Open /sift config > History to adjust the caps."] = "trimmed %d History entries (%d over character limits, %d over the account limit). Type /sift config and choose History to change the limits."
L["could not initialize: Foundry.DB is missing."] = "could not start. Update or reinstall Foundry-1.0, then restart the game."
L["brought back %d allowed players and %d blocked senders from BawrSpam"] = "brought back %d allowed players and %d blocked senders from BawrSpam"

-- DB.lua: keyword-phrase removal notice
L["Removed from your %s because they are now too short to use: %s"] = "Removed from your %s because they are now too short to use: %s"

-- FoundryCheck.lua: chat notices
L["did not start: Foundry-1.0 is out of date. Update Foundry-1.0 to version 1.0.116 or newer, then type /reload."] = "did not start: Foundry-1.0 is out of date. Update Foundry-1.0 to version 1.0.116 or newer, then type /reload."
L["did not start: %s loaded an older copy of Foundry-1.0. Update %s and Foundry-1.0, then type /reload."] = "did not start: %s loaded an older copy of Foundry-1.0. Update %s and Foundry-1.0, then type /reload."
