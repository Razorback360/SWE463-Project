# DormLink - KFUPM Roommate Finder

## Overview
A mobile app helping KFUPM students find compatible roommates with filtering, real-time chat, and portal redirection.

## Tech Stack
* **Framework:** Flutter (Dart)
* **State Management:** Provider
* **Backend:** Firebase Authentication & Cloud Firestore
* **Typography:** Google Fonts

## Color Palette (KFUPM Brand)
* **Primary:** KFUPM Green (#008540)
* **Secondary:** KFUPM Gold (#DAC961)
* **Accent:** KFUPM Forest (#00573F)
* **Background Light:** KFUPM Light Gray (#D9DAE4)
* **Text Dark:** KFUPM Dark Gray (#373938)
* **Accent Dark:** KFUPM Petrol (#003E51)

## Data Models
* **User:** id, name, email, major, city, year, bio, smokingPreference, sleepSchedule, studyHabits, createdAt
* **RoommateRequest:** id, userId, title, description, roomType, preferredCity, preferredMajor, preferences, isActive, createdAt
* **ChatConversation:** id, participantIds, participantNames, lastMessage, lastMessageAt
* **ChatMessage:** id, conversationId, senderId, content, sentAt

## Screens
* **Home/Dashboard:** Overview with navigation to all features and recent requests.
* **Room Types:** Browse available room configurations and capacities.
* **Roommate Requests:** Browse requests with advanced filtering (City, Major, Habits).
* **Create Request:** Form to post a new roommate request.
* **Chat List:** List of active conversations.
* **Chat Detail:** Real-time messaging screen.
* **Profile:** View and edit user details and preferences.
* **Portal Redirect:** Quick access to the official KFUPM housing portal.

## Navigation
* **Bottom Navigation:** Home, Requests, Post, Chat, Profile.
* **Portal Integration:** Direct links to university services.

## Services
* **AuthService:** Handles Sign Up, Login, and User Session (Firebase Auth).
* **UserService:** Manages user profiles and updates (Firestore).
* **RoommateRequestService:** Handles creating, fetching, and filtering requests (Firestore).
* **ChatService:** Manages real-time messaging and conversation history (Firestore Streams).
* **RoomService:** Static data for room types and dropdown options.

## Setup
1.  Clone the repository.
2.  Run `flutter pub get`.
3.  Run `flutter run`.
    *(Note: Firebase keys are included in the configuration for testing purposes).*
