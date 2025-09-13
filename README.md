# Hireflix Clone - Video Interview App

A Flutter mobile application that replicates core features of Hireflix for one-way video interviews. Built with Firebase backend for authentication, storage, and real-time database functionality.

## 🎯 Core Features

### ✅ Implemented Features
- **Multi-role Authentication**: Sign up/sign in as Admin, Reviewer, or Candidate
- **Interview Management**: Admins/Reviewers can create interviews with title, description, and questions
- **Video Recording**: Candidates can record and upload video answers to interview questions
- **Review System**: Reviewers can view submissions, score answers (0-10), and leave comments
- **Video Playback**: Both candidates and reviewers can view recorded videos with full controls
- **Real-time Updates**: Live synchronization of interview data and submissions
- **Progress Tracking**: Visual progress indicators for interview completion
- **State Management**: Robust Provider pattern implementation

## 🛠 Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase
  - Authentication (Email/Password with role-based access)
  - Firestore (Real-time NoSQL database)
  - Storage (Video file storage)
- **State Management**: Provider pattern
- **Video**: Camera plugin for recording, Video Player for playback

## 📱 App Structure

### User Roles
1. **Admin/Reviewer**: Can create interviews and review candidate submissions
2. **Candidate**: Can view interviews, record video answers, and submit responses

### Core Screens
- Authentication (Login/Signup with role selection)
- Dashboard (role-specific home screens)
- Interview Creation (Admin/Reviewer)
- Interview Taking (Candidate)
- Video Recording with camera controls
- Submission Review with scoring system

## Setup Instructions

### Prerequisites
- Flutter SDK (3.35.1)
- Firebase account
- Android Studio or Xcode (for mobile development)
- FVM (Flutter Version Manager) - optional but recommended

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/utsav-savani/projecttask
   cd projecttask
   ```

2. **Install Flutter version 3.35.1 using FVM (recommended)**
   ```bash
   fvm install 3.35.1
   fvm use 3.35.1
   ```

3. **Install dependencies**
   ```bash
   fvm flutter pub get
   # or without fvm
   flutter pub get
   ```

4. **Firebase Setup**
   
   a. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)
   
   b. Enable the following services:
      - Authentication (Email/Password)
      - Cloud Firestore
      - Firebase Storage
   
   c. Add Firebase to your Flutter app:
      ```bash
      # Install Firebase CLI
      npm install -g firebase-tools
      
      # Login to Firebase
      firebase login
      
      # Initialize Firebase in your Flutter project
      flutterfire configure
      ```
   
   d. Follow the prompts to select your Firebase project and platforms

5. **Platform-specific setup**

   **iOS:**
   - Open `ios/Runner.xcworkspace` in Xcode
   - Add camera and microphone permissions to `Info.plist`:
     ```xml
     <key>NSCameraUsageDescription</key>
     <string>This app needs camera access to record video interviews</string>
     <key>NSMicrophoneUsageDescription</key>
     <string>This app needs microphone access to record audio with videos</string>
     ```

   **Android:**
   - Minimum SDK version is already set to 21 in `android/app/build.gradle`
   - Camera permissions are automatically handled

6. **Run the application**
   ```bash
   # For iOS
   fvm flutter run -d ios
   
   # For Android
   fvm flutter run -d android
   
   # For Web (limited video functionality)
   fvm flutter run -d chrome
   ```

## 🔐 Test Account Credentials

### Admin/Reviewer Account
- **Email**: admin@hireflix.com
- **Password**: admin123
- **Role**: Admin (can create interviews and review submissions)

### Candidate Account
- **Email**: candidate@hireflix.com
- **Password**: candidate123
- **Role**: Candidate (can take interviews and record videos)

### Test Workflow
1. Login as Admin → Create new interview with questions
2. Login as Candidate → Take interview and record video answers
3. Login as Admin/Reviewer → Review submissions and provide scores/comments

## Usage Guide

### For Admin/Reviewer

1. **Login** with admin/reviewer credentials
2. **Create Interview**:
   - Tap the floating action button (+)
   - Enter interview title and description
   - Add multiple questions
   - Save the interview
3. **Review Submissions**:
   - Tap on any interview from the home screen
   - Navigate to the "Submissions" tab
   - Select a submission to review
   - Watch video answers
   - Provide scores (0-10) and comments
   - Mark as reviewed when complete

### For Candidates

1. **Sign up** or **Login** as a candidate
2. **View Interviews**:
   - Browse available interviews on home screen
   - Tap to view interview details and questions
3. **Record Answers**:
   - Tap the camera icon next to each question
   - Allow camera/microphone permissions
   - Record your video answer
   - Preview and retake if needed
   - Upload the video
4. **Submit Interview**:
   - After recording all answers
   - Tap "Submit" to finalize submission

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── user_model.dart
│   ├── interview_model.dart
│   └── submission_model.dart
├── services/                 # Firebase services
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── storage_service.dart
├── providers/                # State management
│   └── auth_provider.dart
├── screens/                  # UI screens
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── signup_screen.dart
│   ├── admin/
│   │   ├── create_interview_screen.dart
│   │   └── interview_details_screen.dart
│   ├── candidate/
│   │   ├── candidate_interview_screen.dart
│   │   └── video_recording_screen.dart
│   ├── reviewer/
│   │   ├── submission_review_screen.dart
│   │   └── submissions_list_screen.dart
│   └── home_screen.dart
└── widgets/                  # Reusable widgets

```

