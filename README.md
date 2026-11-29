# TeXShop GitHub Setup

A small Mac app that sets up someone else's TeXShop the way mine is: the
Typeset button builds their copy of the Ximera sandbox on GitHub and opens
the page's tagged PDF, with no TeX installed on the Mac.

## What the app does, in order

1. Checks that TeXShop is installed and has been opened once.
2. Checks for git; if it is missing, starts Apple's installer for the
   command line tools.
3. Copies into `~/Library/TeXShop`: the engine `GitHub-PDF.engine`, the
   helper scripts `github-pdf-cancel`, `github-pdf-changes`,
   `github-pdf-copilot` and `github-pdf-open`, a quotes file, GitHub's command line tool `gh`, and
   five items in the Macros menu ("Open PDF", "Show changes since last good
   compile", "Open last good version", "Cancel GitHub compile", "Ask
   Copilot about failed compile"), and the
   settings file for the anonymous usage reports (below).
   Anything it replaces is kept as a dated copy.
4. Signs the Mac in to GitHub with GitHub's own browser sign-in, or first
   opens GitHub's sign-up page.
5. Makes the person's own repository from the template
   (`Jeffrey-Kuan/ximera-sandbox`) and downloads it to
   `~/Documents/GitHub/NAME`. They choose public with a website (GitHub
   Pages is switched on) or private without one (the repository variable
   `PUBLISH` is set to `false`).
6. Offers to set up GitHub Copilot for the "Ask Copilot" menu item
   (optional; opens Terminal with `gh copilot`).
7. Asks whether they want news about updates. Only on "yes" does it open the
   sign-up page, where they type their address themselves. The app never
   reads or sends an email address.
8. Opens `src/first-steps/main.tex` in TeXShop, with a first line that
   selects the GitHub-PDF engine.

## Files

| File | What it is |
|---|---|
| `config.sh` | Settings: template repository, sign-up page, app name and version. |
| `Setup.applescript` | The app's windows. |
| `setup.sh` | The work behind each window. |
| `payload/` | What gets installed into TeXShop. These are the copies that are sent out; my own are in `~/Library/TeXShop`. When I change mine, copy them here again (keeping the `PATH` line, which also looks in `bin/github-cli`). |
| `build.sh` | Builds the app; with `--sign`, signs it and makes the disk image. |

## Before it can be sent out

1. **Template repository.** Nothing to do: `ximera-sandbox` is public and
   already marked as a template.
2. **Sign-up page.** Make a form that collects an email address and put its
   address in `SIGNUP_URL` in `config.sh`.
3. **GitHub's command line tool.** `vendor/gh` (not kept in git) is the
   universal binary taken out of `gh_VERSION_macOS_universal.pkg` from
   https://github.com/cli/cli/releases (`pkgutil --expand-full`), checked
   against the release's checksums file; `vendor/LICENSE` is its licence.
   Currently 2.106.0.
4. **Signing.** With an Apple Developer account:
   - create a "Developer ID Application" certificate and install it in the
     keychain of this Mac;
   - store the notarization login once:
     `xcrun notarytool store-credentials texshop-setup --apple-id APPLE-ID --team-id TEAMID`
     (it asks for an app-specific password from appleid.apple.com);
   - then:

         SIGN_IDENTITY="Developer ID Application: NAME (TEAMID)" \
         NOTARY_PROFILE=texshop-setup ./build.sh --sign

   The result is `build/TeXShop-GitHub-Setup.dmg`.

## Testing

`./build.sh` makes an unsigned app in `build/` that runs on this Mac.
To test the install step alone without touching the real TeXShop folder:

    SETUP_TEST=1 HOME=/some/empty/folder ./setup.sh install

(the folder needs a copy of `Library/TeXShop/Macros/Macros_Latex.plist`).

## Limits

- "Ask Copilot" uses each person's own Copilot allowance.
- Nothing stops a person from editing the installed scripts or the
  workflows in their own repository.
- There is no automatic update: send out a new disk image. Running the
  setup again replaces the engine, scripts and menu items; the repository
  step can be quit.

## Anonymous usage reports

After each press of Typeset (and each use of "Show changes" or "Ask
Copilot") the engine sends one line to the address in `config.sh`
(`REPORT_URL`, `REPORT_FIELD`); with `REPORT_URL` empty, nothing is sent.
The first dialog of the setup says so.

The line, fields separated by `|`: format (1), app version, random install
number, macOS version, Mac type, action, kind of repository, result, total
seconds, seconds waiting for GitHub, TeX Live year, error type, number of
errors, pages, tagged (yes/no). The error type comes from a fixed list in
`payload/github-pdf-report`; anything else is sent as "other". Names of
files, folders, repositories and people, document text and LaTeX's own
messages are never sent.

On each Mac: `~/Library/TeXShop/GitHub-PDF-reports.conf` (`send=no` stops
the reports); each report sent is also written to
`~/Library/TeXShop/GitHub-PDF.log`. Running the setup again keeps the
install number and a `send=no`.

For a Google Form with one question: in the response spreadsheet, make a
second sheet, type the headings format, app, id, macos, mac, action, kind,
result, total, github, texlive, error, errors, pages, tagged in its first
row, and put this in cell A2; the reports then appear split into columns:
`=ARRAYFORMULA(IF('Form Responses 1'!B2:B="",,SPLIT('Form Responses 1'!B2:B,"|",FALSE,FALSE)))`

## News

Once a day (at the end of a press of Typeset) the engine reads `news.json`
from the public repository `Jeffrey-Kuan/tsb-github-news` (`NEWS_URL` in
`config.sh`) and shows each new message once, as a Mac notification and
in TeXShop's console with its link. On a Mac's first check it only
remembers the messages already there. `news=no` in
`~/Library/TeXShop/GitHub-PDF-reports.conf` switches it off.

## GitHub minutes

Private repositories use GitHub Actions minutes (2,000 a month on a free
account, 3,000 on Pro; public repositories are free). After every compile
in a private repository, the engine shows an estimate in the console: this
month's runs in the person's own private repositories, each rounded up to
a whole minute, as GitHub bills them (`payload/github-pdf-minutes`). The
count is made at most once an hour, and the console says when. From 80% on
it is also a Mac notification, once a day.
GitHub's exact figure would need the broad "user" permission, so it is not
used. `minutes_allowance=` in `GitHub-PDF-reports.conf` sets another
allowance; `minutes=no` switches it off.

## Known problems

Some failed compiles are bugs in LaTeX itself, not mistakes in the
document. The public file `known-issues.json` in the sandbox repository
(`KNOWN_ISSUES_URL` in `config.sh`) lists them: for each, a piece of text
to look for in LaTeX's log, an explanation, what to do, and links. When a
compile fails and the log matches, the engine prints the entry under
LaTeX's messages, and "Ask Copilot" includes it in the question, so that
Copilot does not hunt for a mistake that is not there
(`payload/github-pdf-known`). The list is read at most once a day; edit it
on github.com to add an entry.
