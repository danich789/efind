#!/data/data/com.termux/files/usr/bin/bash
# efind - ל ריהמ םיצבק שופיח-Termux (ל הביטנרטלא-Everything)
# לע ססובמ fd + fzf

set -euo pipefail

SEARCH_PATH="${SEARCH_PATH:-$HOME/storage/shared}"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; CYAN='\033[0;36m'; NC='\033[0m'

open_file() {
  local target="$1"
  if ! command -v termux-open >/dev/null 2>&1; then
    echo -e "${RED}הפקודה termux-open לא מותקנת.${NC}"
    echo -e "${YELLOW}הרץ: pkg install termux-api${NC}"
    echo -e "${YELLOW}וגם התקן את אפליקציית Termux:API מ-Play Store / F-Droid.${NC}"
    return 1
  fi
  if termux-open "$target"; then
    echo -e "${GREEN}נפתח.${NC}"
    return 0
  else
    local rc=$?
    echo -e "${RED}הפתיחה נכשלה (קוד שגיאה: $rc).${NC}"
    echo -e "${YELLOW}ודא ש-Termux:API מותקנת ושניתנו לה הרשאות, ושהקובץ לא פגום.${NC}"
    return 1
  fi
}

usage() {
  echo -e "${CYAN}שומיש:${NC} efind [שופיחל חנומ] [-p ביתנ] [-e תמויס] [-o]"
  echo "  -p   שופיחל ביתנ (לדחמ תרירב: $SEARCH_PATH)"
  echo "  -e   ץבוק תמויס (לשמל: pdf, jpg, mp4)"
  echo "  -o   תורישי רחבנש ץבוקה תא חתפ (טירפת ילב)"
  echo "  -h   הרזע"
  echo
  echo "תואמגוד:"
  echo "  efind report              # םע ליחתמה יביטקארטניא שופיח 'report'"
  echo "  efind -e pdf              # יצבק קר PDF"
  echo "  efind -o report           # דימ חתופו אצומ"
  echo "  efind -p ~/storage/shared/DCIM -e jpg"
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
    \?) echo -e "${RED}תרכומ אל היצפוא: -$OPTARG${NC}"; usage ;;
  esac
done
shift $((OPTIND-1))
QUERY="${1:-}"

command -v fd >/dev/null 2>&1 || { echo -e "${RED}fd ןקתומ אל. ץרה: pkg install fd${NC}"; exit 1; }
command -v fzf >/dev/null 2>&1 || { echo -e "${RED}fzf ןקתומ אל. ץרה: pkg install fzf${NC}"; exit 1; }

if [ ! -d "$SEARCH_PATH" ]; then
  echo -e "${RED}ביתנה $SEARCH_PATH שיגנ אל.${NC}"
  echo -e "${YELLOW}םדוק ץרה: termux-setup-storage${NC}"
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
    echo -e "\033[0;36mביתנ:\033[0m $f"
    echo -e "\033[0;33mלדוג:\033[0m $fsize"
    echo -e "\033[0;32mהנוש:\033[0m $fdate"
    echo "---"
    if command -v bat >/dev/null 2>&1; then
      bat --color=always --line-range=:80 "$f" 2>/dev/null || echo "(המידקמ הגוצת ןיא)"
    else
      head -c 2000 "$f" 2>/dev/null || echo "(יראניב ץבוק)"
    fi
  fi
'

SELECTED=$(fd "${FD_ARGS[@]}" . "$SEARCH_PATH" | fzf \
  --ansi \
  --query="$QUERY" \
  --height=100% \
  --layout=reverse \
  --border \
  --prompt="🔍 שופיח > " \
  --header="Enter=הריחב | Esc=האיצי" \
  --preview="$PREVIEW_CMD" \
  --preview-window=right:50%:wrap)

if [ -z "${SELECTED:-}" ]; then
  echo -e "${YELLOW}ץבוק רחבנ אל.${NC}"
  exit 0
fi

echo -e "\n${GREEN}רחבנ:${NC} $SELECTED"

if [ "$OPEN_DIRECT" -eq 1 ]; then
  open_file "$SELECTED"
  exit 0
fi

echo "תושעל המ?"
echo "  1) ץבוק חתפ"
echo "  2) חולל ביתנ קתעה"
echo "  3) ל ץבוק קתעה-Download"
echo "  4) לטב"
read -rp "הריחב [1-4]: " ACTION

case "$ACTION" in
  1)
    open_file "$SELECTED"
    ;;
  2)
    if command -v termux-clipboard-set >/dev/null 2>&1; then
      echo -n "$SELECTED" | termux-clipboard-set
      echo -e "${GREEN}חולל קתעוה ביתנה.${NC}"
    else
      echo -e "${RED}termux-api ןקתומ אל. ץרה: pkg install termux-api${NC}"
    fi
    ;;
  3)
    DEST="$HOME/storage/shared/Download/$(basename "$SELECTED")"
    cp "$SELECTED" "$DEST" && echo -e "${GREEN}לא קתעוה: $DEST${NC}"
    ;;
  *)
    echo -e "${YELLOW}לטוב.${NC}"
    ;;
esac
