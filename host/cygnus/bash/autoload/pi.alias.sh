# Point Gentle-AI to the `main` branch
# Useful to test stuff not released yet
# Disabled cause they have problems when running against gentle-pi:main
# -e git:github.com/MasuRii/pi-tool-display \
# -e git:github.com/Whamp/pi-token-burden \
alias pi-main='pi \
  --no-extensions \
  --no-skills \
  --no-prompt-templates \
  --no-themes \
  -e git:github.com/Gentleman-Programming/gentle-pi \
  -e npm:pi-hermes-memory \
  -e npm:pi-web-access \
  -e git:github.com/nicobailon/pi-subagents \
  -e git:github.com/dantetekanem/friday \
  -e npm:@dreki-gg/pi-context7 \
  -e npm:@dreki-gg/pi-lsp \
  -e npm:@howaboua/pi-smart-btw \
  -e npm:pi-intercom \
  -e npm:pi-prompt-template-model \
  -e npm:@juicesharp/rpiv-ask-user-question \
  -e npm:pi-btw \
  -e npm:pi-mcp-adapter'

# Focused mmm apps: keep the caller's directory and forward extra Pi options.
_pi_mmm_app() (
  local mmmFolder="$HOME/Dropbox/mind-my-mind"
  local app=$1
  local name=$1
  shift
  builtin cd "$mmmFolder" || {
    echo "Missing mmm folder"
    return 1
  }
  command pi --name "$name" --no-extensions --no-skills --no-prompt-templates \
    -e ".pi/extensions/$app.ts" "$@"
)

alias budget='_pi_mmm_app budget'
alias fasting='_pi_mmm_app fasting'

