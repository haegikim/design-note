> This is intentionally exhaustive; treat it as a catalog to prioritize.

### A. Onboarding & account
- Email/password signup
- Social login (Apple, Google)
- Student profile: school, program, year, timezone, preferred journaling time
- Consent flows:
  - Camera access
  - Photo library access
  - Location access (precise / approximate)
  - Notifications permission
- Privacy mode presets:
  - “Location off” (still allow manual place tagging)
  - “Approximate location only”
  - “Precise location with geofencing reminders”
- Tutorial: how to observe (example good/bad/change entries)
- First-day guided journal template

### B. Daily journal (core)
- Create journal entry
  - Take photo(s)
  - Upload from gallery
  - Multi-photo entry (1–10 images)
  - Optional short video clip (future)
- Structured critique fields:
  - **Good** (what works, why)
  - **Bad** (what fails, why)
  - **Proposed change** (what to change + rationale)
  - Optional: constraints (cost, manufacturability, safety, accessibility)
  - Optional: target user/persona and context of use
- Design tags & taxonomy:
  - Product category (furniture, packaging, UI kiosk, signage, etc.)
  - Principles (affordance, hierarchy, ergonomics, readability)
  - Issues (glare, clutter, confusing signage)
  - Materials/process (plastic injection, sheet metal, wood)
  - Emotions/brand impression
- Ratings (optional):
  - Usability score, aesthetics score, accessibility score
- Annotation tools:
  - Draw/markup on image
  - Add arrows, boxes, text notes
  - Blur faces/license plates (privacy)
- Context capture:
  - Location (auto or manual)
  - Venue name (place)
  - Time of day, lighting condition
  - Weather (optional)
- Save as draft, autosave
- Offline capture + deferred upload
- Entry completion status:
  - “Incomplete” until required fields met
  - Required: at least 1 image + at least one of Good/Bad/Proposed change filled (or require all 3)
- Streak logic:
  - One entry/day minimum
  - Make-up rule: allow “late entry” within N hours
  - Grace days (configurable)

### C. Force “at least one journal/day” mechanics
- Daily gate:
  - App shows “Today’s Journal Required” banner
  - Blocks certain app sections until daily journal submitted (optional strict mode)
- Nudges:
  - Scheduled reminders at preferred time
  - Escalation reminders if not completed (e.g., 1 hour before sleep)
- Timezone-aware day boundaries
- Missed day handling:
  - Show “Missed yesterday” with make-up prompt
  - Reflection prompt on why it was missed
- Anti-frustration UX:
  - “Quick journal” mode (minimal template)
  - “Audio note” fallback → transcribe (future)
  - “Sketch mode” fallback (future)

### D. Location-based discovery & suggestions
- Nearby place suggestions (map + list)
  - Design-relevant categories: museums, architecture sites, flagship stores, transit hubs, cafes, bookstores, public signage areas, product showrooms
- Recommendation sources:
  - Places API (POI)
  - Curated lists by city/school
  - Teacher-curated assignments (optional)
- Personalization:
  - Based on tags used in journals
  - Based on interests (product vs interior)
  - Based on visit history (novelty)
- “Design Walk” mode:
  - 30/60/90-min route
  - Stops + prompts (e.g., observe wayfinding, packaging, seating)
- Geofencing reminders:
  - When entering a recommended place area: “Take a photo for today’s journal?”
  - Cooldown to avoid spam
- Contextual prompts:
  - If near industrial park → “Observe safety signage + material wear”
  - If near retail → “Observe shelf hierarchy + lighting”
- Safety disclaimers:
  - Don’t photograph restricted areas
  - Respect privacy

### E. Notifications & reminders
- Daily required journal reminder (configurable time)
- Location-based reminder
- Streak protection reminder (“You’re about to lose your streak”)
- Weekly reflection reminder
- Notification settings:
  - Quiet hours
  - Frequency caps
  - Category toggles

### F. Review, search, and learning scaffolds
- Timeline feed (daily)
- Calendar view (streak visualization)
- Search:
  - Full text
  - Tags
  - Location
  - Rating range
- Filters:
  - Product category
  - Principles
  - “Good vs Bad heavy” entries
- Weekly review:
  - Summarize recurring issues
  - “Top 3 improvements you proposed”
  - “Pick 1 idea to prototype”
- Monthly recap:
  - Streak stats
  - Portfolio highlights
- Templates library:
  - Retail service design
  - Packaging critique
  - Street signage critique
  - Ergonomics checklist

### G. Portfolio & export
- Export formats:
  - PDF (portfolio pages)
  - Markdown/HTML (for Notion)
  - ZIP of images + metadata JSON
- Export customization:
  - Cover page
  - Selected tags
  - Page layout choices
- Share link (read-only) with expiration
- Teacher submission export (optional)

### H. Social & collaboration (optional)
- Private by default
- Sharing modes:
  - Share single entry
  - Share collection
- Peer feedback:
  - Comments (guided rubric)
  - Reactions
  - “Critique request” flag
- Studio group:
  - Class group feed
  - Weekly prompts
- Moderation tools

### I. Teacher/admin mode (optional)
- Create assignments:
  - Location-based (visit X)
  - Theme-based (observe affordances)
- Class roster
- Progress dashboard:
  - Completion rate
  - Streak distribution
- Rubric-based grading export

### J. Accessibility & localization
- Korean + English (at minimum)
- Dynamic type support
- Screen reader labels
- Color contrast compliance
- Voice input

### K. Privacy, security, compliance
- Privacy-first defaults
- Location data minimization:
  - Store coarse location by default
  - Allow user to delete location from an entry
- Face/license plate blurring
- Encryption in transit + at rest
- Account deletion + data export
- Parental consent flow if minors (region-dependent)

### L. Performance & reliability
- Offline-first journaling
- Background upload with retry
- Image compression + resizing
- CDN delivery
- Caching for place suggestions
