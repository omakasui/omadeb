# ~/.claude/skills: the other agent tools read it too.
mkdir -p ~/.claude/skills
if [[ -L ~/.claude/skills/omadeb-ai ]]; then
    rm ~/.claude/skills/omadeb-ai
fi
ln -s $OMADEB_PATH/default/omadeb-skill ~/.claude/skills/omadeb-ai