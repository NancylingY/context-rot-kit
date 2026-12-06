#!/usr/bin/env bash
# context-rot-kit installer (macOS / Linux / Git Bash; Bash 3.2+ compatible)
#
# Usage:
#   ./install.sh --target all --dry-run
#   ./install.sh --target all
#   ./install.sh --target dsh
#   ./install.sh --target dsh --dsh-native        # installs to ~/.dsh/skills
#   ./install.sh --target trae,antigravity
#   ./install.sh --target project --project-root .
#   ./install.sh --target workbuddy               # writes dist/workbuddy/*.zip
#   ./install.sh --target codex --uninstall       # removes installed kit skills
#
# Targets: all | dsh | codex | trae | antigravity | workbuddy-cli | workbuddy | project
# Project mode writes:
#   <root>/.agents/skills      (DSH, Codex, Antigravity; Trae in some versions)
#   <root>/.trae/skills        (Trae)
#   <root>/.codebuddy/skills   (WorkBuddy Code CLI / CodeBuddy)
#
# Use --force to overwrite already installed skills.
# --- end usage ---

set -euo pipefail

KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_ROOT="$KIT_ROOT/skills"
HOME_DIR="${HOME:-${USERPROFILE:-}}"

TARGETS=()
PROJECT_ROOT="$(pwd)"
DSH_NATIVE=0
UNINSTALL=0
DRY_RUN=0
FORCE=0

usage() {
    sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

while [ $# -gt 0 ]; do
    case "$1" in
        --target)
            [ $# -ge 2 ] || die "--target needs a value"
            [ -n "$2" ] || die "--target needs a non-empty value"
            IFS=',' read -r -a parts <<< "$2"
            [ ${#parts[@]} -gt 0 ] || die "--target needs a non-empty value"
            TARGETS+=("${parts[@]}")
            shift 2
            ;;
        --target=*)
            val="${1#*=}"
            [ -n "$val" ] || die "--target needs a non-empty value"
            IFS=',' read -r -a parts <<< "$val"
            [ ${#parts[@]} -gt 0 ] || die "--target needs a non-empty value"
            TARGETS+=("${parts[@]}")
            shift
            ;;
        --project-root)
            [ $# -ge 2 ] || die "--project-root needs a value"
            PROJECT_ROOT="$2"
            shift 2
            ;;
        --project-root=*)
            PROJECT_ROOT="${1#*=}"
            shift
            ;;
        --dsh-native) DSH_NATIVE=1; shift ;;
        --uninstall)  UNINSTALL=1; shift ;;
        --dry-run)    DRY_RUN=1; shift ;;
        --force)      FORCE=1; shift ;;
        -h|--help)    usage; exit 0 ;;
        *) die "unknown argument: $1 (use --help)" ;;
    esac
done

[ ${#TARGETS[@]} -gt 0 ] || TARGETS=('all')
[ -n "$HOME_DIR" ] || die "cannot determine user home directory (HOME/USERPROFILE empty)"
[ -d "$SKILLS_ROOT" ] || die "skills/ not found under $KIT_ROOT"

skill_dirs() { find "$SKILLS_ROOT" -mindepth 1 -maxdepth 1 -type d | sort; }

validate_skills() {
    local count=0
    local dir name fm declared
    while IFS= read -r dir; do
        name="$(basename "$dir")"
        [ -f "$dir/SKILL.md" ] || die "missing SKILL.md: $dir"
        fm="$(awk '
            NR==1 { if ($0 !~ /^---\r?$/) exit 2; in_fm=1; next }
            in_fm && /^---\r?$/ { found=1; exit 0 }
            in_fm { sub(/\r$/, ""); print }
            END { if (!found) exit 3 }
        ' "$dir/SKILL.md")" || die "invalid or unterminated YAML frontmatter: $dir/SKILL.md"

        printf '%s\n' "$fm" | grep -Eq '^name:[[:space:]]*[^[:space:]]' || die "missing name frontmatter: $dir/SKILL.md"
        printf '%s\n' "$fm" | grep -Eq '^description:[[:space:]]*[^[:space:]]' || die "missing description frontmatter: $dir/SKILL.md"

        declared="$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -n 1 | sed -e 's/[[:space:]]*$//' -e 's/^["'\'']//' -e 's/["'\'']$//')"
        [ "$declared" = "$name" ] || die "frontmatter name '$declared' does not match folder '$name'"
        count=$((count + 1))
    done < <(skill_dirs)
    [ "$count" -gt 0 ] || die "no skills found under $SKILLS_ROOT"
    printf 'source: %s skill(s) under %s\n' "$count" "$SKILLS_ROOT"
}

validate_target() {
    case "$1" in
        all|dsh|codex|trae|antigravity|workbuddy-cli|workbuddy|project) return 0 ;;
        *) die "unknown target: $1" ;;
    esac
}

