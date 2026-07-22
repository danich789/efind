# efind

חיפוש קבצים מהיר ואינטראקטיבי — אלטרנטיבה ל-Everything, מבוסס על `fd` + `fzf`.

יש שני קבצי סקריפט בריפו:
- **`efind.sh`** — ל-Termux (Android)
- **`efind-linux.sh`** — לאובונטו / דביאן ולינוקסים דומים

## התקנה ב-Termux (פקודה אחת)

```bash
curl -fsSL https://raw.githubusercontent.com/danich789/efind/main/install.sh | bash
```

לאחר מכן:

```bash
source ~/.bashrc
termux-setup-storage
```

### התקנה ידנית ב-Termux

```bash
pkg update
pkg install fd fzf termux-api coreutils -y

mkdir -p ~/bin
curl -fsSL https://raw.githubusercontent.com/danich789/efind/main/efind.sh -o ~/bin/efind
chmod +x ~/bin/efind

echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
echo "alias fd='efind'" >> ~/.bashrc
source ~/.bashrc

termux-setup-storage
```

## התקנה באובונטו / דביאן

```bash
sudo apt update
sudo apt install fd-find fzf xdg-utils xclip -y

mkdir -p ~/bin
curl -fsSL https://raw.githubusercontent.com/danich789/efind/main/efind-linux.sh -o ~/bin/efind
chmod +x ~/bin/efind

echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
echo "alias fd='efind'" >> ~/.bashrc
source ~/.bashrc
```

הערה: באובונטו/דביאן החבילה `fd-find` מתקינה בינארי בשם `fdfind` (ולא `fd`) בגלל התנגשות שם עם חבילה אחרת — הסקריפט מזהה את זה אוטומטית.

## שימוש (זהה בשתי הפלטפורמות)

```bash
fd                    # חיפוש אינטראקטיבי בכל האחסון
fd report             # מסנן שמתחיל עם "report"
fd -e pdf             # רק קבצי PDF
fd -o report          # מוצא ופותח מיד, בלי תפריט
fd -p ~/Documents -e docx
fd -h                 # עזרה
```

לאחר בחירת קובץ בתפריט (Enter) ניתן:
1. לפתוח את הקובץ (Termux: `termux-open` | Linux: `xdg-open`)
2. להעתיק את הנתיב ללוח (Termux: `termux-clipboard-set` | Linux: `xclip`/`wl-copy`)
3. להעתיק את הקובץ לתיקיית ההורדות
4. לבטל

## דרישות

**Termux:**
- `fd`, `fzf`
- `termux-api` (חבילה) + אפליקציית **Termux:API** מ-Play Store / F-Droid
- `termux-setup-storage` להרשאת גישה לאחסון

**אובונטו/דביאן:**
- `fd-find`, `fzf`
- `xdg-utils` (לפתיחת קבצים)
- `xclip` (X11) או `wl-clipboard` (Wayland) להעתקה ללוח

## רישיון

MIT