## 📊 App Workflow

### For Admin/Reviewer:
1. Sign up/Login with admin role
2. Create interview (title, description, questions)
3. View candidate submissions
4. Score answers (0-10 scale) and leave comments
5. Save review with overall score calculation

### For Candidate:
1. Sign up/Login with candidate role
2. View available interviews
3. Record video answers for each question
4. Preview recorded videos before submission
5. Submit completed interview

## 🎥 Demo Features

### Video Recording
- Front/back camera toggle
- Real-time recording with visual indicators
- Video preview before saving
- Re-record functionality
- Upload progress tracking

### Review System
- Question-by-question video playback
- Individual scoring per answer
- Comment system for feedback
- Overall score calculation
- Progress tracking (scored vs total questions)

## 🔧 Technical Implementation

### State Management
- **AuthProvider**: Handles authentication and user state
- **InterviewProvider**: Manages interview CRUD operations
- **SubmissionProvider**: Handles candidate submissions and reviews
- **VideoRecordingProvider**: Manages camera and video recording state

### Data Models
- **UserModel**: User authentication and role management
- **InterviewModel**: Interview structure with questions
- **SubmissionModel**: Candidate submissions with answers and reviews
- **AnswerModel**: Individual question responses with video URLs

### Firebase Services
- **AuthService**: Authentication with error handling
- **FirestoreService**: Database operations for interviews and submissions
- **StorageService**: Video file upload and management

## ⚠️ Known Limitations

1. **Video Quality**: Currently uses default camera settings
2. **File Size**: No compression implemented for video files
3. **Offline Support**: Requires internet connection for all operations
4. **Video Format**: Limited to platform default video formats

## 🧪 Testing Notes

- All core features have been tested end-to-end
- Video recording works on both Android and iOS simulators/devices
- Firebase integration is fully functional
- Real-time updates work across different user sessions

## 💡 Additional Features Implemented

- **Video Preview**: Candidates can view their recorded answers
- **Progress Indicators**: Visual feedback for completion status
- **Error Handling**: Comprehensive error states and user feedback
- **Loading States**: Proper loading indicators throughout the app
- **Form Validation**: Input validation for all forms
- **Responsive Design**: Adapts to different screen sizes

---

**Development Time**: ~24 hours  
**Flutter Version**: 3.35.1  
**Framework**: Flutter with Firebase  
**Target**: Mobile (iOS/Android)

## Troubleshooting

### Common Issues

1. **Camera not working**:
   - Ensure camera permissions are granted
   - Restart the app after granting permissions
   - Check if camera is being used by another app

2. **Firebase connection errors**:
   - Verify Firebase configuration files are properly set up
   - Check internet connection
   - Ensure Firebase services are enabled in console

3. **Build errors**:
   - Run `flutter clean` and rebuild
   - Ensure all dependencies are properly installed
   - Check Flutter version compatibility

## Support

For any issues or questions, please contact utsav.savani@gmail.com or create an issue in the repository.
