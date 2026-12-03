# Discord recipes (Chrome tab)

Everything here runs on the **user's logged-in Chrome**: JS through `osascript -l JavaScript` (`tab.execute()`), real keys through a computer-use tool (cmux-cua) with pid + window_id and `delivery_mode: "foreground"`.

## Common rules

- **Tab safety.** Before every click, key or `set URL`, check `location.href` starts with `https://discord.com/` and is the expected channel. The active tab can drift to another tab during a loop. Use one dedicated tab; find it by URL, never by index.
- **Encoding.** JXA reads script files as MacRoman: escape every non-ASCII character as `\uXXXX`. Never write `\n` inside an AppleScript JS string (it becomes a real newline): use `String.fromCharCode(10)`. Do not name a variable `key`.
- **Never** click a voice channel or anything that joins a call. If it happens: JS-click `button[aria-label="Disconnect"]` and tell the user.
- Times: message `time[datetime]` is UTC → add 7 h for Asia/Bangkok.

## A. Read review threads and the Target channel (evidence)

1. Open the review channel by JS-clicking its sidebar link `a[href$="/<review channel id>"]` (text channel only). For the Target channel, set the tab URL to its URL instead and apply step 3 to the lead's post of the day (note whether it shows a thread) and to the user's own messages (scroll up until 5 working days back).
2. Each review request shows as a message "started a thread: PYR-xxx …". JS-click its `a[role=link]` whose text starts with the key → `location.href` becomes `…/threads/<id>` and the page lists that thread's messages. Drop the "started a thread" rows.
3. For each message keep: author, `time[datetime]` (→ Thai time), text. A grouped follow-up message has no author → it belongs to the previous author; mark it "(ผู้ส่งเดียวกัน, ไม่ยืนยัน)".
4. Old/archived thread: open the Threads panel (`[aria-label=Threads]`), search the bare number (`458`, not `PYR-458`).
5. When done, set the tab URL back to the Target channel URL (its sidebar link may not be found after opening a thread).

A thread that does not open → record it as "เปิดไม่ได้" in the gaps list; never count it as 0.

## B. Post a new message (only after Approve)

Every other method failed in practice: `type_text` never lands; JS `execCommand('insertText')` leaves the editor out of sync so Return clears the box without sending.

1. Write the approved text (real newlines) to a file, `pbcopy < file`, check `pbpaste | wc -c` equals the file size.
2. Open a **new dedicated Chrome tab** on the Target channel URL, or on the lead's thread URL (`…/threads/<id>`) when that is the destination shown at the SKILL step 5 checkpoint. Get pid + window_id; `tell application "Google Chrome" to activate`.
3. Discord restores the last draft: read the box length. If > 2 (zero-width chars), clear with real keys: `hotkey cmd+a`, `press_key delete`. Never clear with JS.
4. JS only to focus: `document.querySelector('[role=textbox]').focus()`.
5. `hotkey cmd+v`. Read the box back: exactly one copy, header line first, pathname still the chosen channel or thread.
6. Re-check `location.pathname` right before sending; abort if it is not the chosen channel or thread. `press_key return`.
7. Verify after 3–4 s: box empty AND a `li[id^=chat-messages-]` contains the header line. Box still full → Return again (max 3). Box empty but no message → reload and look again; resend only if a reload still shows nothing.
8. Leave the dedicated tab open; tell the user which tab it is.

## C. Edit an already-posted message

Edit, never delete + repost (keeps the timestamp).

1. Focus the empty main box (JS `.focus()`), `press_key up` → the user's last message opens in edit mode (two `[role=textbox]`; the edit box is index 0). The edit box must start with the post header `<FirstName> <d Mon>`; if not, `press_key escape` and stop — never edit any other message.
2. Clear the edit box: `hotkey cmd+shift+up`, then `press_key delete`. Length must be ≤ 2. (`cmd+a` does not select here.)
3. **Never press Return while the edit box is empty** — Discord offers to delete the message.
4. Paste with a synthetic event (cmd+v does not reach the edit box): `dt=new DataTransfer(); dt.setData('text/plain', TEXT); tb.dispatchEvent(new ClipboardEvent('paste',{clipboardData:dt,bubbles:true,cancelable:true}))`. Build `TEXT` with Python `json.dumps` so Thai, emoji and newlines survive.
5. Read the box back, `press_key return`, verify the message shows the new text and "(edited)".
