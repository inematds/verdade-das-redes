# The truth about social media

[![The truth about social media](guia/assets/banner-en.jpg)](https://inematds.github.io/verdade-das-redes/guia/en/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

## What it is

The truth about social media is an open study that brings together the real numbers from INEMA’s channels on YouTube, Instagram, and TikTok. It’s for people who create content and want to know what actually works, based on data rather than a guru’s promises. A bot collects the numbers every day and every week, matches the same piece of content across the three platforms, and generates a report. If you just want to learn, read the findings; to run it on your own channels, you’ll need Python and access to your own accounts.

## 📖 User guide

Full guide (landing page + step-by-step instructions): **https://inematds.github.io/verdade-das-redes/guia/en/**

---

Real data from 17 YouTube channels and INEMA’s Instagram and TikTok accounts, collected daily and weekly
to find out **what actually works** on social media. No formulas, no gurus, no “celebrity playbooks”: numbers with dates,
including the failures.

> “I have 17 YouTube channels. Only one is growing. What did it teach me?”

## What we’ve discovered (07/11/2026)

- **The same content gets opposite results on each platform.** GitHub’s Top 10 got 138,677 views on Instagram, 460 on TikTok, and 33 on YouTube.
  The eventosextremos content takes the opposite path: a median of 7,400 on YouTube and ~150 on Instagram.
- **YouTube rewards what people search for and come back to watch**; Instagram rewards what people save and share; TikTok rewards what keeps people watching to the end.
- **Posting too much hurts performance**: days with 3–4 shorts brought in 17–31 thousand views per video; days with 8–9 brought in 2–4 thousand.
- **9 AI channels are splitting a small audience**: 1,520 videos, only 24 passed 500 views. What worked: tutorials that solve a problem and AI for people 40+.

Full report: [relatorios/2026-11-07.md](relatorios/2026-11-07.md) (in Portuguese). Tests in progress: [testes.md](testes.md) (in Portuguese).

## How much it costs

The guide and the kit are free. Measuring only YouTube uses no AI, and access to the data is free for this use. Instagram and TikTok are optional: they require a Metricool account (check the price on the official site) and an AI subscription, which uses up your plan's limit. The paid AI API comes turned off.

- **🧠 AI:** It only fetches the Instagram and TikTok numbers through the Metricool connector. That's 3 requests per brand on each collection, and they use up your plan's limit.
- **⚙️ Software, no AI:** The Python scripts collect the YouTube data, match the platforms, and build the weekly report on your computer, without using AI.
- **🔌 External service:** YouTube Data API: free for this use. Metricool: an external, optional service, check the price and what the plan includes on the official site.

## What’s in the kit

This kit helps you find out, with real numbers, what works on each platform and decide what to post without relying on guesswork. Here’s what you get:

**The programs that collect and combine the numbers**

- **[YouTube authorization](coleta/autorizar.py)**: opens the Google page so you can authorize read-only access and saves the credential on your computer.
- **[YouTube collection](coleta/youtube.py)**: reads the videos from the last 60 days of each channel and stores title, duration, views, likes, and comments.
- **[Instagram and TikTok collection](coleta/metricool.sh)**: pulls the numbers for the last 14 days from Metricool, a dashboard that brings the platforms together, and keeps one copy per day.
- **[Weekly report](coleta/junta.py)**: matches the same piece of content across all three platforms using the YouTube link in the post text and builds tables by channel and format.

**What comes with it**

- **[Channel study (in Portuguese)](relatorios/2026-11-07.md)**: shows why one channel grows and others don't, with numbers, hypotheses to confirm, and practical rules.
- **[Sample weekly report (in Portuguese)](relatorios/semana-2026-11-07.md)**: shows a report with real data: views by channel, the same piece of content on each platform, and the top 10.
- **[Test log](testes.md)**: records each test with hypothesis, start and end dates, status, and result; it already includes three as examples.
- **[Data check](auto/salvar_metricas.py)**: checks whether the Metricool response came with all the reported rows and only then saves the numbers.
- **[AI selection](auto/ia.yaml)**: defines which AI handles the Metricool collection in the optional AI mode; paid API usage comes turned off.

## The process, from start to finish

| # | Step | Command | Who |
|---|---|---|---|
| 1 | Daily Instagram and TikTok collection (3 Metricool brands, 14-day window, one snapshot per day) | `coleta/metricool.sh` | ⚙️ `verdade-metricool` timer 06:30 → direct `metricool-inematds` MCP client (no LLM, `metricool-inematds/auto/metricool_direto.py`) |
| 2 | Weekly YouTube collection (everything the channels published in the last 60 days, with views, likes, and comments) | `coleta/youtube.py` | ⚙️ `verdade-youtube` timer Monday 07:00 |
| 3 | Inventory of what each channel produced: videos per day, collected material (photos, clips, satellite imagery), and what appeared on screen (seconds of real footage, illustrations, maps) | `~/projetos/eventosextremospub/auto/inventario.py > dados/producao/eventosextremos.jsonl` | ⚙️ runs at the end of step 2 |
| 4 | Match platforms by the same piece of content (the Instagram/TikTok text includes the YouTube link) and compile the week’s numbers | `coleta/junta.py` | ⚙️ runs at the end of step 2 |
| 5 | Read the numbers and record confirmed rules and hypotheses | `relatorios/AAAA-MM-DD.md` | 🧠 session with Nei |
| 6 | Start or close a test (e.g., ≤ 4 shorts per day), with start and end dates | `testes.md` | 🧠 session with Nei |
| 7 | Turn it into content: the week’s “The truth about social media” (carousel, video, INEMA.VIBE topic) | video/carousel skills | 🧠 + 🤖 |

## Sources and limitations

- **YouTube**: YouTube Data API v3, read-only, using the livestream tokens from `yt-pubx`. Retention, traffic sources, and CTR are **not** included
  (they require the YouTube Analytics API, which the tokens are not scoped for).
- **Instagram and TikTok**: Metricool (the `metricool-inematds` connector): inema.tds, eventosextremos, and FTD (inema.tech) brands.
- **Facebook**: no data source yet.
- Raw data stays in `dados/` and **is not included in the repository**; only reports and code are included.

## Run manually

```bash
python3 coleta/autorizar.py client_secret.json ~/minhas-credenciais.json  # YouTube read credential
python3 coleta/youtube.py            # all channels
python3 coleta/youtube.py lives10    # one channel
bash coleta/metricool.sh             # Instagram + TikTok
python3 coleta/junta.py              # weekly table
```