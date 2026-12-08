# SLITHERARENA — Product and technical foundation

## Product hierarchy

**SLITHERARENA is the main website and public national portal** for the Brazilian Slither.io community. It owns the root homepage, navigation, public identity, public player/clan pages, server overview, live status, rankings, events, news, and statistics.

**AGT ARENA becomes an exclusive area inside SLITHERARENA**, reached through a dedicated portal link/route and restricted to AGT members where appropriate. It is no longer the main website. Existing AGT features, accounts, profiles, rankings, store, social features, payment integrations, and data must be preserved during migration. Do not delete or overwrite the existing AGT root until a tested replacement and rollback path exist.

The platform is independent and must not imply that it is an official Slither.io product or affiliated with Lowtech Studios.

## Brazilian server scope

The initial competitive scope requested by the owner is three Brazilian rooms. The owner has explicitly confirmed that the three competitive rooms are **5196, 5671, and 9119**. These are the only rooms that contribute to clan competition points.

Only these approved rooms contribute to the national clan competition unless the owner explicitly changes the rules. The live server directory may show other Brazilian rooms as informational data, but their scores must not enter the three-room clan competition.

## SlitherMania feature research and inspiration

Public Slithermania pages were reviewed as product research. Publicly visible feature categories include:
- live server rankings with top players, total score, player count, and refresh time;
- individual player rankings;
- member/profile identification and nick management;
- session rankings;
- clan rankings and closed-period clan rankings;
- clan score components and position bonuses;
- competitive divisions such as Gold/Silver/Bronze;
- BattleDome and events;
- announcements, rules, articles, and explanatory pages.

SLITHERARENA may implement its own original equivalents and additional features, with its own UI, code, data model, scoring rules, and moderation. Do not copy Slithermania's source code, private implementation, branding, assets, or proprietary mechanisms.

## Data-source and authorization rule

The platform must ingest game/server data only through:
1. an official API or feed supplied by Lowtech Studios;
2. written authorization from the rights holder that explicitly permits the proposed collection method; or
3. a community server whose operator owns/controls it and explicitly authorizes data export.

Do not connect to official game servers through reverse-engineered protocols, packet capture, proxies, bots, scraping, or browser instrumentation. A publicly visible third-party leaderboard is not automatically an authorized or reliable data source.

Until an approved source is available, show an honest unavailable/pending state. Never invent live player counts, scores, server status, or rankings.

## Ranking and anti-abuse policy

- Individual player ranking may display eligible observations from the approved rooms, with source and freshness timestamps.
- Clan competition totals are restricted to the three confirmed rooms.
- Ordinary/native bots that are part of normal game activity may remain visible in live server/player data, as the owner requested. They must not automatically be treated as player-deployed bot abuse.
- A coordinated mass of player-deployed bots or artificial accounts intended to inflate scores must be flagged and excluded from clan competition totals only when there is sufficient evidence under published, auditable criteria.
- Do not infer bot abuse from a single high score or high player count. Detection should rely on authorized source fields and documented signals such as synchronized account patterns, implausible repeated activity, abnormal score/session patterns, or operator-confirmed reports.
- Ambiguous cases should be marked for review or temporarily held out of clan totals, with an audit trail and appeal/correction process. Do not silently delete raw observations.
- The exact thresholds, signals, review workflow, and treatment of affected individual rankings must be finalized before launch. Avoid collecting more personal data than necessary.

## Proposed architecture

- **Main public frontend:** GitHub Pages at the site root, redesigned as SLITHERARENA.
- **AGT area:** a dedicated subpath/section inside the same site, preserving its existing experience and enforcing exclusive access where required.
- **Backend/database:** a separate SLITHERARENA namespace/schema or clearly prefixed tables in Supabase. Do not reuse or modify AGT ranking tables.
- **Ingestion gateway:** a server-side Edge Function or backend worker that accepts only a documented, authorized feed. Validate source identity, payload shape, timestamps, and deduplication keys before writing.
- **Public read API:** expose only approved aggregate and public leaderboard data. Never expose service-role credentials or ingestion secrets in browser code.
- **Auditability:** record source, retrieval time, source timestamp, ingestion result, abuse flags, review decisions, and errors for every import batch.

