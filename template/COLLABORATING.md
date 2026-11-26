# Working together on these documents: a guide for new collaborators

This guide is for a colleague who has never used GitHub. At the end you
will be able to open our LaTeX documents in your web browser, compile them
to PDF, and share your changes.

You need a web browser and an email address. Nothing has to be installed on
your computer, LaTeX included, and everything here is free. Allow about 20
minutes the first time; most of that is waiting.

## How it works, in short

- The documents live in a private **repository** (a project folder) on
  GitHub. Only people who have been invited can see it.
- You edit in a **Codespace**: an editor in your browser, running on a
  computer at GitHub that already has LaTeX on it. Each of us has our own
  Codespace, with our own copy of the files.
- When you are happy with a change you **commit** it (save it with a short
  note) and **sync** (send it to GitHub and fetch what others sent). That
  is how we see each other's work.

## Step 1. Create a GitHub account

1. Go to https://github.com/signup
2. Enter your email address, choose a password and a username.
3. Confirm your email address with the code GitHub sends you.
4. **Send your username to the owner of the repository.** They cannot
   invite you without it.

## Step 2. Accept the invitation

Once you have been invited, GitHub sends you an email with the subject
"... invited you to collaborate".

1. Open that email and click **View invitation**, or go to
   https://github.com/OWNER/REPO/invitations
2. Click **Accept invitation**.

You are now looking at the repository:
https://github.com/OWNER/REPO

Before you accept, that address shows a "404 - page not found" message.
That is how GitHub hides private repositories; it does not mean the link
is wrong.

## Step 3. Open the editor (a Codespace)

1. On the repository page, click the green **Code** button.
2. Click the **Codespaces** tab, then **Create codespace on main**.
3. Wait. The first time takes several minutes, because a full LaTeX
   installation is being prepared for you. A new browser tab shows the
   progress. When you see a list of files on the left, it is ready.

You only create a Codespace once. Later you reopen the same one (see
"Stopping and coming back" below).

## Step 4. Compile a document

1. In the file list on the left, click `main.tex`. The LaTeX source opens in the middle.
2. Press Ctrl+S (Cmd+S on a Mac) to save. Saving compiles the document; a
   spinning icon at the bottom of the window shows that it is working.
3. Click the **View LaTeX PDF** icon at the top right of the editor (a page
   with a magnifying glass). The PDF opens beside the source.

From now on, every time you save, the PDF updates.

If the document has a LaTeX mistake, a red error count appears at the
bottom left; click it to see the messages and the line numbers.

## Step 5. Share your changes

Do this whenever you reach a point worth keeping, and always before you
stop for the day.

1. Click the **Source Control** icon in the bar at the far left (three
   dots joined by lines; it shows a number when you have changes).
2. Type a short note in the **Message** box, for example
   "Rewrite the introduction".
3. Click **Commit**. If you are asked "There are no staged changes... stage
   all your changes and commit them directly?", answer **Yes**.
4. Click **Sync Changes**. This sends your commit to GitHub and brings in
   anything the others have sent.

## Step 6. Start each session by fetching the others' work

Before you start typing, open **Source Control** and click the circular
arrows at the bottom left of the window (or **Sync Changes** if it is
shown). This brings your copy up to date and avoids most trouble.

## Stopping and coming back

- When you finish, just close the browser tab. The Codespace stops by
  itself after 30 minutes without activity.
- To come back, go to https://github.com/codespaces and click the name of
  your Codespace. It opens as you left it, in well under a minute.
- **Only what you committed and synced is safe.** A Codespace that has not
  been used for 30 days is deleted, together with anything in it that was
  not synced.

## Adding a new document or picture

- Drag files from your computer onto the file list on the left to upload
  them.
- Give each document its own folder, with its pictures and bibliography
  files inside.
- To get a PDF onto your computer, right-click it in the file list and
  choose **Download**.

## If two of us changed the same lines

Each of us works on a separate copy, so if two people change the same
lines before syncing, GitHub cannot decide which version to keep. Sync
then reports a **merge conflict**, and the file shows both versions,
marked with lines of `<<<<<<<`, `=======` and `>>>>>>>`.

1. Above each marked place, choose **Accept Current Change** (yours),
   **Accept Incoming Change** (theirs) or **Accept Both Changes**.
2. Save the file, then commit and sync as in Step 5.

If you are unsure, stop and ask. Nothing is lost: GitHub keeps every
earlier version. Conflicts are rare if each of us syncs at the start and
at the end of a session, and says which part we are working on.

## Writing at the same time

For working on the same file together, as in Google Docs, one of us starts
a **Live Share** session from their Codespace and sends the other a link.
The guest joins in a browser and does not need their own Codespace. The
session lasts while the host's Codespace is open.

## Cost

A free GitHub account includes about 60 hours of Codespace time a month.
Only the time your Codespace is running counts, and it stops by itself.
If the allowance runs out, the Codespace will not start again until the
next month; you are not charged unless you have given GitHub a payment
method and allowed spending.

## For the owner: inviting someone

1. Go to https://github.com/OWNER/REPO/settings/access
2. Click **Add people**, type their GitHub username, and send the
   invitation.

Everyone invited can see and change every document in this repository.
