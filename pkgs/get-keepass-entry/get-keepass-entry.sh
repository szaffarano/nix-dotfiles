#!/usr/bin/env bash

set -euo pipefail

if [ $# -eq 2 ]; then
	username=$1
	url=$2
	printf "url=%s\nusername=%s\n" "$url" "$username" |
		git-credential-keepassxc --unlock 0 get |
		sed -n 's/^password=//p'
else
	exit 1
fi
