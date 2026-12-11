# Student Planner

Flutter offline-first student planner.

## Features
- Weekly schedule: create, edit, delete lessons
- Excel `.xlsx` schedule import with preview and duplicate detection
- Excel schedule export
- Tasks, notes, grades, profile and theme settings
- Local persistence with SharedPreferences

## Run
```bash
flutter pub get
flutter create . --platforms=android
flutter run
```

## Excel import format
The first worksheet must have columns: `Предмет`, `Название занятия`, `Аудитория`, `День недели`, `Время`. One row represents one class. Days may be written as weekday names or numbers 1–7. Time format: `HH:MM`.

The app is an offline student planner. Data is stored locally on the device.
