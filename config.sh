# Settings for the setup app. build.sh copies this file into the app.

# The public template repository that each person's own repository is
# copied from.
TEMPLATE_REPO="Jeffrey-Kuan/ximera-sandbox"

# The file of the new repository that is opened in TeXShop at the end.
FIRST_FILE="src/first-steps/main.tex"

# The page where people can leave an email address for news about updates.
# Leave empty to skip that question.
SIGNUP_URL=""

# Anonymous usage reports (see payload/github-pdf-report for what is sent).
# REPORT_URL: the address the reports are sent to, for a Google Form the
# form's address with "viewform" replaced by "formResponse".
# REPORT_FIELD: the name of the form's one question, such as entry.123456789.
# Leave REPORT_URL empty and nothing is sent.
REPORT_URL="https://docs.google.com/forms/d/e/1FAIpQLSczZli-XLlI79uWhIKUse7v6RM1WtfmH0Qb1ImtKECjAkNEfA/formResponse"
REPORT_FIELD="entry.1385234967"

# News about this tool: a public file that the engine reads once a day and
# shows as a Mac notification (payload/github-pdf-news). Empty: no news.
NEWS_URL="https://raw.githubusercontent.com/Jeffrey-Kuan/tsb-github-news/main/news.json"

# Known problems (bugs in LaTeX itself, with what to do): a public list that
# the engine and the Copilot question use when a compile fails
# (payload/github-pdf-known). Empty: not used.
KNOWN_ISSUES_URL="https://raw.githubusercontent.com/Jeffrey-Kuan/ximera-sandbox/main/known-issues.json"

# Who the email address goes to (shown in the question).
MAINTAINER="Jeffrey Kuan"

APP_NAME="TeXShop GitHub Setup"
APP_VERSION="0.2"
BUNDLE_ID="io.github.jeffrey-kuan.texshop-github-setup"
