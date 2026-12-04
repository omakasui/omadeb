echo "Fix the link to the Omadeb AI skill"

# Up to 1.5.3 the link pointed to a folder that doesn't exist.
if [[ -L ~/.claude/skills/omadeb-ai ]]; then
  source "$OMADEB_PATH/install/config/omadeb-ai-skill.sh"
fi
