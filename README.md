# Atlas P4.0

Atlas is a Codex skill for building source-backed industry maps for the P4.0 sales team.

It takes an industry or market as input and produces an offline-safe interactive HTML dashboard: how the industry is structured, which subsets are most promising, which companies should be approached first, and where a KAM can find relevant market context and entry points.

The skill is designed for two readers at once:

- people who need a clear, practical way to work a new industry;
- AI agents that need an explicit operating contract, inputs, outputs, safety rules, and QA gates.

## What Atlas Does

Atlas helps a sales team move from a broad industry label to a focused account-development map.

It answers:

- how the industry is actually structured;
- which company groups have transferable case logic;
- which subsets are the best first focus for P4.0;
- which companies should be worked first;
- what market events, media, associations, and channels can help create a warm entry point;
- what handoff files are needed for the next sales tools, including Figaro and Robinzon.

The core principle is case transferability: companies are grouped so that a decision-maker in one company can recognize another company in the same subset as operationally similar and commercially relevant.

## When To Use

Use Atlas when you need to:

- create an industry atlas or market map;
- prepare a KAM to start working a new sector;
- turn a broad market into actionable company subsets;
- prioritize accounts based on market signals and P4.0 fit;
- build an internal HTML dashboard for discussion with sales leadership;
- repeat the structure of the transport and logistics ontology dashboard for another industry.

Do not use Atlas as a generic presentation generator. Its output should be a source-backed working dashboard with trace files, not a marketing landing page.

## How It Works

Atlas follows a fixed logic:

1. Analyze the industry as a whole.
2. Build a market map based on transferable cases, not only formal industry codes.
3. Select the top subsets for the first sales focus.
4. Build company rankings inside the top subsets.
5. Add industry immersion: events, business media, associations, forums, and channels.
6. Prepare next-step handoff artifacts for Figaro, Robinzon, and digest monitoring.

Every important conclusion should be backed by sources and reflected in trace files.

## Inputs

Minimum input:

```text
industry: <industry or broad market name>
```

Optional inputs:

```text
sales_goal: <sales or KAM objective>
company_source: none | RBC-500 | user file | CRM | mixed list
crm_mode: none | quick | full
publish: false | true
```

Supported company files:

- CSV
- TSV
- XLSX
- TXT

Required company field:

```text
display_name
```

Optional company fields:

```text
legal_name
brand_aliases
group_parent
subset_hint
source_url
comment
```

## CRM And Bitrix Modes

Atlas can work with or without Bitrix context.

| Mode | Use When | What Atlas May Use |
| --- | --- | --- |
| `none` | Default mode. Bitrix is unavailable, not needed, or not desired. | Open sources and user-provided files only. No CRM chips, no CRM score, no CRM IDs, no deal history. |
| `quick` | You need lightweight CRM confirmation. | Company cards, exact CRM IDs, deal presence, CRM/deal chips. |
| `full` | You need case support, company history, contacts, or deeper CRM context. | Full company dossier through `bitrix24-session-bridge`, with strict validation gates. |

To use `quick` or `full`, Bitrix access must be configured through the companion skill:

```text
bitrix24-session-bridge
```

Required environment variables:

```text
B24_BASE_URL
B24_LOGIN
B24_PASSWORD
```

These can be configured in the environment or in:

```bash
${CODEX_HOME:-$HOME/.codex}/skills/bitrix24-session-bridge/.env
```

Never paste passwords into chat, commit them to GitHub, or save them into Atlas outputs.

If Bitrix access is unavailable or the user does not want to connect it, Atlas should continue in `crm_mode=none`. This is a normal supported path, not a failure.

## Outputs

Atlas creates a folder like:

```text
outputs/atlas-<industry-slug>-<YYYYMMDD>/
```

Core files:

```text
atlas_<industry-slug>_dashboard.html
atlas_data.json
sources.json
research.md
company_universe.tsv
company_identity.tsv
scores.csv
events.tsv
qa_report.md
qa/offline_url_audit.json
```

