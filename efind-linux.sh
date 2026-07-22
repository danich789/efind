#!/bin/bash
# efind (Linux/Ubuntu) - חיפוש קבצים מהיר עם fd + fzf

set -euo pipefail

SEARCH_PATH="${SEARCH_PATH:-$HOME}"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; CYAN='\033[0;36m'; NC='\033[0m'

# באובונטו/דביאן הפקג' fd-find מתקין בינארי בשם fdfind (לא fd)
FD_BIN=""
if command -v fd >/dev/null 2>&1; then
  FD_BIN="fd"
elif command -v fdfind >/dev/null 2>&1; then
  FD_BIN="fdfind"
fi

open_file() {
  local target="$1"
  if command -v xdg-open >/dev/null 2>&1; then
    if xdg-open "$target" >/dev/null 2>&1; then
      echo -e "${GREEN}נפתח.${NC}"
      return 0
    fi
  elif command -v gio >/dev/null 2>&1; then
    if gio open "$target" >/dev/null 2>&1; then
      echo -e "${GREEN}נפתח.${NC}"
      return 0
    fi
  fi
  echo -e "${RED}הפתיחה נכשלה.${NC}"
  echo -e "${YELLOW}ודא ש-xdg-open מותקן (apt install xdg-utils) ושיש אפליקציה מתאימה לסוג הקובץ.${NC}"
  return 1
}

copy_to_clipboard() {
  local text="$1"
  if command -v xclip >/dev/null 2>&1; then
    echo -n "$text" | xclip -selection clipboard
    echo -e "${GREEN}הנתיב הועתק ללוח.${NC}"
  elif command -v wl-copy >/dev/null 2>&1; then
    echo -n "$text" | wl-copy
    echo -e "${GREEN}הנתיב הועתק ללוח.${NC}"
  else
    echo -e "${RED}לא נמצא כלי העתקה ללוח.${NC}"
    echo -e "${YELLOW}הרץ: apt install xclip (X11) או wl-clipboard (Wayland)${NC}"
  fi
}

usage() {
  echo -e "${CYAN}שימוש:${NC} efind [מונח לחיפוש] [-p נתיב] [-e סיומת] [-o]"
  echo "  -p   נתיב לחיפוש (ברירת מחדל: $SEARCH_PATH)"
  echo "  -e   סיומת קובץ (למשל: pdf, jpg, mp4)"
  echo "  -o   פתח את הקובץ שנבחר ישירות (בלי תפריט)"
  echo "  -h   עזרה"
  echo
  echo "דוגמאות:"
  echo "  efind report              # חיפוש אינטראקטיבי שמתחיל עם 'report'"
  echo "  efind -e pdf              # רק קבצי PDF"
  echo "  efind -o report           # מוצא ופותח מיד"
  echo "  efind -p ~/Documents -e docx"
  exit 0
}

QUERY=""
EXT=""
OPEN_DIRECT=0

while getopts ":p:e:oh" opt; do
  case $opt in
    p) SEARCH_PATH="$OPTARG" ;;
    e) EXT="$OPTARG" ;;
    o) OPEN_DIRECT=1 ;;
    h) usage ;;
    \?) echo -e "${RED}אופציה לא מוכרת: -$OPTARG${NC}"; usage ;;
  esac
done
shift $((OPTIND-1))
QUERY="${1:-}"

if [ -z "$FD_BIN" ]; then
  echo -e "${RED}fd לא מותקן.${NC}"
  echo -e "${YELLOW}הרץ: sudo apt install fd-find   (הפקודה תיקרא fdfind)${NC}"
  exit 1
fi
command -v fzf >/dev/null 2>&1 || { echo -e "${RED}fzf לא מותקן. הרץ: sudo apt install fzf${NC}"; exit 1; }

if [ ! -d "$SEARCH_PATH" ]; then
  echo -e "${RED}הנתיב $SEARCH_PATH לא נגיש.${NC}"
  exit 1
fi

FD_ARGS=(--type f --type d --hidden --follow --color=always)
[ -n "$EXT" ] && FD_ARGS+=(--extension "$EXT")

PREVIEW_CMD='
  f={};
  if [ -d "$f" ]; then
    ls -la --color=always "$f" 2>/dev/null | head -100
  else
    fsize=$(stat -c%s "$f" 2>/dev/null | numfmt --to=iec 2>/dev/null)
    fdate=$(stat -c%y "$f" 2>/dev/null | cut -d. -f1)
    echo -e "\033[0;36mנתיב:\033[0m $f"
    echo -e "\033[0;33mגודל:\033[0m $fsize"
    echo -e "\033[0;32mשונה:\033[0m $fdate"
    echo "---"
    if command -v bat >/dev/null 2>&1; then
      bat --color=always --line-range=:80 "$f" 2>/dev/null || echo "(אין תצוגה מקדימה)"
    else
      head -c 2000 "$f" 2>/dev/null || echo "(קובץ בינארי)"
    fi
  fi
'

SELECTED=$("$FD_BIN" "${FD_ARGS[@]}" . "$SEARCH_PATH" | fzf \
  --ansi \
  --query="$QUERY" \
  --height=100% \
  --layout=reverse \
  --border \
  --prompt="🔍 חיפוש > " \
  --header="Enter=בחירה | Esc=יציאה" \
  --preview="$PREVIEW_CMD" \
  --preview-window=right:50%:wrap)

if [ -z "${SELECTED:-}" ]; then
  echo -e "${YELLOW}לא נבחר קובץ.${NC}"
  exit 0
fi

echo -e "\n${GREEN}נבחר:${NC} $SELECTED"

if [ "$OPEN_DIRECT" -eq 1 ]; then
  open_file "$SELECTED"
  exit 0
fi

echo "מה לעשות?"
echo "  1) פתח קובץ"
echo "  2) העתק נתיב ללוח"
echo "  3) העתק קובץ ל-Downloads"
echo "  4) בטל"
read -rp "בחירה [1-4]: " ACTION

case "$ACTION" in
  1)
    open_file "$SELECTED"
    ;;
  2)
    copy_to_clipboard "$SELECTED"
    ;;
  3)
    DEST="$HOME/Downloads/$(basename "$SELECTED")"
    mkdir -p "$HOME/Downloads"
    cp "$SELECTED" "$DEST" && echo -e "${GREEN}הועתק אל: $DEST${NC}"
    ;;
  *)
    echo -e "${YELLOW}בוטל.${NC}"
    ;;
esac
