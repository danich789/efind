#!/data/data/com.termux/files/usr/bin/bash
# install.sh - התקנה אוטומטית של efind ל-Termux
set -euo pipefail

RAW_URL="https://raw.githubusercontent.com/danich789/efind/main/efind.sh"

GREEN='\033[0;32m'; YELLOW='\033[0;33m'; RED='\033[0;31m'; NC='\033[0m'

echo -e "${YELLOW}מתקין חבילות נדרשות...${NC}"
pkg update -y
pkg install -y fd fzf termux-api coreutils

echo -e "${YELLOW}מוריד את efind...${NC}"
mkdir -p "$HOME/bin"
curl -fsSL "$RAW_URL" -o "$HOME/bin/efind"
chmod +x "$HOME/bin/efind"

# הוספה ל-PATH אם עוד לא קיים
SHELL_RC="$HOME/.bashrc"
[ -n "${ZSH_VERSION:-}" ] && SHELL_RC="$HOME/.zshrc"

touch "$SHELL_RC"

if ! grep -q 'HOME/bin' "$SHELL_RC" 2>/dev/null; then
  echo 'export PATH="$HOME/bin:$PATH"' >> "$SHELL_RC"
fi

if ! grep -q "alias fd=" "$SHELL_RC" 2>/dev/null; then
  echo "alias fd='efind'" >> "$SHELL_RC"
fi

echo -e "${GREEN}הותקן בהצלחה!${NC}"
echo -e "${YELLOW}הרץ: source $SHELL_RC${NC}"
echo -e "${YELLOW}ואז ודא גישה לאחסון: termux-setup-storage${NC}"
echo -e "${GREEN}שימוש: fd \"שם קובץ\"${NC}"