Conditional handoff files:

```text
proposal_briefs.tsv
warm_bridge_map.tsv
industry_digest_sources.tsv
```

The HTML dashboard is a derivative artifact. Structured data and trace files are the source of truth.

## Dashboard Structure

The standard Atlas dashboard contains:

1. Cover and processing logic.
2. Industry overview.
3. Market map.
4. Top-5 priority subsets.
5. Three expandable sections with company ranking and industry immersion.
6. Parallel next steps.

The default dashboard is an offline-safe single HTML file. It should open through `file://` without a development server.

## Quick Start For Codex

Example prompt:

```text
Use $atlas.
Industry: транспорт, логистика и пассажирская инфраструктура.
Sales goal: определить, с каких подмножеств и компаний начать работу KAM.
Companies: use public market universe.
CRM: none.
Publication: false.
```

With lightweight CRM checks:

```text
Use $atlas.
Industry: промышленная химия.
Companies: attached XLSX.
CRM: quick.
Publication: false.
```

With full CRM context:

```text
Use $atlas.
Industry: энергетика и коммунальная инфраструктура.
CRM: full.
Use Bitrix only through bitrix24-session-bridge.
Publication: false.
```

## Installation

Clone the repository into the Codex skills folder:

```bash
mkdir -p "${CODEX_HOME:-$HOME/.codex}/skills"
git clone https://github.com/KateNedelina/atlas-p40.git \
  "${CODEX_HOME:-$HOME/.codex}/skills/atlas"
```

If an `atlas` folder already exists, back it up or update it intentionally before replacing it.

## Repository Layout

```text
.
├── SKILL.md
├── README.md
└── agents/
    └── openai.yaml
```

`SKILL.md` is the operational source of truth for Codex.

`README.md` is the human and agent-facing orientation layer.

`agents/openai.yaml` contains UI metadata for the skill picker.

## AI Agent Contract

For AI agents using this repository:

```yaml
skill_name: atlas
primary_instruction_file: SKILL.md
default_output: offline-safe standalone HTML dashboard
default_publish: false
default_crm_mode: none
crm_provider: bitrix24-session-bridge
source_policy: source-backed facts only
trace_required: true
qa_required: true
secrets_allowed_in_outputs: false
```

Agent rules:

- Read `SKILL.md` before acting.
- Do not invent market facts when web or source access is unavailable.
- Do not publish unless the user explicitly asks for publication.
- Do not use Bitrix ad hoc; use `bitrix24-session-bridge`.
- Do not include credentials, CRM raw HTML, loader URLs, cookies, sessions, or mass contact exports in public outputs.
- If CRM is not available, continue in `crm_mode=none` and exclude CRM from scoring.
- Validate the generated skill/dashboard before handing it off.

## Safety And Privacy

This repository must not contain:

- Bitrix credentials;
- `.env` files;
- CRM exports;
- raw CRM HTML;
- private customer data;
- internal session URLs;
- downloaded documents;
- generated dashboards containing sensitive information.

Atlas output folders should stay local unless the user explicitly requests publication.

## Validation

Validate the skill folder with:

```bash
PYTHONPATH=/tmp/codex-pyyaml-validate \
python3 "${CODEX_HOME:-$HOME/.codex}/skills/.system/skill-creator/scripts/quick_validate.py" \
  "${CODEX_HOME:-$HOME/.codex}/skills/atlas"
```

At minimum, a valid Atlas run should check:

- the skill frontmatter is valid;
- the output HTML is offline-safe;
- required screens exist;
- rankings are traceable to `scores.csv`;
- sources are listed in `sources.json`;
- CRM mode and CRM fallbacks are documented;
- browser checks are completed or explicitly marked as blocked.

## License

No license is defined yet. Before reusing this repository outside the intended P4.0 workflow, confirm usage terms with the repository owner.
