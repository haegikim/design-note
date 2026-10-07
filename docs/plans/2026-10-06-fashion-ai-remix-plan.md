# Fashion Daily Drop: Real AI Remix & Curated Content Plan

- **Date:** 2026-10-06 (rev. 2026-10-07: API-first hosting, Alibaba Cloud Model Studio pricing, decisions recorded)
- **Scope:** `backend/app/api/fashion.py`, `backend/app/services/fashion_curator.py`, `mobile/lib/features/daily_drop/`
- **Status:** Approved direction, ready for implementation

## 0. Decisions (2026-10-07)

| # | Question | Decision |
|---|---|---|
| 1 | Remix visibility | **Private to each student.** Only the owner can list/view their remixes. No sharing in this phase. |
| 2 | Daily limit | **5 remixes per student per day.** |
| 3 | Model hosting & provider | **API-first: Alibaba Cloud Model Studio (Singapore region).** Pay-as-you-go subscription for image editing, weekly generation, and vision analysis. Dual-adapter design allows switching back to on-prem self-hosting when scale or compliance demands it. |
| 4 | Weekly look approval | Use the workflow recommended in §6 (AI drafts → automated checks → curator approval → instructor preview). |

## 1. Problem

The fashion "Daily Drop" looks complete in the UI but is mostly mocked:

| Area | Current behavior | Location |
|---|---|---|
| AI Remix | Returns a fixed Unsplash URL, canned "physics" text (incl. invented "+45% mobility"), fixed materials | `FashionCuratorService.generate_visual_remix` |
| Remix modal | Pre-fills a fake result in `initState`; preset chips are not sent to the API | `ai_remix_modal.dart` |
| Remix repository | Swallows all errors and silently returns a fake result | `daily_drop_repository.dart` (`generateRemix`) |
| Remix endpoint | **No authentication** | `POST /fashion/remix` |
| Looks | 7 hardcoded seed looks repeated every week | `SEED_EDITORIAL_LOOKS` |
| Weekly themes | Only ISO weeks 36–39 defined; `iso_year` ignored | `WEEKLY_THEMES` |
| Imagery | Stock Unsplash photos; Sunday look reuses Wednesday's image | seed data |
| **Seed metadata is wrong** | The Monday look "Oversized Boucle Trench & Raw Denim" (navy/taupe palette, 580gsm wool) is actually a photo of a **yellow cropped fleece hoodie and joggers**. Found by running the photo through the vision model. Other seeds probably have the same problem. | `SEED_EDITORIAL_LOOKS[0]` |

## 2. Goals / Non-goals

**Goals**
1. AI Remix produces a real edited image from the student's tweak prompt, plus a grounded, structured design analysis.
2. Remixes are private, persisted, and attachable to journal entries.
3. Looks and weekly themes are database-driven, with a reviewed weekly content pipeline.
4. Minimal fixed infrastructure overhead during the pilot; pay only for actual student usage.

**Non-goals (this phase):** curator web UI (CLI is enough), sharing remixes, virtual try-on.

## 3. Model Hosting & Provider Strategy

### 3.1 Why API-First (Alibaba Cloud Model Studio) over Cloud GPU Self-Hosting

For the pilot (100 students, ~2 remixes/day ≈ 6,000 remixes/month):

| Factor | Cloud GPU Self-Hosting (H100 + L40S) | API Subscription (Model Studio) |
|---|---|---|
| **Monthly compute cost** | ~$2,900 / month (specialized GPU cloud) to $6,000+ (AWS/GCP Seoul) running 24/7 | **~$200 – $450 / month** (strictly pay-per-image/token) |
| **Idle waste** | 100% idle cost overnight, weekends, and vacations | **$0 when unused** |
| **Spiky student traffic** | High queue latency during post-class rush or requires overprovisioning | Elastic scaling handled by provider |
| **Operational burden** | vLLM + Diffusers model serving, cold starts, driver crashes, CUDA updates | Zero server maintenance, REST API integration |
| **Network topology** | Fly.io deployment cannot reach LAN IP (`172.30.1.57`) without complex VPN tunnels | Directly reachable via HTTPS from Fly.io (`icn`) |

**Switch-over trigger:** Consider self-hosting on dedicated cloud GPUs only when:
- Sustained volume exceeds **~1,500 active students** (>90,000 edits/month), where dedicated GPU leasing amortizes cheaper than per-call billing.
- Or strict institutional policy prohibits any overseas data transit.

