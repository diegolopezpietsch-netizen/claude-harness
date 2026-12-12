---
name: new-project
description: Create a new project folder (code, research, school or venture) with CLAUDE.md, STATE.md, docs, git, private GitHub repo and a per-project kit of skills, plugins and MCP servers.
disable-model-invocation: true
argument-hint: "<name> <code|research|school|venture> [language] [description]"
---
# New project

1. Get name, type, document language and a one-line description from the arguments; ask only for what's missing.
2. Scaffold: `bash ~/.claude/templates/new-project.sh <name> <type> "<language>" "<description>"` (creates
   `~/Projects/<name>` (`%USERPROFILE%\Projects\<name>`), with git and a first commit). If it warns that git
   has no identity, tell the user to run `! gh auth login` and re-run `install.ps1`, then commit.
3. Propose the project kit: read `~/.claude/catalog/CATALOG.md` and pick only what this project needs. Present it as a
   short list (item, why, context cost). After the user agrees:
   - plugins: run `claude plugin install <plugin>@<marketplace> --scope project` from inside the project folder
     (never the default user scope: that would enable it for every project). For a plugin already installed, just
     add `"<plugin>@<marketplace>": true` to the project's `.claude/settings.json` `enabledPlugins`;
   - MCP servers: add to the project's `.mcp.json` (or `claude mcp add --scope project ...`);
   - library skills: copy `~/.claude/library/skills/<skill>/` into the project's `.claude/skills/`;
   - list the kit in the project CLAUDE.md "Project kit" section. Commit.
4. GitHub: if `gh auth status` succeeds, `gh repo create <name> --private --source . --push`. Otherwise tell the user to
   run `! gh auth login` and skip.
5. Tell the user to open a new session in the project folder (`cd ~/Projects/<name>` then `claude`) and start
   with `/grill`. Kit changes take effect in that new session, which keeps this one's cache intact.
