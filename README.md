# Smart Child Health Tracker

A smart application for parents to track their children's vaccinations, nutrition, and growth from birth to 36 months.

## Features

- **Vaccinations:** automatic schedule from the birth date, with rescheduling when a vaccine is delayed.
- **Nutrition:** safe meal suggestions based on the child's age and food allergies, ranked by the child's preferences learned from the parent's food ratings.
- **Growth:** height and weight tracking against WHO growth standards.
- **Developmental stages:** guidance cards for each age stage.
- **Reminders:** notifications for vaccinations, monthly measurements, new stages, and growth outside the normal range.
- **Admin dashboard:** manage users, vaccination rules, foods, allergies, and stage content.

## Tech Stack

- **Mobile app:** Flutter
- **Backend & admin dashboard:** Laravel (admin dashboard in Blade + Tailwind CSS)
- **Database:** PostgreSQL (Supabase)
- **Notifications:** Firebase Cloud Messaging
- **Meal recommendations:** Python microservice (FastAPI)

## Team

- Tasneem Ali Awlad Al-Haj
- Muntaha Ibrahim Harakat

> This app is a supporting information tool and does not replace consulting a doctor.