### 3.2 Official Model Studio Rates (Singapore / International Region)

Verified from Alibaba Cloud official documentation:

| Model | Purpose | Pricing | Billing Metric |
|---|---|---|---|
| **`qwen-image-edit-plus`** | Primary Remix image editing (cost-efficient) | **$0.030 / image** | Per successful image generated (failures $0) |
| **`qwen-image-edit-max`** | High-fidelity Remix image editing (complex edits) | **$0.075 / image** | Per successful image generated (failures $0) |
| **`qwen-image-3.0-pro` / `2.1-pro`** | Weekly Look generation (text-to-image) | **$0.034 – $0.040 / 1K image**<br>$0.068 – $0.070 / 2K image | Per successful image generated |
| **`qwen3.8-max` / `qwen-vl`** | Vision critique analysis, prompt guard, compiler | **$2.00 / 1M input tokens**<br>$6.00 / 1M output tokens<br>($0.25 / 1M cached input) | Per token |

### 3.3 Privacy & Data Governance (PIPA Compliance)

- **Region:** Singapore (`ap-southeast-1`).
- **Data transit:** Only the curated editorial outfit photo and the student's text tweak prompt are transmitted. No student PII, names, or account IDs are sent in LLM/image payloads.
- **Data retention:** Default retention is up to 30 days for service security and abuse detection. For enterprise workspaces, **Zero Data Retention (ZDR)** can be activated.
- **Legal notice:** Include standard overseas data processing disclosure in app privacy policy as required by South Korea's Personal Information Protection Act (PIPA).

### 3.4 Multi-Provider Architecture (Decoupled Adapter)

The backend code uses an abstract `ImageModelProvider` and `LLMProvider` interface. Both the cloud API and the on-prem LiteLLM gateway (`http://172.30.1.57:4000/v1`) speak OpenAI-compatible REST conventions, allowing instant zero-code switching via environment configuration.

```
# Primary: Alibaba Cloud Model Studio
LLM_PROVIDER=model_studio
IMAGE_PROVIDER=model_studio
MODEL_STUDIO_API_KEY=<secret>
MODEL_STUDIO_BASE_URL=https://dashscope-intl.aliyuncs.com/compatible-mode/v1
REMIX_IMAGE_MODEL=qwen-image-edit-plus
REMIX_ANALYSIS_MODEL=qwen-vl-plus

# Optional Local Dev / On-Prem Fallback:
# LLM_PROVIDER=onprem
# ONPREM_BASE_URL=http://172.30.1.57:4000/v1
# ONPREM_API_KEY=<secret>
# ONPREM_MODEL=qwen3.8-27b
```

## 4. Target Architecture

```mermaid
sequenceDiagram
    participant App as Flutter (AIRemixModal)
    participant API as FastAPI (Fly.io icn)
    participant W as Remix Worker / Task
    participant Q_LLM as Model Studio (Vision/LLM)
    participant Q_IMG as Model Studio (qwen-image-edit)
    participant S3 as MinIO / S3 Storage
    participant DB as Postgres

    App->>API: POST /fashion/remixes {outfit_id, tweak, preset} + JWT
    API->>DB: Check quota (5/day), insert job status=queued
    API-->>App: 202 Accepted {remix_id}
    W->>DB: Claim queued job
    W->>Q_LLM: Guard prompt + compile design instruction (JSON)
    W->>Q_IMG: Source image URL + compiled prompt
    Q_IMG-->>W: Edited image stream/bytes
    W->>S3: Upload remixes/u_{user_id}/{uuid}.png
    W->>Q_LLM: Original + remix image -> structured critique (json_schema)
    Q_LLM-->>W: {silhouette, drape, materials[], tradeoffs[]}
    W->>DB: Update job status=done, storage_key, analysis
    App->>API: GET /fashion/remixes/{id} (poll every 2-3s)
    API-->>App: {status, presigned image URL, analysis}
```

## 5. Implementation Phases

