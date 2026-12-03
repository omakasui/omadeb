echo "Fix the gum colors of the current theme"

# Up to 1.5.0 the gum colors were written as "##rrggbb", which gum ignores.
theme_name_file="$HOME/.config/omadeb/current/theme.name"

if [[ -f $theme_name_file ]]; then
  omadeb-theme-set "$(<"$theme_name_file")"
fi
