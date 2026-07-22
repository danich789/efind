# efind

חיפוש קבצים מהיר ואינטראקטיבי ל-Termux (Android) — אלטרנטיבה ל-Everything, מבוסס על `fd` + `fzf`.

## התקנה (פקודה אחת)

```bash
curl -fsSL https://raw.githubusercontent.com/danich789/efind/97b7ab4ec12c46eb360e0d64e580bd51715091d7/install.sh | bash
```
https://github.com/danich789/efind/blob/main/efind.sh
https://github.com/danich789/efind/blob/main/install.sh
לאחר מכן:

```bash
source ~/.bashrc
termux-setup-storage
```

## התקנה ידנית

```bash
pkg update
pkg install fd fzf termux-api coreutils -y

mkdir -p ~/bin
curl -fsSL https://raw.githubusercontent.com/danich789/efind/refs/heads/main/efind.sh -o ~/bin/efind
chmod +x ~/bin/efind

echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
echo "alias fd='efind'" >> ~/.bashrc
source ~/.bashrc

termux-setup-storage
```

## שימוש

```bash
fd                    # חיפוש אינטראקטיבי בכל האחסון
fd report             # מסנן שמתחיל עם "report"
fd -e pdf             # רק קבצי PDF
fd -o report          # מוצא ופותח מיד, בלי תפריט
fd -p ~/storage/shared/DCIM -e jpg
fd -h                 # עזרה
```

לאחר בחירת קובץ בתפריט (Enter) ניתן:
1. לפתוח את הקובץ (דרך termux-open, פותח באפליקציית ברירת המחדל של אנדרואיד)
2. להעתיק את הנתיב ללוח
3. להעתיק את הקובץ ל-Download
4. לבטל

## דרישות

- `fd` ו-`fzf` (חיפוש)
- `termux-api` (חבילת הטרמינל) + אפליקציית **Termux:API** מותקנת מ-Play Store / F-Droid (נדרש לפתיחת קבצים ולוח העתקה)
- הרשאת גישה לאחסון: `termux-setup-storage`

## רישיון

MIT
