# Job Application Tracker — Design Document

## Project Goal

Build a simple Flutter mobile app that helps students and job seekers keep track of job applications.

The app will work fully offline and save data locally on the device.

## MVP Features

- Add a job application
- View all saved applications
- Edit an application
- Delete an application
- Change an application's status
- Filter applications by status
- Keep applications after the app is closed

## Application Data

Each application contains:

| Field | Type | Example |
|---|---|---|
| id | String | Unique identifier |
| company | String | Google |
| position | String | Software Engineering Intern |
| dateApplied | String | 2026-09-03 |
| status | String | Applied |
| url | String | https://careers.google.com |

## Status Options

- Interested
- Applied
- Online Assessment
- Interview
- Offer
- Rejected

## Screens

### 1. Home Screen

Purpose: display the user's saved job applications.

Includes:

- App title: "Job Application Tracker"
- Status filter dropdown
- List of job application cards
- Add Job button
- Empty-state message when no applications exist

Each application card shows:

- Company name
- Position
- Date applied
- Status
- Edit button
- Delete button

### 2. Add/Edit Application Form Screen

Purpose: create a new job application or edit an existing one.

Inputs:

- Company name
- Position
- Date applied
- Status dropdown
- Job URL

Actions:

- Save Application
- Cancel / back button

The same screen is used for both adding and editing. If an existing application is passed in, its values appear in the form.

## App Flow

Launch App  
→ Home Screen  
→ Tap "Add Job"  
→ Complete form  
→ Save  
→ Application appears in list

Or:

Home Screen  
→ Tap Edit on an application  
→ Update form  
→ Save  
→ Updated application appears in list

## Project Structure

```text
lib/
├── main.dart
├── models/
│   └── job_application.dart
├── screens/
│   ├── home_screen.dart
│   └── application_form_screen.dart
├── widgets/
│   └── application_card.dart
└── services/
    └── storage_service.dart
```

## Technical Decisions

- Flutter and Dart
- `StatefulWidget` with `setState` for app state
- Hive for simple on-device local storage
- No login, backend, Firebase, Bloc, Riverpod, or networking required for the MVP
- Keep code beginner-friendly and organized into small files

## Visual Style

- Clean Material Design interface
- White/light background
- One primary color, such as blue
- Status shown as a colored label or chip
- Simple, readable cards with spacing
