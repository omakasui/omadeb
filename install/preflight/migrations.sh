omadeb_migrations_state_path=~/.local/state/omadeb/migrations
mkdir -p $omadeb_migrations_state_path

for file in ~/.local/share/omadeb/migrations/*.sh; do
  touch "$omadeb_migrations_state_path/$(basename "$file")"
done

# A new install starts in the Omadeb 2 layout: nothing for omadeb-upgrade-to-2 to convert.
touch ~/.local/state/omadeb/upgraded-to-2
