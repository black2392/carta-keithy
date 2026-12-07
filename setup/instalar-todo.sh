#!/usr/bin/env bash
# Instala las skills y CLIs de los 5 "departamentos" (Construir, Diseñar, Crecer, Crear, Operar).
# Es idempotente: se puede correr varias veces. Un paso que falla no detiene a los demás.
# Uso: bash setup/instalar-todo.sh
set -u

SKILLS="$HOME/.claude/skills"
VENDOR="$HOME/.claude/vendor"
mkdir -p "$SKILLS" "$VENDOR"
OK=(); FAIL=()
paso() { local nombre="$1"; shift; if "$@" >/tmp/instalar-"${nombre// /_}".log 2>&1; then OK+=("$nombre"); else FAIL+=("$nombre"); fi; }

clonar() { # clonar owner/repo [carpeta] -> $VENDOR/carpeta (o actualizar)
  local repo="$1" dir="$VENDOR/${2:-${1##*/}}"
  if [ -d "$dir/.git" ]; then git -C "$dir" pull -q --depth 1 || true
  else git clone -q --depth 1 "https://github.com/$repo" "$dir"; fi
}
enlazar() { # enlazar <carpeta con SKILL.md> [nombre]
  local src="$1" name="${2:-$(basename "$1")}"
  [ -f "$src/SKILL.md" ] || return 1
  rm -rf "$SKILLS/$name"; ln -s "$src" "$SKILLS/$name"
}
enlazar_todas() { # enlazar_todas <dir con subcarpetas de skills> [prefijo-filtro]
  local d; for d in "$1"/*/; do [ -f "$d/SKILL.md" ] && enlazar "${d%/}"; done; return 0
}

# ---------- 1. CONSTRUIR ----------
inst_superpowers() { clonar obra/superpowers && enlazar_todas "$VENDOR/superpowers/skills"; }
inst_gstack() {
  if [ -d "$SKILLS/gstack/.git" ]; then git -C "$SKILLS/gstack" pull -q || true
  else rm -rf "$SKILLS/gstack"; git clone -q --single-branch --depth 1 https://github.com/garrytan/gstack.git "$SKILLS/gstack"; fi
  (cd "$SKILLS/gstack" && GSTACK_INSTALL_BUN=1 ./setup --yes --no-plan-tune-hooks </dev/null)
}
inst_graphify() { clonar Graphify-Labs/graphify && enlazar "$VENDOR/graphify/skills/graphify" && pip install -q graphifyy; }
inst_vercel() { npm i -g -s vercel; }
inst_codex() { npm i -g -s @openai/codex; }
inst_hud() { clonar jarrodwatts/claude-hud && enlazar_todas "$VENDOR/claude-hud/skills"; }
paso "Superpowers" inst_superpowers
paso "gstack" inst_gstack
paso "graphify" inst_graphify
paso "Vercel CLI" inst_vercel
paso "Codex CLI" inst_codex
paso "Claude HUD" inst_hud
# GitHub CLI y Playwright ya vienen en el entorno.

# ---------- 2. DISEÑAR ----------
inst_uiux() { clonar nextlevelbuilder/ui-ux-pro-max-skill && enlazar_todas "$VENDOR/ui-ux-pro-max-skill/.claude/skills"; }
inst_impeccable() { clonar pbakaus/impeccable && enlazar "$VENDOR/impeccable/.claude/skills/impeccable"; }
inst_taste() { clonar Leonxlnx/taste-skill && enlazar "$VENDOR/taste-skill/skills/taste-skill"; }
inst_emil() { clonar emilkowalski/skill emil-skill && enlazar_todas "$VENDOR/emil-skill/skills"; }
inst_hyperframes() { clonar heygen-com/hyperframes && enlazar_todas "$VENDOR/hyperframes/skills" && npm i -g -s hyperframes; }
inst_remotion() { clonar remotion-dev/skills remotion-skills && enlazar_todas "$VENDOR/remotion-skills/skills"; }
inst_ffmpeg() { command -v ffmpeg >/dev/null || (apt-get update -qq && apt-get install -y -qq ffmpeg); }
paso "ui-ux-pro-max" inst_uiux
paso "impeccable" inst_impeccable
paso "taste-skill" inst_taste
paso "emil-design-eng" inst_emil
paso "HyperFrames" inst_hyperframes
paso "Remotion skills" inst_remotion
paso "ffmpeg" inst_ffmpeg

# ---------- 3. CRECER ----------
inst_humanizer() { clonar blader/humanizer && enlazar "$VENDOR/humanizer" humanizer; }
inst_last30() { clonar mvanhorn/last30days-skill && enlazar "$VENDOR/last30days-skill/skills/last30days"; }
inst_apify() { npm i -g -s apify-cli; }
paso "humanizer" inst_humanizer
paso "last30days" inst_last30
paso "Apify CLI" inst_apify

# ---------- 4. CREAR ----------
inst_puppeteer() { PUPPETEER_SKIP_DOWNLOAD=1 npm i -g -s puppeteer; }
inst_pyapis() { pip install -q openai google-genai elevenlabs; }
inst_whisper() { pip install -q faster-whisper; }
paso "Puppeteer" inst_puppeteer
paso "SDKs OpenAI-Gemini-ElevenLabs" inst_pyapis
paso "Whisper (faster-whisper)" inst_whisper

# ---------- 5. OPERAR ----------
inst_caveman() { clonar JuliusBrussee/caveman && for s in caveman caveman-commit caveman-review caveman-compress caveman-help; do enlazar "$VENDOR/caveman/skills/$s"; done; }
inst_findskills() { clonar vercel-labs/skills vercel-skills && enlazar "$VENDOR/vercel-skills/skills/find-skills"; }
paso "caveman" inst_caveman
paso "find-skills" inst_findskills
# Node.js y Python ya vienen en el entorno.

echo "Instalado: ${OK[*]:-ninguno}"
[ ${#FAIL[@]} -eq 0 ] || echo "Fallaron (ver /tmp/instalar-*.log): ${FAIL[*]}"
echo "Skills en $SKILLS: $(ls "$SKILLS" | wc -l)"
exit 0
