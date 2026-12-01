#!/bin/bash
# setup.sh -- the working part of "TeXShop GitHub Setup".
#
# The app's windows are in Setup.applescript; each button there runs one of
# the commands below. Every command prints one short line for the app to
# show, and exits 0 on success.
#
#   check-texshop          is TeXShop installed, and has it been opened once?
#   check-git              is git available?
#   install                copy the engine, helper scripts and menu items
#   auth-status            is this Mac signed in to GitHub?
#   login                  open Terminal for GitHub's own sign-in
#   create NAME private|public
#                          make the person's repository from the template
#                          and download it; prints the path of the file
#                          to open. "public" also publishes the website
#                          (GitHub Pages); "private" switches publishing
#                          off, since a free account cannot publish from
#                          a private repository.
#   copilot-status         is GitHub's Copilot command line tool installed?
#   copilot                open Terminal to install it and sign in
#   open FILE              open a file in TeXShop

here=$(cd "$(dirname "$0")" && pwd)
. "$here/config.sh"

ts="$HOME/Library/TeXShop"
macros="$ts/Macros/Macros_Latex.plist"
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$ts/bin/github-cli:$here/payload/github-cli"

texshop_app() {
  for a in /Applications/TeX/TeXShop.app /Applications/TeXShop.app "$HOME/Applications/TeXShop.app"; do
    [ -d "$a" ] && { echo "$a"; return 0; }
  done
  mdfind "kMDItemCFBundleIdentifier == 'TeXShop'" 2>/dev/null | head -1 | grep .
}

case "$1" in

check-texshop)
  texshop_app >/dev/null || { echo "missing"; exit 1; }
  [ -f "$macros" ] || { echo "never-opened"; exit 2; }
  echo "ok"
  ;;

check-git)
  # /usr/bin/git exists on every Mac, but only works once Apple's command
  # line tools are installed.
  if xcode-select -p >/dev/null 2>&1 && git --version >/dev/null 2>&1; then echo "ok"; exit 0; fi
  if [ -x /opt/homebrew/bin/git ] || [ -x /usr/local/bin/git ]; then echo "ok"; exit 0; fi
  echo "missing"; exit 1
  ;;

install)
  [ -f "$macros" ] || { echo "TeXShop has not been opened on this Mac yet."; exit 1; }
  # (SETUP_TEST=1 skips this check, for testing in a throwaway home folder.)
  [ -z "$SETUP_TEST" ] && pgrep -x TeXShop >/dev/null && { echo "TeXShop is still open."; exit 1; }
  mkdir -p "$ts/Engines" "$ts/bin/github-cli" || { echo "Cannot write to $ts."; exit 1; }
  stamp=$(date +%Y%m%d-%H%M%S)

  # Engine and helper scripts. An older copy is kept beside TeXShop's
  # folders, not inside Engines (TeXShop would list it as an engine).
  put() {  # put SOURCE DESTINATION
    if [ -f "$2" ] && ! cmp -s "$1" "$2"; then
      mkdir -p "$ts/GitHub-PDF-backups"
      cp -p "$2" "$ts/GitHub-PDF-backups/$(basename "$2").$stamp"
    fi
    cp "$1" "$2" && chmod 755 "$2"
  }
  put "$here/payload/GitHub-PDF.engine"  "$ts/Engines/GitHub-PDF.engine" || { echo "Could not install the engine."; exit 1; }
  put "$here/payload/github-pdf-cancel"  "$ts/bin/github-pdf-cancel"
  put "$here/payload/github-pdf-copilot" "$ts/bin/github-pdf-copilot"
  put "$here/payload/github-pdf-changes" "$ts/bin/github-pdf-changes"
  put "$here/payload/github-pdf-report"  "$ts/bin/github-pdf-report"
  put "$here/payload/github-pdf-open"    "$ts/bin/github-pdf-open"
  put "$here/payload/github-pdf-news"    "$ts/bin/github-pdf-news"
  put "$here/payload/github-pdf-minutes" "$ts/bin/github-pdf-minutes"
  put "$here/payload/github-pdf-known"   "$ts/bin/github-pdf-known"
  # Settings for the anonymous usage reports. The random install number,
  # and a "send=no" the person has chosen, are kept from an earlier setup.
  conf="$ts/GitHub-PDF-reports.conf"
  rid=$(sed -n 's/^id=//p' "$conf" 2>/dev/null | head -1)
  [ -n "$rid" ] || rid=$(uuidgen | tr 'A-Z' 'a-z')
  rsend=$(sed -n 's/^send=//p' "$conf" 2>/dev/null | head -1)
  [ -n "$rsend" ] || rsend=yes
  rnews=$(sed -n 's/^news=//p' "$conf" 2>/dev/null | head -1)
  [ -n "$rnews" ] || rnews=yes
  rmin=$(sed -n 's/^minutes=//p' "$conf" 2>/dev/null | head -1)
  [ -n "$rmin" ] || rmin=yes
  rallow=$(sed -n 's/^minutes_allowance=//p' "$conf" 2>/dev/null | head -1)
  cat > "$conf" <<CONF
