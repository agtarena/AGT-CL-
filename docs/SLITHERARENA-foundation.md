# SLITHERARENA — Foundation plan

## Product scope

SLITHERARENA is an independent community platform focused on Slither.io players and clans in Brazil. It is not an official Slither.io product and must not imply affiliation with Lowtech Studios.

The existing AGT Arena remains a separate, exclusive area of the same website. Its current pages, Supabase tables, ranking synchronization, payment integrations, authentication, and user data must remain untouched.

## Data-source rule

The platform must ingest game/server data only through:
1. an official API or feed supplied by Lowtech Studios;
2. a written authorization from the rights holder that explicitly permits the proposed collection method; or
3. a community server whose operator owns/controls it and explicitly authorizes data export.

Do not connect to official game servers through reverse-engineered protocols, packet capture, proxies, bots, scraping, or browser instrumentation. A publicly visible third-party leaderboard is not automatically an authorized or reliable data source.

Until an approved source is available, show an honest unavailable/pending state. Never invent live player counts, scores, server status, or rankings.

## Proposed architecture

- **Public frontend:** GitHub Pages under `/brasil/` (current visual preview). Keep the AGT root site independent.
- **Backend/database:** a separate SLITHERARENA data namespace/schema or clearly prefixed tables in Supabase. Do not reuse or modify AGT ranking tables.
- **Ingestion gateway:** a server-side Edge Function or backend worker that accepts only a documented, authorized feed. Validate source identity, payload shape, timestamps, and deduplication keys before writing.
- **Public read API:** expose only approved aggregate and public leaderboard data. Never expose service-role credentials or ingestion secrets in browser code.
- **Auditability:** record source, retrieval time, source timestamp, ingestion result, and errors for every import batch.

## Proposed data model (design only; not applied)

| Table | Purpose | Important fields |
|---|---|---|
| `sa_servers` | Brazilian server directory | id, source_server_id, region, city, status, last_seen_at, source |
| `sa_players` | Stable player identity | id, source_player_id, nickname, first_seen_at, last_seen_at |
| `sa_player_snapshots` | Time-stamped observations | player_id, server_id, score, rank, observed_at, source_batch_id |
| `sa_play_sessions` | Reconstructed sessions when source supports them | player_id, server_id, started_at, ended_at, best_score, source_session_id |
| `sa_clans` | Public clan profiles | id, slug, name, description, created_at |
| `sa_clan_memberships` | Time-bounded player/clan association | clan_id, player_id, valid_from, valid_to, verified_by |
| `sa_score_events` | Auditable score events/awards | player_id, clan_id, event_type, points, occurred_at, source_batch_id |
| `sa_daily_player_totals` | Daily player aggregates | player_id, score_date, total_score, best_score, sessions_count |
| `sa_daily_clan_totals` | Daily clan aggregates | clan_id, score_date, total_score, member_count |
| `sa_ingestion_batches` | Import audit log | source, started_at, completed_at, status, records_received, records_saved, error_summary |

The actual score formula, duplicate handling, player identity matching, and clan membership verification must be finalized against the authorized source's documented fields. Do not assume a server snapshot score is additive across polls.

## Security and access model

- Enable Row Level Security on every exposed table.
- Public/anonymous users receive read-only access only to intentionally public server, profile, and aggregate data.
- Only the trusted ingestion backend may insert/update raw observations and aggregates.
- Keep service-role keys, API tokens, and feed credentials in server-side secrets only.
- Do not allow a public client to submit authoritative scores or change another player's clan association.
- Keep AGT Arena's existing policies and functions unchanged.

## Ranking definitions to finalize

- **Live:** latest valid observation per player/server, with a visible freshness timestamp.
- **Daily/monthly/season/all-time:** computed from deduplicated, auditable score events or source-provided session totals—not by repeatedly summing snapshots.
- **Clan ranking:** sum of eligible member totals for the selected period, using verified membership rules and a defined membership cutoff.
- **Brazil scope:** include only servers identified as Brazil by the authorized source or explicitly approved server operator.

## Delivery stages

1. Obtain written authorization and API/feed documentation.
2. Confirm the data fields, update frequency, permitted retention, attribution, and display rules.
3. Finalize schema and security policies in a separate SLITHERARENA namespace.
4. Implement and test the ingestion gateway using sample payloads approved by the provider.
5. Connect the public frontend and replace placeholders only after the feed is validated.
6. Add player/clan profiles, history, and ranking periods.
7. Run data-quality checks and publish the live status with source/freshness attribution.

## Current status

- Public visual preview exists at `brasil/index.html`.
- Preview was merged into `main` previously; the live GitHub Pages URL still needs an actual publication check.
- This document is planning only. No Supabase schema, Edge Function, secret, AGT ranking, or payment integration is changed by this plan.
- Authorization request to `team@slither.io` has been sent; awaiting reply.
