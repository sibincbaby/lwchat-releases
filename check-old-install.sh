#!/bin/sh
# Read-only check for an old Node-based lwchat (npm package) and its skill links. It changes nothing.
#   sh check-old-install.sh        prints findings, then a final line: OLD_NODE_LWCHAT=yes|no
# Exit code is always 0. Removal steps are in AGENTS.md ("Step 0").
home=${HOME:?}
found=no
say() { printf '%s\n' "$*"; }

say "== lwchat executables on PATH (first one wins) =="
oldifs=$IFS; IFS=:
for d in $PATH; do
    f="$d/lwchat"
    [ -x "$f" ] && [ ! -d "$f" ] || continue
    if [ "$(head -c 2 "$f" 2>/dev/null)" = "#!" ]; then
        say "NODE (script)  $f -> $(readlink "$f" 2>/dev/null || echo "$f")"
        found=yes
    else
        say "native         $f"
    fi
done
IFS=$oldifs

say ""
say "== npm global package =="
if command -v npm >/dev/null 2>&1; then
    if npm ls -g --depth=0 2>/dev/null | grep -q ' lwchat@'; then
        npm ls -g --depth=0 2>/dev/null | grep ' lwchat@'
        found=yes
    else
        say "none in the active npm (if you use nvm, mise or volta, repeat per Node version)"
    fi
else
    say "npm not installed"
fi

say ""
say "== AI tool skill links =="
for rel in .claude/skills .copilot/skills .codex/skills .gemini/antigravity/skills workspace/skills; do
    d="$home/$rel/lwchat"
    [ -e "$d" ] || [ -L "$d" ] || continue
    if [ -L "$d" ]; then
        say "WHOLE DIR IS A LINK  $d -> $(readlink "$d")  (old style; the new installer replaces it)"
        found=yes
        continue
    fi
    t=$(readlink "$d/SKILL.md" 2>/dev/null || true)
    case "$t" in
        "$home/.lwchat/skill/"*) say "ok (points at ~/.lwchat/skill)  $d/SKILL.md" ;;
        "") say "real file or missing link (not touched by the installer)  $d/SKILL.md" ;;
        *) say "POINTS ELSEWHERE  $d/SKILL.md -> $t  (old checkout; the new installer re-links it)"; found=yes ;;
    esac
done

say ""
say "== crontab lines mentioning lwchat =="
if command -v crontab >/dev/null 2>&1 && crontab -l 2>/dev/null | grep -q lwchat; then
    crontab -l 2>/dev/null | grep lwchat
    say "(check each line's path: lines that run node or an old path must be re-created with 'lwchat standup cron install' / 'lwchat release-audit cron install')"
else
    say "none"
fi

say ""
say "== data directory =="
[ -d "$home/.lwchat" ] && say "$home/.lwchat exists: KEEP it (same format, the new lwchat reads it)" || say "no ~/.lwchat (fresh machine)"

say ""
say "OLD_NODE_LWCHAT=$found"