target_dir() {
    case "$1" in
        dsh)
            if [ "$DSH_NATIVE" -eq 1 ]; then
                printf '%s/.dsh/skills\n' "$HOME_DIR"
            else
                printf '%s/.agents/skills\n' "$HOME_DIR"
            fi
            ;;
        codex)         printf '%s/.agents/skills\n' "$HOME_DIR" ;;
        trae)          printf '%s/.trae/skills\n' "$HOME_DIR" ;;
        antigravity)   printf '%s/.gemini/config/skills\n' "$HOME_DIR" ;;
        workbuddy-cli) printf '%s/.codebuddy/skills\n' "$HOME_DIR" ;;
        *) die "unknown target: $1" ;;
    esac
}

install_to() {
    local dest="$1"
    local skill name target
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run] install skills -> %s\n' "$dest"
        return
    fi
    mkdir -p "$dest"
    while IFS= read -r skill; do
        name="$(basename "$skill")"
        target="$dest/$name"
        if [ -e "$target" ]; then
            if [ "$FORCE" -eq 0 ]; then
                printf 'warning: skip existing %s (use --force to overwrite)\n' "$target" >&2
                continue
            fi
            rm -rf "$target"
        fi
        cp -R "$skill" "$target"
        printf 'installed %s -> %s\n' "$name" "$target"
    done < <(skill_dirs)
}

uninstall_from() {
    local dest="$1"
    local labels="$2"
    local skill name target
    if [ "$dest" = "$HOME_DIR/.agents/skills" ] && { [ "$labels" = "dsh" ] || [ "$labels" = "codex" ]; }; then
        printf 'warning: %s is shared by both DSH and Codex; removing skills here affects both hosts.\n' "$dest" >&2
    fi
    while IFS= read -r skill; do
        name="$(basename "$skill")"
        target="$dest/$name"
        [ -e "$target" ] || continue
        if [ "$DRY_RUN" -eq 1 ]; then
            printf '[dry-run] remove %s\n' "$target"
            continue
        fi
        rm -rf "$target"
        printf 'removed %s <- %s\n' "$name" "$target"
    done < <(skill_dirs)
}

export_workbuddy_zips() {
    local out="$KIT_ROOT/dist/workbuddy"
    local skill name
    if [ "$UNINSTALL" -eq 1 ]; then
        while IFS= read -r skill; do
            name="$(basename "$skill")"
            if [ -f "$out/$name.zip" ]; then
                if [ "$DRY_RUN" -eq 1 ]; then
                    printf '[dry-run] remove %s\n' "$out/$name.zip"
                else
                    rm -f "$out/$name.zip"
                    printf 'removed %s\n' "$out/$name.zip"
                fi
            fi
        done < <(skill_dirs)
        return
    fi
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run] WorkBuddy zip(s) -> %s\n' "$out"
        return
    fi
    mkdir -p "$out"
    if command -v zip >/dev/null 2>&1; then
        while IFS= read -r skill; do
            name="$(basename "$skill")"
            rm -f "$out/$name.zip"
            (
                cd "$skill"
                find . -type f ! -name '.*' ! -path '*/.*' | sed 's|^\./||' | sort | zip -q -@ "$out/$name.zip"
            )
            printf 'zip -> %s\n' "$out/$name.zip"
        done < <(skill_dirs)
    elif command -v python3 >/dev/null 2>&1; then
        while IFS= read -r skill; do
            name="$(basename "$skill")"
            rm -f "$out/$name.zip"
            python3 - "$skill" "$out/$name.zip" <<'PY'
