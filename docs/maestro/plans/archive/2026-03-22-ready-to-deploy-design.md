---
design_depth: standard
task_complexity: complex
---

# Design Document: Ready-to-Deploy MVP Finalization

## 1. Problem Statement
The "design-note" application is currently in an MVP state with functional core journaling and API endpoints. However, to transition from a development prototype to a "ready-to-deploy" application, several critical gaps must be addressed. 

First, the current authentication system relies on custom, unhardened logic. This presents a security vulnerability and must be fortified with standard password hashing (e.g., passlib) and secure token management. *[Decision: Harden existing auth instead of replacing — Rationale: User chose to minimize external dependencies and stick to current custom implementation.]*

Second, the application requires a robust storage solution for user-uploaded images, which is currently a mock or local implementation. This must be replaced with an S3-compatible service to handle media durably. *[Decision: Self-hosted MinIO — Rationale: User preferred lower operational overhead and keeping all data on the private Tailscale node.]*

Third, several core MVP features are incomplete. The backend must implement the gamification logic (Streaks) to encourage daily journaling, and the mobile app must finalize its offline-sync mechanisms and location-based features (Geofencing). Furthermore, the application must provide export functionality (PDF/Markdown) as defined in the original requirements. *[Decision: Feature Complete MVP — Rationale: User explicitly requested all documented MVP features be finalized before launch.]*

Finally, the entire stack must be packaged and deployed in a cohesive manner to a single private node, utilizing Tailscale Funnel to securely expose the necessary endpoints to the public internet, eliminating the need for complex cloud infrastructure while maintaining a secure perimeter.

## 2. Requirements

**Functional Requirements:**
1. **Hardened Authentication**: The backend must securely hash passwords (using `passlib`/bcrypt) and manage JWT lifecycles (expiration, signing). *[Decision: Stick to custom JWT logic — Rationale: Avoids refactoring the entire auth flow while meeting baseline security needs.]*
2. **Media Storage**: The application must support uploading and serving images via an S3-compatible API.
3. **Core MVP Features**:
   - **Streaks**: The backend must calculate and expose user journaling streaks (4/week, max 3 grace days).
   - **Offline Sync**: The Flutter app must reliably sync local Isar data with the Postgres backend upon reconnection.
   - **Geofencing**: The mobile app must trigger or tag journal entries based on location.
   - **Export**: Users must be able to export their journals as PDF or Markdown.