### Phase 0: Safety Rails & Configuration (~0.5 day)
- Require authentication on all remix routes (`Depends(_get_current_user)`).
- Remove silent fake fallbacks (`daily_drop_repository.dart`, `AIRemixModal.initState`); display real loading, error, and empty states.
- Send selected `preset_style` from preset chips.
- Add configuration settings in `core/config.py`:
  - `MODEL_STUDIO_API_KEY`, `MODEL_STUDIO_BASE_URL`
  - `REMIX_IMAGE_MODEL` (default `qwen-image-edit-plus`)
  - `REMIX_ANALYSIS_MODEL` (default `qwen-vl-plus`)
  - `REMIX_DAILY_LIMIT_PER_USER=5`
  - `AI_REMIX_ENABLED=true`
  - `REMIX_TIMEOUT_SECONDS=60`

### Phase 1: Remix Backend & Provider Adapters (~3 days)
- Dependency: `openai` Python SDK (Model Studio compatible mode).
- `backend/app/services/llm_client.py`:
  - Unified client supporting text, vision, and structured `json_schema` outputs.
  - Pydantic validation for structured critique schema.
- `backend/app/services/image_models.py`:
  - `ImageModelProvider` protocol.
  - `ModelStudioImageProvider` (supports `qwen-image-edit-plus` and `qwen-image-edit-max`).
  - `FakeImageProvider` for offline testing and CI.
- `backend/app/services/remix_service.py`:
  - Compile prompt: system design guidelines + outfit context + user tweak.
  - Asynchronous job execution via `ai_remixes` table queue (`queued -> running -> done -> failed`).
- Database schema & migration:
  - `ai_remixes`: `id, user_id, outfit_id, source_remix_id, tweak_prompt, preset_style, compiled_prompt, image_model, llm_model, storage_key, analysis JSON, status, error, latency_ms, created_at, completed_at`.
  - `JournalEntry.remix_id`: nullable FK to link saved remix with journal critique.
- **Privacy Enforcement:**
  - Strict tenant isolation: `user_id` enforced on all queries; unauthorized lookups return 404.
  - Storage keys isolated: `remixes/u_{user_id}/{uuid}.png` with short-lived presigned URLs (≤15 min).
  - Cascade deletion on user account purge.
- **Quota Management:**
  - Daily limit (5) calculated per local calendar day (KST, UTC+9).
  - Failed/rejected attempts do not consume student quota.
  - Return HTTP 429 with reset timestamp when quota exhausted.
- Endpoints:
  - `POST /fashion/remixes` → 202 Accepted `{remix_id}`
  - `GET /fashion/remixes/{id}` → Job status and presigned asset
  - `GET /fashion/remixes?outfit_id=` → User's past remixes for outfit
  - `GET /fashion/remixes/quota` → Remaining daily generations

### Phase 2: Mobile UI & Interaction Polish (~2 days)
- Progress polling loop with smooth visual feedback for 10–25s generations.
- Side-by-side / interactive before-and-after slider comparison.
- Structured analysis card rendering: fabric tags, silhouette, drape, and trade-off highlights.
- Clear quota badge: "X of 5 remixes remaining today".
- "Remix again" button allowing iterative adjustments (`source_remix_id`).
- "Attach to Journal" flow automatically populates the journal form with remix imagery and critique text.
- Widget tests and verification snapshots under `output/playwright/phase-<N>/`.

### Phase 3: Database-Driven Looks & Schedule (~2 days)
- Database tables:
  - `weekly_themes (iso_year, week_number, title, description, status)`
  - `scheduled_looks (date, look_id, status)`
- Seed data remediation:
  - Re-run all 7 existing seed images through vision analysis to correct mismatched metadata (e.g., resolving the Monday yellow hoodie vs boucle coat mismatch).
- Dynamic look lookup: `get_or_create_daily_outfit` serves from database schedule with fallback to validated seeds.
- Admin management script: `scripts/fashion_content.py` for scheduling, reviewing, and publishing looks.

### Phase 4: Weekly Content Generation Pipeline (~2–3 days)
- Implements the weekly curation pipeline described in §6.
- Generates 3 candidate looks per day using `qwen-image-3.0-pro` via batch API.
- Stores approved editorial photos in project S3/MinIO bucket (eliminating external Unsplash hotlinking).
- Weekly asset cost: 21 renders × $0.034 ≈ **~$0.70 per week**.

### Phase 5: Monitoring, Golden Set & Observability (Ongoing)
- Golden set evaluation suite (~20 reference outfit/tweak pairs):
  - Benchmarks preservation of garment silhouette, background, and model pose.
  - Evaluates material realism and prompt fidelity.
