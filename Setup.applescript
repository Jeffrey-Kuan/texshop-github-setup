-- TeXShop GitHub Setup
--
-- The windows of the setup. The work is done by setup.sh, which is inside
-- the app (Contents/Resources); each step below runs one of its commands.
-- The settings (template repository, sign-up page) are in config.sh.

property appTitle : "TeXShop GitHub Setup"

on sh(command)
	-- Runs one command of setup.sh. Returns {exit code, what it printed}.
	set script_path to POSIX path of (path to resource "setup.sh")
	try
		set out to do shell script "/bin/bash " & quoted form of script_path & " " & command
		return {0, out}
	on error msg number n
		return {n, msg}
	end try
end sh

on setting(key)
	set config_path to POSIX path of (path to resource "config.sh")
	return do shell script ". " & quoted form of config_path & "; printf '%s' \"$" & key & "\""
end setting

on stopSetup(msg)
	display dialog msg with title appTitle buttons {"Close"} default button "Close" with icon stop
	error number -128
end stopSetup

on run
	-- 1. What this is.
	display dialog "This sets up TeXShop so that the Typeset button builds your Ximera pages on GitHub and shows you the tagged PDF. You do not need TeX installed on this Mac." & return & return & "It will:" & return & "  1. add a typesetting engine and five Macros menu items to TeXShop," & return & "  2. sign this Mac in to GitHub (or help you make an account)," & return & "  3. make your own copy of the Ximera sandbox on GitHub, and open its first page in TeXShop," & return & "  4. optionally set up GitHub Copilot, which can explain LaTeX errors." & return & return & "Nothing else on this Mac is changed, and your GitHub password is typed only on GitHub's own page." & return & return & "To help improve this tool, the engine sends anonymous statistics after each compile: whether it worked, how long it took, and the type of any error. Never your files, their names or their text, or your name. Once a day it also looks for news about this tool, shown as a notification. To switch either off, see GitHub-PDF-reports.conf in ~/Library/TeXShop." with title appTitle buttons {"Quit", "Continue"} default button "Continue" cancel button "Quit"

	-- 2. TeXShop.
	set r to sh("check-texshop")
	if item 2 of r is "missing" then
		display dialog "TeXShop is not installed on this Mac. Download it (it is free), move it to the Applications folder, then open this setup again." with title appTitle buttons {"Quit", "Open the TeXShop page"} default button 2 cancel button "Quit"
		open location "https://pages.uoregon.edu/koch/texshop/obtaining.html"
		return
	else if item 2 of r is "never-opened" then
		display dialog "TeXShop has not been opened on this Mac yet. Open it once now (it makes its settings folder), then quit it and press Continue." with title appTitle buttons {"Quit", "Continue"} default button "Continue" cancel button "Quit"
		if item 2 of sh("check-texshop") is not "ok" then stopSetup("TeXShop's settings folder is still missing. Open TeXShop once, quit it, and run this setup again.")
	end if

	-- 3. git, which comes with Apple's command line tools.
	if item 1 of sh("check-git") is not 0 then
		do shell script "xcode-select --install >/dev/null 2>&1 || true"
		display dialog "One thing is missing: Apple's command line developer tools, which contain the program (git) that sends files to GitHub." & return & return & "A window from Apple has opened that offers to install them. Choose Install there and wait until it has finished (several minutes), then press Continue." with title appTitle buttons {"Quit", "Continue"} default button "Continue" cancel button "Quit"
		if item 1 of sh("check-git") is not 0 then stopSetup("Apple's command line tools are not installed yet. When their installation has finished, open this setup again.")
	end if

	-- 4. The engine, the helper scripts and the menu items.
	repeat
		set r to sh("install")
		if item 1 of r is 0 then exit repeat
		if item 2 of r contains "still open" then
			display dialog "TeXShop is open. Quit TeXShop (save your work first), then press Continue." with title appTitle buttons {"Quit", "Continue"} default button "Continue" cancel button "Quit"
		else
			stopSetup(item 2 of r)
		end if
	end repeat

	-- 5. GitHub.
	set r to sh("auth-status")
	if item 1 of r is not 0 then
		set answer to button returned of (display dialog "Now GitHub. Do you have a GitHub account?" with title appTitle buttons {"Quit", "I need an account", "I have an account"} default button 3 cancel button "Quit")
		if answer is "I need an account" then
			open location "https://github.com/signup"
			display dialog "GitHub's sign-up page has opened in your browser. Make the account there (it is free), confirm your email address, then come back and press Continue." with title appTitle buttons {"Quit", "Continue"} default button "Continue" cancel button "Quit"
		end if
		repeat
			sh("login")
			display dialog "A Terminal window has opened. It shows a code and waits for you to press Return; your browser then opens a GitHub page where you sign in and type the code." & return & return & "When the Terminal window says \"Signed in\", press Continue." with title appTitle buttons {"Quit", "Try again", "Continue"} default button "Continue" cancel button "Quit"
			if button returned of result is "Continue" then
				set r to sh("auth-status")
				if item 1 of r is 0 then exit repeat
				display dialog "This Mac is not signed in to GitHub yet. Press OK to try once more." with title appTitle buttons {"Quit", "OK"} default button "OK" cancel button "Quit"
			end if
		end repeat
	end if
	set login to item 2 of r

	-- 6. The person's own copy of the sandbox. Someone running this setup
	-- again, to update it, already has one and can finish here.
	set answer to button returned of (display dialog "Signed in to GitHub as " & login & "." & return & return & "Next, this makes your own copy of the Ximera sandbox on GitHub." & return & return & "If you ran this setup before and already have your repository, choose \"I already have one\": the update is then complete." with title appTitle buttons {"I already have one", "Make a new repository"} default button "Make a new repository")
	set haveRepo to (answer is "I already have one")
	if not haveRepo then
		set vis to button returned of (display dialog "Your copy of the Ximera sandbox can be:" & return & return & "Public, with a website. Anyone can see the files, and the pages are published at " & login & ".github.io." & return & return & "Private, without a website. Only you, and people you invite, can see it. You still get the PDFs. (GitHub publishes websites from private repositories only on paid accounts.)" with title appTitle buttons {"Quit", "Private", "Public"} default button "Public" cancel button "Quit")
		if vis is "Public" then
			set visArg to "public"
		else
			set visArg to "private"
		end if
		set paper to "my-ximera-course"
		repeat
			set paper to text returned of (display dialog "A name for your repository (letters, digits and hyphens, no spaces)." default answer paper with title appTitle buttons {"Quit", "Create"} default button "Create" cancel button "Quit")
			set r to sh("create " & quoted form of paper & " " & visArg)
			if item 1 of r is 0 then exit repeat
			display dialog item 2 of r with title appTitle buttons {"Quit", "Choose another name"} default button 2 cancel button "Quit" with icon caution
		end repeat
		set mainTex to item 2 of r
		if visArg is "public" then
			set siteLine to return & return & "Your website will be at https://" & login & ".github.io/" & paper & "/ a few minutes after each Typeset."
		else
			set siteLine to ""
		end if
	end if

	-- 6b. Copilot, for the menu item that explains a failed compile. Optional.
	if item 1 of sh("copilot-status") is not 0 then
		set answer to button returned of (display dialog "Optional: GitHub Copilot." & return & return & "The menu item \"Ask Copilot about failed compile\" sends LaTeX's error messages and your .tex file to GitHub Copilot, an AI assistant, and shows its explanation. A free GitHub account includes a limited monthly allowance; nothing is charged." & return & return & "Set it up now? You can also do it later by running this setup again." with title appTitle buttons {"Not now", "Set up Copilot"} default button 2)
		if answer is "Set up Copilot" then
			sh("copilot")
			display dialog "A Terminal window has opened with the steps: let it install, type /login and follow GitHub's page, then type /exit." & return & return & "When you are done there, press Continue." with title appTitle buttons {"Continue"} default button 1
		end if
	end if

	-- 7. News about updates: only if the person wants it.
	set signup to setting("SIGNUP_URL")
	if signup is not "" then
		set who to setting("MAINTAINER")
		set answer to button returned of (display dialog "Would you like to hear by email when this setup is updated?" & return & return & "If you say yes, a page opens where you can type your email address. It goes to " & who & " and is used only for news about this setup. Nothing is sent unless you fill in that page." with title appTitle buttons {"No, thanks", "Yes, open the page"} default button 1)
		if answer is "Yes, open the page" then open location signup
	end if

	-- 8. Done.
	if haveRepo then
		display dialog "Everything is up to date." & return & return & "Open your documents in TeXShop as before and press Typeset. TeXShop's Macros menu has the five items: \"Open PDF\", \"Show changes since last good compile\", \"Open last good version\", \"Cancel GitHub compile\" and \"Ask Copilot about failed compile\"." with title appTitle buttons {"Done"} default button 1
		return
	end if
	display dialog "Everything is set up." & return & return & "Your first page is " & mainTex & return & return & "It opens in TeXShop now. Press Typeset: the build takes several minutes, and the PDF opens when it is ready." & siteLine & return & return & "In TeXShop's Macros menu there are five new items: \"Open PDF\", \"Show changes since last good compile\", \"Open last good version\", \"Cancel GitHub compile\" and \"Ask Copilot about failed compile\"." with title appTitle buttons {"Open my first page"} default button 1
	sh("open " & quoted form of mainTex)
end run
