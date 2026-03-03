# Multi-Model Adversarial Plan Debate for OpenCode

A set of [OpenCode](https://opencode.ai) agents that orchestrate a **multi-model adversarial debate** during the planning phase. Instead of a single model producing a plan in isolation, three different AI models critique your plan from different angles before you start building.

## Why?

Research shows multi-model adversarial debate can improve issue detection from ~53% to ~80%. Different models have genuinely different blind spots — Gemini might catch a concurrency issue that Claude misses, while Claude Opus spots a design flaw that Gemini overlooks. This setup exploits that diversity.

## How It Works

```
You describe feature
        |
        v
+---------------------+
|   plan-debate agent  |  <- Primary agent (Tab to switch)
|   Researches codebase|
|   Drafts plan        |
+--------+------------+
         | Spawns 3 subagents IN PARALLEL
         v
+--------------+  +--------------+  +--------------+
|   Skeptic     |  |  Architect   |  |  Pragmatist  |
|(Gemini 3 Pro) |  |(Claude Opus) |  |(Claude Sonnet|
|  Security &   |  |  Design &    |  |  Feasibility |
|  edge cases   |  |  alternatives|  |  & ordering  |
+------+-------+  +------+-------+  +------+-------+
       |                  |                  |
       +----------+-------+------------------+
                  v
+---------------------+
|   plan-debate agent  |
|   Synthesizes debate |
|   Revises plan       |
|   Presents to user   |
+---------------------+
```

---

## Quick Setup (One Command)

```bash
curl -fsSL https://raw.githubusercontent.com/juanloaiza21/agents-debate/main/install.sh | bash
```

Or manually:

```bash
git clone git@github.com:juanloaiza21/agents-debate.git /tmp/agents-debate \
  && mkdir -p ~/.config/opencode/agents \
  && cp /tmp/agents-debate/agents/*.md ~/.config/opencode/agents/ \
  && rm -rf /tmp/agents-debate \
  && echo "Agents installed! Restart OpenCode and press Tab to see plan-debate."
```

---

## Step-by-Step Setup

### Prerequisites

You need **at least 2 different model providers** configured in OpenCode:

| Reviewer       | Default Model                | Provider Key         |
|----------------|------------------------------|----------------------|
| Skeptic        | `google/gemini-3-pro-preview`| `GOOGLE_API_KEY`     |
| Architect      | `anthropic/claude-opus-4-6`  | `ANTHROPIC_API_KEY`  |
| Pragmatist     | `anthropic/claude-sonnet-4-6`| `ANTHROPIC_API_KEY`  |

Configure providers via `/connect` in OpenCode or set API keys as environment variables.

> **Only have one provider?** Change all three reviewer models to use the same provider but with different model variants (e.g., `google/gemini-2.5-pro`, `google/gemini-3-pro-preview`, `google/gemini-2.5-flash`). You still get diverse perspectives from different model sizes.

### Option A: Global Install (All Projects)

```bash
# 1. Clone the repo
git clone git@github.com:juanloaiza21/agents-debate.git

# 2. Copy agent files to global config
mkdir -p ~/.config/opencode/agents
cp agents-debate/agents/*.md ~/.config/opencode/agents/

# 3. (Optional) Copy the cyberpunk theme
mkdir -p ~/.config/opencode/themes
cp agents-debate/themes/cyberpunk-city.json ~/.config/opencode/themes/

# 4. Verify — restart OpenCode and press Tab
#    You should see "plan-debate" as an available agent
```

### Option B: Per-Project Install (Recommended for Teams)

```bash
# 1. Clone the repo
git clone git@github.com:juanloaiza21/agents-debate.git

# 2. Copy agent files into your project
mkdir -p .opencode/agents
cp agents-debate/agents/*.md .opencode/agents/

# 3. Commit to your project repo so your team gets them too
git add .opencode/agents/
git commit -m "feat: add multi-model plan debate agents"
```

### Option C: JSON Config (Alternative)

If you prefer JSON over Markdown frontmatter, merge `agents/opencode.json` into your existing `opencode.json`:

```bash
cp agents-debate/agents/opencode.json ./opencode.json
# Or manually merge the "agent" block into your existing config
```

### Verify Installation

Start OpenCode and:
1. Press **Tab** — you should see `plan-debate` as a primary agent
2. Type `@` — you should see autocomplete for:
   - `@skeptic-reviewer`
   - `@architect-reviewer`
   - `@pragmatist-reviewer`

---

## Usage

1. **Switch to the plan-debate agent** using **Tab**
2. **Describe what you want to build:**
   ```
   Plan how to add OAuth2 login with Google and GitHub providers
   ```
3. The agent will:
   - Research your codebase
   - Draft a detailed plan
   - Spawn all three reviewers in parallel (each on a different model)
   - Synthesize the feedback
   - Present you with a hardened, revised plan
4. **Review the final plan** and give feedback or approve
5. **Switch to Build** (Tab) and implement with confidence

### Quick Review (Single Reviewer)

For simpler plans, `@` mention individual reviewers:

```
@skeptic-reviewer Review this plan: [paste plan]
```

---

## Customization

### Change Models

Edit the `model` field in each reviewer's `.md` file:

```yaml
# Use OpenAI
model: openai/o3

# Use Copilot models
model: copilot/claude-sonnet-4

# Use OpenCode Zen
model: opencode/claude-opus-4-6

# Use local models via Ollama
model: ollama/llama3.1:70b
```

### Add More Reviewers

Create a new `.md` file in your agents directory:

```markdown
---
description: Performance and scalability reviewer for plan debates.
mode: subagent
model: anthropic/claude-opus-4-6
temperature: 0.3
tools:
  write: false
  edit: false
  bash: false
color: "#F59E0B"
---

You are a performance engineer. Review the plan for scalability
bottlenecks, inefficient algorithms, and resource usage concerns...
```

Then update `plan-debate.md` to also invoke `@performance-reviewer`.

### Adjust Temperature

- Lower (`0.1-0.2`): More focused, deterministic reviews
- Higher (`0.4-0.6`): More creative, exploratory critiques
- Default (`0.3`): Good balance for adversarial review

---

## File Structure

```
agents-debate/
├── agents/
│   ├── plan-debate.md          # Primary orchestrator agent
│   ├── skeptic-reviewer.md     # Security & edge cases (Gemini 3 Pro)
│   ├── architect-reviewer.md   # Design & alternatives (Claude Opus)
│   ├── pragmatist-reviewer.md  # Feasibility & completeness (Claude Sonnet)
│   └── opencode.json           # Equivalent JSON config (alternative)
├── themes/
│   └── cyberpunk-city.json     # Optional cyberpunk color theme
├── install.sh                  # One-command installer
├── LICENSE                     # MIT License
└── README.md                   # This file
```

---

## Security Notes

- **No secrets in this repo.** API keys are configured via environment variables or `/connect`.
- **Subagents are read-only.** All three reviewers have `write: false`, `edit: false`, `bash: false`.
- **The orchestrator is read-only.** `plan-debate` can only read files and git history — it cannot edit or execute arbitrary commands.
- **Review your bash permissions.** The default `plan-debate.md` allows scoped read commands (`cat`, `ls`, `find`, `grep`, `git log/diff/show`). Tighten these if your project contains sensitive files.

---

## Tips

- **Don't skip the debate on "simple" plans.** Plans that seem simple often have hidden complexity.
- **If a reviewer approves too quickly**, be suspicious. Genuine consensus comes from genuine scrutiny.
- **Save debate output.** The critiques are useful for understanding why decisions were made.
- **Mix model families.** Claude + Gemini gives the most diverse perspectives. Same-family models still help but less so.
- **Cost note:** Running 3 models in parallel costs ~3x a single plan review. Worth it for anything non-trivial.

---

## License

MIT — use it, fork it, improve it.