# Anonymous usage reports from the GitHub-PDF engine: one line for each press of
# Typeset (success or not, how long, error type; never file names or text).
# The full list is in ~/Library/TeXShop/bin/github-pdf-report, and each
# report sent is also written to ~/Library/TeXShop/GitHub-PDF.log.
# To stop sending them, change  send=yes  to  send=no.
#
# News about this tool: checked at most once a day, shown as a Mac
# notification. To switch it off, change  news=yes  to  news=no.
send=$rsend
news=$rnews
newsurl=$NEWS_URL
#
# Known problems in LaTeX, shown when a compile fails (read once a day).
knownurl=$KNOWN_ISSUES_URL
#
# This month's GitHub minutes (only private repositories use them): shown
# after every compile (counted at most once an hour), and as a
# notification, once a day, from 80% on. The
# allowance is a free account's 2000 unless set below (3000 for GitHub
# Pro). To switch it off, change  minutes=yes  to  minutes=no.
minutes=$rmin
minutes_allowance=$rallow
url=$REPORT_URL
field=$REPORT_FIELD
id=$rid
version=$APP_VERSION
CONF
  # The quotes file is the person's own once installed: never overwritten.
  [ -f "$ts/GitHub-PDF-quotes.txt" ] || cp "$here/payload/GitHub-PDF-quotes.txt" "$ts/GitHub-PDF-quotes.txt"
  # GitHub's command line tool, unless this Mac has one already.
  if [ -x "$here/payload/github-cli/gh" ]; then
    cp "$here/payload/github-cli/gh" "$ts/bin/github-cli/gh" && chmod 755 "$ts/bin/github-cli/gh"
    cp "$here/payload/github-cli/LICENSE" "$ts/bin/github-cli/LICENSE" 2>/dev/null
  fi

  # The five items in TeXShop's Macros menu. Items of the same name from an
  # earlier setup are replaced; everything else in the menu is left alone.
  cp -p "$macros" "$ts/Macros/Macros_Latex.plist.before-github-setup-$stamp"
  work=$(mktemp /tmp/texshop-github-setup.XXXXXX) || exit 1
  cp "$macros" "$work"
  plutil -convert xml1 "$work" || { echo "Could not read TeXShop's Macros menu."; rm -f "$work"; exit 1; }
  for name in "Cancel GitHub compile" "Ask Copilot about failed compile" "Show changes since last good compile" "Open last good version" "Open PDF"; do
    i=0
    while item=$(/usr/libexec/PlistBuddy -c "Print :submenu:$i:name" "$work" 2>/dev/null); do
      if [ "$item" = "$name" ]; then
        /usr/libexec/PlistBuddy -c "Delete :submenu:$i" "$work"
      else
        i=$((i + 1))
      fi
    done
  done
  plutil -insert submenu.0 -xml "$(cat "$here/payload/macro-copilot.xml")" "$work" \
    && plutil -insert submenu.0 -xml "$(cat "$here/payload/macro-cancel.xml")" "$work" \
    && plutil -insert submenu.0 -xml "$(cat "$here/payload/macro-open-good.xml")" "$work" \
    && plutil -insert submenu.0 -xml "$(cat "$here/payload/macro-changes.xml")" "$work" \
    && plutil -insert submenu.0 -xml "$(cat "$here/payload/macro-open-pdf.xml")" "$work" \
    && plutil -lint -s "$work" \
    || { echo "Could not add the items to TeXShop's Macros menu."; rm -f "$work"; exit 1; }
  cp "$work" "$macros"; rm -f "$work"
  # Nothing changed (the setup was run before): no need for the spare copy.
  cmp -s "$macros" "$ts/Macros/Macros_Latex.plist.before-github-setup-$stamp" && rm -f "$ts/Macros/Macros_Latex.plist.before-github-setup-$stamp"
  echo "installed"
  ;;

auth-status)
  command -v gh >/dev/null || { echo "no-gh"; exit 2; }
  if gh auth status -h github.com >/dev/null 2>&1; then
    gh api user -q .login 2>/dev/null || echo "signed-in"
    exit 0
  fi
  echo "signed-out"; exit 1
  ;;

login)
  # GitHub's own sign-in: a one-time code in Terminal, typed into GitHub's
  # page in the browser. The password never passes through this app.
  cmd=$(mktemp /tmp/github-sign-in.XXXXXX) || exit 1
  mv "$cmd" "$cmd.command"; cmd="$cmd.command"
  cat > "$cmd" <<EOT
#!/bin/bash
export PATH="$PATH"
clear
echo "Signing this Mac in to GitHub."
echo
echo "A code of eight characters appears below. Press Return, and your"
echo "browser opens a GitHub page: sign in there and type the code."
echo
gh auth login --hostname github.com --git-protocol https --web
echo
if gh auth status -h github.com >/dev/null 2>&1; then
  echo "Signed in. You can close this window and go back to the setup."
else
  echo "Not signed in. Go back to the setup and try again."
fi
rm -f "$cmd"
EOT
  chmod 700 "$cmd"
  open -a Terminal "$cmd"
  echo "opened"
  ;;

