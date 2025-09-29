# 🏫 Timetable Manager (Flutter)

Offline-first Flutter app for **high school timetable management**.  
Built for school admins and clerks to simplify scheduling, substitutions, and conflict-free timetable generation.  

## ✨ Features
- **Automatic Timetable Generation**  
  Conflict-free timetables based on teacher availability, subject hours, classrooms, and working days.  
- **Substitution System**  
  Quickly assign substitutes when a teacher is absent.  
- **Admin Dashboard**  
  CRUD operations for teachers, subjects, classrooms, and student batches.  
- **Weekly Views**  
  Grid timetable for Class • Teacher • Classroom.  

## 🛠 Tech Stack
- **Flutter 3.x** + Material 3  
- **State Management:** Riverpod (or Provider)  
- **Local DB:** Hive / SQFlite (no backend, no APIs)  
- **Algorithm:** Backtracking / Greedy scheduling in Dart  

## 📂 Project Structure
```
lib/
├── models/ # Core data models
├── services/ # Timetable generator, substitution, db
├── screens/ # UI screens
└── widgets/ # Reusable UI components
```
## 🚀 Getting Started
```bash
git clone https://github.com/<your-username>/timetable-manager.git
cd timetable-manager
flutter pub get
flutter run
```
## 📸 Demo
👉 [Watch the 2-min walkthrough on LinkedIn](https://www.linkedin.com/in/elsa-prasad-3614a6336/)

## 📖 Inspiration
This project was inspired by my 3-day shadowing experience at Bethelehem Dayara High School, Kerala — where I observed how admin teams handle thousands of students and teachers daily.