**Non-Functional Requirements:**
1. **Single-Node Deployment**: The entire backend architecture must be deployable via a single `docker-compose up` command. *[Decision: Use Docker Compose — Rationale: Aligns with the user's requirement for manual pull & build without complex CI/CD orchestration.]*
2. **Network Security**: The backend API must not be exposed directly to the public internet via traditional port forwarding. *[Decision: Tailscale Funnel — Rationale: User chose to use Tailscale for secure ingress to a private node.]*
3. **Storage Independence**: Media files must not be stored in the Postgres database or the FastAPI container's local file system. *[Decision: MinIO container — Rationale: Provides an S3-compatible interface locally to keep ops overhead low.]*

**Constraints:**
- No automated CI/CD pipelines; updates are deployed manually.
- No managed cloud services (e.g., AWS RDS, AWS S3) are to be used for this initial deployment phase.

## 3. Approach

**Selected Approach: Monolithic Tailscale Node**
We will implement a monolithic deployment architecture where all required backend services run on a single private node. This node will host a `docker-compose` stack containing the FastAPI backend, the PostgreSQL database, a MinIO object storage container, and an Nginx reverse proxy. *[Decision: Consolidate services on one node — Rationale: User prioritized simplicity and low operational overhead over high availability.]* 

The Nginx container will act as the single entry point for the backend, routing traffic to either FastAPI (for API requests) or MinIO (for media requests). This entire stack will remain completely hidden from the public internet. We will utilize Tailscale Funnel to securely expose only the Nginx service to the public, allowing the mobile application to communicate with the backend without managing complex firewall rules or traditional VPS setups. *[Decision: Tailscale Funnel for ingress — Rationale: Provides a secure, zero-config public endpoint for a private machine.]*

**Alternatives Considered:**
- **Split Tailscale Nodes**: We considered separating the database and object storage onto a secondary private node, leaving only the API and Nginx on the node exposed via Funnel. This was rejected because the user preferred the operational simplicity of managing a single machine and a single compose file.
- **Managed PaaS/Cloud Services**: We considered using services like Render, AWS S3, or Supabase. This was rejected to keep recurring costs at absolute zero and maintain complete data sovereignty on the user's local hardware.

## 4. Architecture

**Component Overview**
The architecture consists of two primary environments: the User's Mobile Device and the Private Tailscale Node.

1. **Mobile Application (Flutter)**
   - **UI/UX Layer**: Implements the MVP screens (Journal, Explore, Streaks).
   - **State Management**: Uses Riverpod.
   - **Local Storage**: Isar database for offline-first journaling.
   - **Sync Engine**: Background process that pushes local changes to the API when connectivity is restored.

2. **Private Node (Docker Compose Stack)**
   - **Tailscale Daemon**: Manages the secure tunnel and the Funnel ingress. *[Decision: Tailscale handles TLS termination — Rationale: Eliminates the need for manual Let's Encrypt/Certbot management inside Docker.]*
   - **Nginx Reverse Proxy**: Receives traffic from the Tailscale Funnel. Routes `/api/v1/*` to FastAPI and `/storage/*` to MinIO.
   - **FastAPI Application**: The core backend logic. Handles hardened Auth, validates sync payloads, calculates streaks, and generates PDF/Markdown exports.
   - **PostgreSQL Database**: Stores user data, journal entries, and metadata. Not exposed outside the Docker network.
   - **MinIO Object Storage**: S3-compatible storage for image uploads.

**Data Flow (Journal Entry with Image)**
1. User creates an entry offline; data and image are saved to the local Isar database.
2. Upon connection, the Flutter Sync Engine requests a pre-signed S3 upload URL from FastAPI.
3. FastAPI generates the URL using the local MinIO credentials and returns it.
4. Flutter uploads the image directly to MinIO via the Nginx proxy route.
5. Flutter sends the journal JSON payload (including the new MinIO image URL) to the FastAPI sync endpoint.
6. FastAPI validates the payload, updates PostgreSQL, and returns a success response.

## 5. Agent Team

To implement this "ready-to-deploy" push efficiently, we will delegate the work to the following specialized agents from the Maestro roster:

1. **`security_engineer`**: Will be tasked with hardening the current custom FastAPI authentication.
2. **`devops_engineer`**: Will handle the infrastructure updates (MinIO, Nginx, Docker Compose).
3. **`coder` (Backend Focus)**: Will finalize the core backend MVP features (Streaks, Export, MinIO integration).
4. **`coder` (Mobile Focus)**: Will finalize the Flutter mobile application (Sync, Geofencing).
5. **`code_reviewer`**: Will run a final pass over all modified components.

## 6. Risk Assessment

**1. Data Loss Risk (High)**
By choosing a monolithic, self-hosted approach with local PostgreSQL and MinIO on a private Tailscale node, the system is highly vulnerable to hardware failure on that specific machine. If the node dies, all synced user data is lost.
*Mitigation*: Implement an automated cron job on the host machine to perform daily `pg_dump` backups and `mc mirror` (MinIO client) backups to an offsite location. *[Decision: Defer automated offsite backups to post-deployment ops — Rationale: User explicitly requested minimal ops and manual deployment for this phase.]*

**2. Funnel Bandwidth/Rate Limits (Medium)**
Tailscale Funnel has bandwidth and connection limits designed for personal/small-scale use. If the mobile app syncs large numbers of high-resolution images simultaneously, it could trip these limits, causing sync failures.
*Mitigation*: The Flutter mobile app must compress images heavily before upload. The sync engine should implement exponential backoff and retry logic.

**3. State Conflict during Offline Sync (Medium)**
If a user edits a journal entry on two different devices while offline, the backend could receive conflicting updates when both devices eventually sync.
*Mitigation*: The MVP will rely on simple "last-write-wins" logic based on the `updated_at` timestamp. *[Decision: Use simple timestamp resolution instead of complex CRDTs — Rationale: Aligns with MVP scope and reduces immediate backend complexity.]*

**4. Custom Auth Vulnerabilities (Low/Medium)**
Even with `passlib`, maintaining custom Auth means we miss out on the battle-tested security features of established libraries (like automatic rotation, brute-force protection).
*Mitigation*: Ensure strict validation of JWT signatures and expirations. The `security_engineer` agent will explicitly audit this logic during the implementation phase.

## 7. Success Criteria

1. **Deployment Readiness**: The application can be brought online from scratch on a new machine using exactly two commands: `git pull` and `docker-compose up -d`. The API and Storage endpoints must be successfully routed through Nginx.
2. **Secure Authentication**: The FastAPI backend rejects passwords that are not hashed and successfully issues, validates, and expires JWTs using a secure environment secret.
3. **Robust Storage**: A mobile user can attach an image to a journal entry, and that image is successfully uploaded to the MinIO container via a pre-signed URL and served back to the app without passing through the Postgres database.
4. **Offline Resilience**: The Flutter app can create, edit, and delete entries while the Tailscale Funnel is unreachable. Upon reconnection, all changes sync to the backend without data corruption or duplicate entries.
5. **Feature Completion**:
   - The `/streak-check` endpoint accurately calculates the 4/week target with grace days.
   - The Flutter app successfully requests and downloads a PDF or Markdown export of the user's journal entries.
   - The Flutter app successfully fetches mock location data and attaches `venue_name`, `lat`, and `lng` to new journal entries.