import os, sys, zipfile
src, dst = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(dst, "w", compression=zipfile.ZIP_DEFLATED) as zf:
    for root, dirs, files in os.walk(src):
        dirs[:] = sorted(d for d in dirs if not d.startswith("."))
        for fname in sorted(files):
            if fname.startswith("."):
                continue
            full = os.path.join(root, fname)
            rel = os.path.relpath(full, src).replace(os.sep, "/")
            zf.write(full, rel)
PY
            printf 'zip -> %s\n' "$out/$name.zip"
        done < <(skill_dirs)
    else
        die "neither 'zip' nor 'python3' found; cannot build WorkBuddy zips"
    fi
}

# --- validate inputs before touching disk ----------------------------------
for t in "${TARGETS[@]}"; do
    validate_target "$t"
done
validate_skills

EXPANDED=()
for t in "${TARGETS[@]}"; do
    if [ "$t" = "all" ]; then
        EXPANDED+=('dsh' 'codex' 'trae' 'antigravity' 'workbuddy-cli' 'workbuddy')
    else
        EXPANDED+=("$t")
    fi
done

# dedupe targets while preserving order (Bash 3.2 safe)
UNIQUE=()
for t in "${EXPANDED[@]}"; do
    seen=0
    if [ ${#UNIQUE[@]} -gt 0 ]; then
        for u in "${UNIQUE[@]}"; do
            [ "$u" = "$t" ] && { seen=1; break; }
        done
    fi
    [ "$seen" -eq 1 ] || UNIQUE+=("$t")
done
EXPANDED=("${UNIQUE[@]}")

HAS_PROJECT=0
HAS_WORKBUDDY=0
for t in "${EXPANDED[@]}"; do
    [ "$t" = "project" ] && HAS_PROJECT=1
    [ "$t" = "workbuddy" ] && HAS_WORKBUDDY=1
done

if [ "$HAS_PROJECT" -eq 1 ]; then
    [ -n "$PROJECT_ROOT" ] || die "--project-root cannot be empty when --target includes project"
    for pdir in "$PROJECT_ROOT/.agents/skills" "$PROJECT_ROOT/.trae/skills" "$PROJECT_ROOT/.codebuddy/skills"; do
        if [ "$UNINSTALL" -eq 1 ]; then
            uninstall_from "$pdir" "project"
        else
            install_to "$pdir"
        fi
    done
fi

# dedupe user-level targets by resolved directory & aggregate labels (Bash 3.2 safe)
SEEN_DIRS=()
SEEN_LABELS=()
for t in "${EXPANDED[@]}"; do
    case "$t" in
        project|workbuddy) continue ;;
    esac
    dir="$(target_dir "$t")"
    found=-1
    if [ ${#SEEN_DIRS[@]} -gt 0 ]; then
        for i in "${!SEEN_DIRS[@]}"; do
            if [ "${SEEN_DIRS[$i]}" = "$dir" ]; then
                found="$i"
                break
            fi
        done
    fi
    if [ "$found" -ge 0 ]; then
        SEEN_LABELS[$found]="${SEEN_LABELS[$found]}, $t"
    else
        SEEN_DIRS+=("$dir")
        SEEN_LABELS+=("$t")
    fi
done

if [ ${#SEEN_DIRS[@]} -gt 0 ]; then
    for i in "${!SEEN_DIRS[@]}"; do
        dir="${SEEN_DIRS[$i]}"
        labels="${SEEN_LABELS[$i]}"
        printf 'target: %s -> %s\n' "$labels" "$dir"
        if [ "$UNINSTALL" -eq 1 ]; then
            uninstall_from "$dir" "$labels"
        else
            install_to "$dir"
        fi
    done
fi

if [ "$HAS_WORKBUDDY" -eq 1 ]; then
    export_workbuddy_zips
fi

printf '\n'
if [ "$UNINSTALL" -eq 1 ]; then
    printf 'Done. Removed context-rot-kit skills from selected targets.\n'
else
    printf 'Done. Verify each host with HOSTS.md (paths and checks).\n'
fi
[ "$DRY_RUN" -eq 0 ] || printf 'Dry run only: no files were written or removed.\n'
