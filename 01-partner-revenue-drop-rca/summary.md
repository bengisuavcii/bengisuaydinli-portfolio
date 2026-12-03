Markdown
# Root-Cause Analysis: Partner Impression & Revenue Drop (2026-11-24)

## Problem Statement
On `2026-11-24`, partner `P101` experienced a noticeable drop in daily ad impressions and estimated revenue while effective CPM remained steady around €5.00.

## Investigation & Elimination Steps
1. **Top-Line Trend Check:** Confirmed that overall impressions and revenue dipped on `2026-11-24` and rebounded on `2026-11-25`, suggesting a temporary or segment-specific issue rather than permanent traffic loss.
2. **Pricing vs. Volume Check:** Effective CPM stayed constant (`€5.00`), ruling out bid/auction price collapse as the primary driver.
3. **Dimensional Breakdown (Country x Device):** Isolated the drop almost entirely to **DE + Mobile** (`108,000` -> `64,000` impressions, `-40.7%` DoD; revenue from `€540.00` to `€320.00`), while `DE Desktop`, `FR Mobile`, and `FR Desktop` stayed flat.
4. **Request-to-Impression Ratio:** `ad_requests` on `DE Mobile` stayed nearly flat (`120,000` -> `118,000`), while impression conversion dropped sharply—pointing to a **client/SDK/ad-serving/tag issue on German mobile inventory** rather than a lack of ad calls.

## Recommended Next Steps
- **With Partner Engineering:** Check recent mobile SDK/player/tag updates or ad-slot configuration changes deployed on German mobile properties prior to `2026-11-24`.
- **With Internal/Enablement Teams:** Verify whether any regional policy, consent/TCF, or ad-serving experiment affected `DE` mobile traffic on that date, and monitor post-fix recovery.
