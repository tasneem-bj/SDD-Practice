# Mission: Smart Child Health Tracker

## Purpose

Help parents follow their child's health from **birth to 36 months** with one simple, trustworthy app. It covers vaccinations, nutrition, growth and developmental stages, and it sends reminders at the right time so nothing important is missed.

> This app is a supporting information tool and does not replace consulting a doctor.

## Who It Serves

| Audience | Role | Primary surface |
|---|---|---|
| **Parents / caregivers** (primary) | Track one or more children, receive reminders, log vaccines, meals and measurements, read stage guidance | Mobile app (iOS & Android) |
| **Administrators** (supporting) | Manage users, vaccination rules, foods, allergies and developmental-stage content | Web dashboard |

## Core Capabilities

1. **Automatic vaccination schedule.** Entering a child's birth date generates the full vaccine schedule. When a vaccine is delayed, the dependent doses that follow are **rescheduled automatically**.
2. **Safe meal suggestions.** Meals are suggested by the child's age and food allergies. Anything unsafe is never suggested. Safe meals are ranked by the child's preferences, learned from the parent's ratings.
3. **Growth tracking against WHO standards.** Height (length) and weight are tracked and compared with WHO growth standards.
4. **Developmental stages.** Guidance cards for each age stage explain what to expect and how to support the child.
5. **Reminders.** Push notifications for vaccinations, monthly measurements, the start of each new stage, and alerts when growth goes out of the normal range.
6. **Admin dashboard.** Admins manage users, vaccination rules, foods, allergies and stage content. Medical and nutritional content is never hard-coded in the app.

## Guiding Principles (in priority order)

1. **Safety first.** Vaccination rules, WHO data and allergen rules must come from authoritative sources. When there is doubt, the app takes the conservative path: it hides a meal rather than risk an allergen.
2. **Not a doctor.** The app is a supporting information tool. It informs and reminds, and never diagnoses. Growth flags and health content carry a clear "consult your doctor" message.
3. **Privacy of child data.** Child health data is sensitive. We collect only what is needed, encrypt it in transit and at rest, never sell or share it, and let parents delete it. No parent can reach another parent's data, and admins never see children's health data.
4. **Simplicity for tired parents.** Every core action takes one or two taps. The language is plain and the design calm and readable.
5. **Reliable reminders.** A missed reminder is a product failure. Notifications must be dependable and testable.
6. **Content without releases.** Admins can update rules, foods, allergies and stage content without a new app release.

## Out of Scope (for now)

- Children older than 36 months
- Growth measures other than height and weight (e.g. head circumference)
- Diagnosis, symptom checkers or medical advice
- Direct integration with clinic or government health record systems
- Social or community features
- Optional notes when marking a vaccine as given
- Admin test push notifications
- Choosing the reminder timing (parents can only turn reminders on or off)
- Data export
- Offline viewing
- Store release preparation
- Premature babies
- A support or contact system

## Success Looks Like

- Parents receive every vaccine reminder on time, and the schedule stays correct after a delayed dose.
- No meal is ever suggested that conflicts with a child's recorded allergies or age.
- Height and weight results match WHO reference values exactly.
- Parents see the right stage guidance card for their child's age and are notified when a new stage begins.
- Admins can publish content changes that reach the app without a store release.

## Team

- Tasneem Ali Awlad Al-Haj
- Montaha Ibrahim Harakat
