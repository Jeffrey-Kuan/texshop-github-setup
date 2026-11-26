# TeXShop GitHub Setup

A small Mac app that sets up someone else's TeXShop the way mine is: the
Typeset button builds their copy of the Ximera sandbox on GitHub and opens
the page's tagged PDF, with no TeX installed on the Mac.

## What the app does, in order

1. Checks that TeXShop is installed and has been opened once.
2. Checks for git; if it is missing, starts Apple's installer for the
   command line tools.
3. Copies into `~/Library/TeXShop`: the engine `GitHub-PDF.engine`, the
   helper scripts `github-pdf-cancel` and `github-pdf-copilot`, a quotes
   file, GitHub's command line tool `gh`, and two items in the Macros menu.
   Anything it replaces is kept as a dated copy.
4. Signs the Mac in to GitHub with GitHub's own browser sign-in, or first
   opens GitHub's sign-up page.
5. Makes the person's own repository from the template
   (`Jeffrey-Kuan/ximera-sandbox`) and downloads it to
   `~/Documents/GitHub/NAME`. They choose public with a website (GitHub
   Pages is switched on) or private without one (the repository variable
   `PUBLISH` is set to `false`).
6. Asks whether they want news about updates. Only on "yes" does it open the
   sign-up page, where they type their address themselves. The app never
   reads or sends an email address.
7. Opens `src/first-steps/main.tex` in TeXShop, with a first line that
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
3. **GitHub's command line tool.** Download the macOS universal build of
   `gh` from https://github.com/cli/cli/releases, and put its `bin/gh` at
   `vendor/gh` and its `LICENSE` at `vendor/LICENSE`.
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

- "Ask Copilot" needs the Copilot command line tool, which each person
  installs by running `gh copilot` once; it uses their own allowance.
- Nothing stops a person from editing the installed scripts or the
  workflows in their own repository.
- There is no automatic update: send out a new disk image. Running the
  setup again replaces the engine, scripts and menu items; the repository
  step can be quit.
