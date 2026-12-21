#!/bin/bash
# semRTI.command — double-click it in the Finder to open the semRTI menu in
# Terminal (macOS). It finds its own folder, so the semRTI folder can live
# anywhere, and runs 01-pipeline/semRTI.py with the python3 of your shell —
# the same as typing: python3 01-pipeline/semRTI.py
# From a terminal (macOS or Linux) you can also run it as: ./semRTI.command

cd "$(dirname "$0")" || exit 1

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 not found: install it first (see README, Requirements)."
  read -n 1 -s -r -p "Press any key to close this window."
  echo
  exit 1
fi

python3 01-pipeline/semRTI.py
status=$?

# Keep the window open, so a message or an error stays readable.
echo
read -n 1 -s -r -p "semRTI closed. Press any key to close this window."
echo
exit $status