- Telemetry: track p50/p95 latency, error rates, daily token/image expenditures, and safety filter hits.

## 6. Recommended Weekly Look Workflow

```mermaid
flowchart LR
    A["Mon: Curator writes theme brief for week N+1"] --> B["Tue: Qwen drafts 7 daily look specs"]
    B --> C["Tue night: Qwen-Image renders 3 candidates per day (batch mode)"]
    C --> D["Wed: Automated QA (Qwen vision checks)"]
    D --> E["Thu: Curator selects best look per day & refines text"]
    E --> F["Fri: Instructor preview link (silent approval by Fri 18:00)"]
    F --> G["Sun: Auto-publish week N+1 to mobile feed"]
    D -- fails --> C
    F -- veto --> E
```

**Roles & Responsibilities**
- **Curator (Design Lead):** Owns weekly theme brief, selects daily candidate images, edits copy (~1 hour/week).
- **Instructor:** Receives weekly preview digest by Friday morning; optional veto/feedback.
- **System:** Automates drafting, rendering, quality validation, and scheduled publishing.

**Automated QA Gates**
1. **Visual-Text Harmony:** Vision model verifies that image garments match the written palette, category, and fabric specs.
2. **Brand & Artifact Check:** Rejects logos, watermarks, text artifacts, or recognizable celebrity likenesses.
3. **Weekly Diversity:** Ensures balanced variety of models, silhouettes, and color palettes across the 7 days.
4. **Critique Quality:** Validates that the critique prompt directly references visible structural details in the outfit.

## 7. Cost Model (Pilot: 100 Students)

| Item | Volume | Unit Rate | Est. Monthly Cost |
|---|---|---|---|
| Image Remixing (`qwen-image-edit-plus`) | ~6,000 edits/mo (avg 2/day/user) | $0.030 / image | ~$180.00 |
| Vision Critique Analysis (`qwen-vl-plus`) | ~6,000 calls (~3k tokens avg) | $2.00 / 1M input<br>$6.00 / 1M output | ~$45.00 |
| Weekly Content Generation (`qwen-image-3.0-pro`) | ~84 renders/mo (21/week) | $0.034 / image | ~$2.85 |
| Weekly Content Specs & QA (LLM) | ~28 calls/mo | ~$0.01 / call | ~$0.28 |
| **Total Estimated Monthly Cloud Spend** | | | **~$228.13 / month** |

*Upper bound with 100% quota utilization (5 remixes/day = 15,000 edits): ~$560 / month.*

## 8. Risks & Mitigations

| Risk | Mitigation |
|---|---|
| Pose / identity drift during editing | Use `qwen-image-edit-plus` with explicit system prompt constraints emphasizing preservation of model pose, face, and environment. Golden-set benchmark before deployment. |
| Latency during generation (10–25s) | Asynchronous 202 Accepted polling pattern on mobile with animated progress indicators; optional cancel button. |
| Inappropriate or hallucinated critique data | Strict Pydantic JSON schema forbidding numeric claims (e.g. "+45% mobility"); qualitative design analysis only. |
| Overseas data transfer compliance (PIPA) | Prompts contain no student PII; publish standard overseas processing notification in app terms; request Singapore Zero Data Retention workspace. |
| Cost overrun | Hard per-student daily quota (5 remixes/day); global daily budget safety kill-switch. |

## 9. Next Steps & Checklist
1. [x] Local proxy integration (`openai-oauth` with `gpt-image-2` and `gpt-5.6-terra`) verified for active feature dev.
2. [x] Phase 0: Authentication enforcement on remix endpoints, removal of fake fallbacks, preset transmission.
3. [x] Phase 1: `AIRemix` schema, `RemixService` adapter, daily limit quota enforcement (5/day with 429), tenant isolation.
4. [x] Phase 2: Mobile UI (`AIRemixModal`), preset chips, remaining quota display, test suite with 6 widget/unit tests.
5. [x] Phase 3: `WeeklyTheme` model, database-driven theme and look resolution, admin CLI `scripts/fashion_content.py`, seed image remediation (fixed Monday and Sunday photos).
6. [ ] Acquire Alibaba Cloud Model Studio API credentials (international / Singapore region) and switch environment variables.
7. [ ] Phase 4: Weekly Content Generation Pipeline (automated candidate drafting and S3 storage).
