#!/bin/bash
set -euo pipefail

GREEN='\033[1;32m'
RED='\033[1;31m'
BOLD='\033[1m'
RESET='\033[0m'

ROWS=$(tput lines)
SPINNER_PID=""
TIME_FILE=".last-build-time"

spinner() {
    local frames='-\|/'
    local i=0 now elapsed el pct left info
    while true; do
        printf -v now '%(%s)T' -1
        elapsed=$((now - START))
        printf -v el '%02d:%02d' $((elapsed / 60)) $((elapsed % 60))

        if (( LAST > 0 )); then
            pct=$((elapsed * 100 / LAST))
            if (( pct > 99 )); then pct=99; fi
            left=$((LAST - elapsed))
            if (( left < 0 )); then left=0; fi
            printf -v info '%s | %d%% | ~%02d:%02d left' \
                "$el" "$pct" $((left / 60)) $((left % 60))
        else
            info="$el | first build, no estimate yet :("
        fi

        printf '\0337\033[%d;1H\033[2K%b%s :O ⏳ Building... %s%b\0338' \
            "$ROWS" "$BOLD" "${frames:i%4:1}" "$info" "$RESET"
        i=$((i + 1))
        sleep 0.15
    done
}

cleanup() {
    if [ -n "$SPINNER_PID" ]; then
        kill "$SPINNER_PID" 2>/dev/null || true
    fi
    printf '\0337\033[r\033[%d;1H\033[2K\0338' "$ROWS"
}

trap cleanup EXIT
trap 'printf "${RED}Build failed :( check build.log${RESET}\n"' ERR

cd "$(dirname "$0")"

case "${1:-}" in
	--quick)
		CLEAN_ARGS=(--binary)
		TIME_FILE=".last-build-time-quick"
		;;
	"")
		CLEAN_ARGS=()
		;;
	*)
		echo "Usage: ./build.sh [--quick]"
		exit 1
		;;
esac

LAST=0
if [ -f "$TIME_FILE" ]; then
    LAST=$(cat "$TIME_FILE")
fi

sudo -v

START=$(date +%s)
printf '\n\0337\033[1;%dr\0338\033[1A' "$((ROWS - 1))"
spinner &
SPINNER_PID=$!

sudo lb clean "${CLEAN_ARGS[@]}"
lb config
sudo lb build 2>&1 | tee build.log

cleanup
trap - EXIT

TOTAL=$(( $(date +%s) - START ))
echo "$TOTAL" > "$TIME_FILE"
printf "${GREEN}✓ Done building :D:D:D:D in %02d:%02d | ISO: kova-amd64.hybrid.iso${RESET}\n" \
    $((TOTAL / 60)) $((TOTAL % 60))
