# Example Implementation Plan: Add User Profiles

## Description
This plan outlines the steps to add user profile pages to the application, allowing users to view and edit their personal information.

## Tasks

### 1. Database Schema
- Create `profiles` table with `user_id`, `bio`, `avatar_url`.
- Set up RLS (Row Level Security) so users can only edit their own profile.

### 2. Backend API
- Create endpoint `GET /api/profile` to fetch current user's profile.
- Create endpoint `POST /api/profile` to update profile data.

### 3. Frontend Components
- Create `ProfilePage` component.
- Create `AvatarUpload` component.
- Implement form validation for bio length.

### 4. Integration
- Connect `ProfilePage` to the API.
- Add "Profile" link to the main navigation.

## Verification
- [ ] Profile page loads correctly.
- [ ] Updates save to the database.
- [ ] Other users cannot edit my profile.
