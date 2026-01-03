### What “location-based suggestions” should do
- Suggest places nearby that are good for design observation
- Provide prompts tailored to the venue type
- Trigger reminders when the student is likely to observe something

### Suggestion pipeline (MVP → V2)
**MVP**
- Use Places API to fetch POIs by categories within radius
- Rank by: distance, rating/popularity, category relevance
- Present 10–30 suggestions

**V2**
- Personalized ranking:
  - Match to user tag history
  - Diversity penalty for repeated categories
  - Time-of-day suitability
- Curated packs:
  - “Signage & wayfinding walk”
  - “Packaging safari”

### Prompt templates
- Retail store: observe shelf hierarchy, lighting, pricing labels, queue UX
- Transit station: observe wayfinding, accessibility, platform safety
- Cafe: observe seating ergonomics, material durability, workflow behind counter
- Museum: observe exhibit flow, signage hierarchy, crowd movement

### Geofencing approach
- Use OS geofences for top N recommended places
- Rotate geofences daily to respect OS limits
- Cooldown per geofence (e.g., 6 hours)
- Trigger local notification: “Take a photo for today’s journal?”
