# 🏔️ Summit – Academic Planning & Insights App

**Summit** is an iOS app that helps Monash students track academic progress, visualise GPA/WAM trends, and receive personalised study insights.  
Built with **Firebase**, **Swift Charts**, and **UserDefaults**, Summit combines secure cloud data, intelligent analytics, and adaptive local preferences to make academic planning simple and data-driven.

---

## 🚀 Features

- **Academic Tracking** – Add and manage units with automatic GPA/WAM calculation.  
- **Swift Charts** – Visualise GPA trends, credit progress, and projections.  
- **AI Insights** – Cloud Function `/insights` generates study tips and resources.  
- **YouTube Learning** – Integrated `/yt-search` proxy for tutorial discovery.  
- **Configurable Dashboard** – Toggle sections and chart preferences (UserDefaults).  
- **Career Interests** – Displayed on profile card and used to tailor insights.  
- **Offline Support** – Firestore caching enables seamless offline access.

---

## 🧩 Tech Stack

| Component | Technology | Purpose |
|------------|-------------|----------|
| Authentication | Firebase Auth | Secure sign in/out |
| Cloud Database | Firebase Firestore | Units, plans, cached insights |
| Backend Logic | Cloud Functions | AI + YouTube integration |
| Local Storage | UserDefaults | Preferences & small cache |
| Visualisation | Swift Charts | GPA and credit trends |
| Networking | URLSession | API & resource fetching |
| Third-Party API | YouTube Data API v3 | Educational video search |

---

## ⚙️ Architecture

Summit App (UIKit + Swift)
│
├── Firebase Auth → user login
├── Firestore → units, plans, insights
├── Cloud Functions → /insights & /yt-search
├── UserDefaults → dashboard prefs & cache
└── Swift Charts → GPA/WAM & projections


---

## 📱 Key Screens

- **Dashboard:** GPA summary, academic trend, credit progress, quick actions.  
- **Insights:** AI-generated articles, books, and videos.  
- **Settings:** Profile card (career interests) + dashboard preferences.

---

## 🧠 Smart Local Use

Summit uses **UserDefaults** for:
- Remembering dashboard layout and chart settings.  
- Caching last GPA/WAM snapshot for instant load.  
- Saving YouTube search filters and insights refresh timestamps.

---

## 🔒 Summary

Summit delivers a fast, intelligent, and personal academic assistant by combining:  
- Firebase (secure cloud storage)  
- Swift Charts (visual analytics)  
- UserDefaults (smart local adaptation)  
- YouTube API (third-party learning resources)

---


Akhil Boda
FIT3178