create)
  name="$2"; vis="$3"
  case "$vis" in private|public) ;; *) echo "usage: setup.sh create NAME private|public"; exit 64 ;; esac
  case "$name" in ''|*[!A-Za-z0-9._-]*|.*|-*) echo "A name can have letters, digits, hyphens, dots and underscores only."; exit 1 ;; esac
  login=$(gh api user -q .login 2>/dev/null) || { echo "This Mac is not signed in to GitHub."; exit 1; }
  parent="$HOME/Documents/GitHub"
  dest="$parent/$name"
  [ -e "$dest" ] && { echo "There is already a folder $dest. Choose another name."; exit 1; }
  if gh repo view "$login/$name" >/dev/null 2>&1; then
    echo "You already have a repository called $name on GitHub. Choose another name."; exit 1
  fi
  mkdir -p "$parent" && cd "$parent" || { echo "Cannot make the folder $parent."; exit 1; }
  err=$(gh repo create "$login/$name" "--$vis" --template "$TEMPLATE_REPO" 2>&1 >/dev/null) \
    || { echo "GitHub could not make the repository: $(printf '%s' "$err" | head -1)"; exit 1; }
  # The website. Public: switch GitHub Pages on, fed by the build. Private:
  # tell the build not to publish (it still makes the PDFs).
  if [ "$vis" = public ]; then
    gh api -X POST "repos/$login/$name/pages" -f build_type=workflow >/dev/null 2>&1
  else
    gh variable set PUBLISH --body false -R "$login/$name" >/dev/null 2>&1
  fi
  # GitHub fills the new repository from the template a moment later.
  ok=no
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    sleep 3
    rm -rf "$dest"
    if gh repo clone "$login/$name" "$dest" >/dev/null 2>&1 && [ -f "$dest/$FIRST_FILE" ]; then ok=yes; break; fi
  done
  [ "$ok" = yes ] || { echo "The repository was made (https://github.com/$login/$name) but could not be downloaded. Try the setup again in a minute with another name, or ask for help."; exit 1; }
  cd "$dest" || exit 1
  # Let git push with the GitHub sign-in, and sign commits with the GitHub
  # name. The address is GitHub's stand-in one, so no real address is
  # recorded in the repository.
  gh auth setup-git -h github.com >/dev/null 2>&1
  if [ -z "$(git config user.email)" ]; then
    id=$(gh api user -q .id 2>/dev/null)
    git config user.email "${id}+${login}@users.noreply.github.com"
  fi
  [ -n "$(git config user.name)" ] || git config user.name "$(gh api user -q '.name // .login' 2>/dev/null)"
  # Make TeXShop's Typeset button use the GitHub-PDF engine for the first
  # file. Pushing this also starts a build that has the settings above (the
  # build GitHub started when it made the repository came before them, and
  # is replaced by this one).
  if ! head -20 "$FIRST_FILE" | grep -q 'TS-program'; then
    { echo '% !TEX TS-program = GitHub-PDF'; cat "$FIRST_FILE"; } > "$FIRST_FILE.new" && mv "$FIRST_FILE.new" "$FIRST_FILE"
    git add -- "$FIRST_FILE" && git commit -q -m "Typeset $FIRST_FILE with the GitHub-PDF engine" \
      && git push -q origin HEAD >/dev/null 2>&1
  fi
  echo "$dest/$FIRST_FILE"
  ;;

copilot-status)
  if [ -x "$HOME/.local/share/gh/copilot/copilot" ] || command -v copilot >/dev/null; then echo "installed"; exit 0; fi
  echo "missing"; exit 1
  ;;

copilot)
  # "gh copilot" downloads GitHub's Copilot tool on its first run (it asks
  # first) and starts it; /login inside it signs in.
  cmd=$(mktemp /tmp/github-copilot-setup.XXXXXX) || exit 1
  mv "$cmd" "$cmd.command"; cmd="$cmd.command"
  cat > "$cmd" <<EOT
#!/bin/bash
export PATH="$PATH"
clear
echo "Setting up GitHub Copilot for the menu item"
echo "\"Ask Copilot about failed compile\"."
echo
echo "  1. If it asks whether to install the Copilot CLI, answer yes."
echo "  2. If it asks whether you trust this folder, answer yes."
echo "  3. When Copilot has started, type  /login  and follow what it says."
echo "     (If it says you are already signed in, skip this.)"
echo "  4. Type  /exit  to leave, then close this window."
echo
rm -f "$cmd"
mkdir -p "\$HOME/Library/TeXShop/copilot-setup" && cd "\$HOME/Library/TeXShop/copilot-setup"
gh copilot
EOT
  chmod 700 "$cmd"
  open -a Terminal "$cmd"
  echo "opened"
  ;;

open)
  app=$(texshop_app) || { echo "TeXShop was not found."; exit 1; }
  open -a "$app" "$2"
  ;;

*)
  echo "usage: setup.sh check-texshop | check-git | install | auth-status | login | create NAME private|public | copilot-status | copilot | open FILE"; exit 64
  ;;
esac
