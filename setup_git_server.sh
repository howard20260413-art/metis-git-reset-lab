#!/bin/bash
set -e
REPO=/srv/git/team-app.git
LOCAL=/home/student/team-app
git config --system user.name "New Member"
git config --system user.email "member@metis.local"
git init --bare --initial-branch=main "$REPO"
git --git-dir="$REPO" config receive.autogc false
git --git-dir="$REPO" config receive.denyNonFastForwards true
git --git-dir="$REPO" config receive.denyDeletes true

# 伺服器上原本就有的內容（已推送）
TMP=$(mktemp -d); cd "$TMP"
git init -q --initial-branch=main
c() { git add -A; GIT_AUTHOR_NAME=lead GIT_AUTHOR_EMAIL=lead@team.local GIT_COMMITTER_NAME=lead GIT_COMMITTER_EMAIL=lead@team.local git commit -qm "$1"; }
mkdir src docs
printf '# team-report\n\n專題報告產生器。\n\n- src/main.py：程式進入點\n- docs/：說明文件\n' > README.md
printf 'print("team-report")\n' > src/main.py
c "init: 建立專題骨架"
printf 'def load(path):\n    return open(path).read().splitlines()\n' > src/loader.py
c "feat: 讀取資料"
git push -q "$REPO" main
cd /; rm -rf "$TMP"

# 學生電腦上的專案：三個還沒 push 的 commit，之後被 reset --hard 掉
git clone -q "$REPO" "$LOCAL"
cd "$LOCAL"
printf 'def clean(rows):\n    return [r.strip() for r in rows if r.strip()]\n' > src/clean.py
git add -A; git commit -qm "feat: add data cleaning"
printf 'def report(rows):\n    return "共 %%d 筆資料" %% len(rows)\n' > src/report.py
git add -A; git commit -qm "feat: add report generator"
mkdir -p docs; printf '# 成果摘要\n\n已完成資料清理與報告產生器。\n' > docs/summary.md
git add -A; git commit -qm "docs: finish summary"
git reset -q --hard HEAD~3
git remote set-url origin http://www.git.local:8080/team-app.git
git config gc.auto 0
git config gc.reflogExpire never
git config gc.reflogExpireUnreachable never
chown -R student:student "$LOCAL"
chown -R gitweb:gitweb "$REPO"