## Proposed data model (design only; not applied)

| Table | Purpose | Important fields |
|---|---|---|
| `sa_servers` | Approved Brazilian server directory | id, source_server_id, region, city, competition_enabled, status, last_seen_at, source |
| `sa_players` | Stable player identity | id, source_player_id, nickname, first_seen_at, last_seen_at |
| `sa_player_snapshots` | Time-stamped observations | player_id, server_id, score, rank, observed_at, source_batch_id, bot_classification |
| `sa_play_sessions` | Sessions when source supports them | player_id, server_id, started_at, ended_at, best_score, source_session_id |
| `sa_clans` | Public clan profiles | id, slug, name, description, created_at |
| `sa_clan_memberships` | Time-bounded player/clan association | clan_id, player_id, valid_from, valid_to, verified_by |
| `sa_score_events` | Auditable score events/awards | player_id, clan_id, server_id, event_type, points, occurred_at, source_batch_id, eligibility_status |
| `sa_abuse_reviews` | Bot/score anomaly review | source_batch_id, server_id, pattern, status, reviewer, decision, reason, reviewed_at |
| `sa_daily_player_totals` | Daily player aggregates | player_id, score_date, total_score, best_score, sessions_count |
| `sa_daily_clan_totals` | Daily clan aggregates | clan_id, score_date, total_score, member_count |
| `sa_ingestion_batches` | Import audit log | source, started_at, completed_at, status, records_received, records_saved, error_summary |

The actual score formula, duplicate handling, player identity matching, clan membership verification, and anti-abuse criteria must be finalized against the authorized source's documented fields. Do not assume a server snapshot score is additive across polls.

## Security and access model

- Enable Row Level Security on every exposed table.
- Public/anonymous users receive read-only access only to intentionally public server, profile, and aggregate data.
- Only the trusted ingestion backend may insert/update raw observations and aggregates.
- Keep service-role keys, API tokens, and feed credentials in server-side secrets only.
- Do not allow a public client to submit authoritative scores or change another player's clan association.
- Keep AGT Arena's existing policies and functions unchanged.

## Ranking periods and calculations

- **Live:** latest valid observation per player/server, with visible freshness.
- **Daily/monthly/season/all-time:** computed from deduplicated, auditable score events or source-provided session totals—not by repeatedly summing snapshots.
- **Clan ranking:** sum eligible member totals for the selected period, using approved rooms only, verified membership rules, anti-abuse eligibility, and a defined membership cutoff.
- **Brazil scope:** include only servers identified as Brazil by the authorized source or explicitly approved server operator.
- Publish the scoring formula and the reason a score was excluded or held for review, without exposing sensitive anti-abuse internals that would make evasion easy.

## Delivery stages

1. Obtain written authorization and API/feed documentation.
2. Use the owner-confirmed room IDs 5196, 5671, and 9119; confirm data fields, update frequency, permitted retention, attribution, and display rules.
3. Finalize schema and security policies in a separate SLITHERARENA namespace.
4. Implement and test ingestion using provider-approved sample payloads.
5. Build SLITHERARENA as the root homepage and move AGT into a protected subarea only after migration tests and rollback preparation.
6. Add player/clan profiles, history, ranking periods, events, and moderation.
7. Validate anti-abuse rules and publish live data only after source and calculations are verified.

## Current status

- Public visual preview exists at `brasil/index.html`; it is an early concept, not yet the final root homepage. The three clan-competition rooms (5196, 5671, 9119) are owner-confirmed and shown as pending data-source connection.
- Planning document is maintained on branch `feature/slitherarena-foundation` and PR #3.
- This document is planning only. No Supabase schema, Edge Function, secret, AGT ranking, or payment integration is changed by this plan.
- Authorization request to `team@slither.io` has been sent; awaiting reply.
- Public Slithermania pages were inspected for feature research. No Slithermania data feed has been integrated or assumed authorized.
