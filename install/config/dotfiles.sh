# Thin files in home that include the omadeb-configs defaults: files the user
# already has are never overwritten. OMADEB_DOTFILES comes from the preflight.
case "${OMADEB_DOTFILES:-all}" in
all) omadeb dotfiles install ;;
none) omadeb dotfiles install --none ;;
*) omadeb dotfiles install --only "$OMADEB_DOTFILES" ;;
esac
