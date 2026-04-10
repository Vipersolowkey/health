$env:USE_MOCK_SERVICES='false'
flutter run `
  --dart-define=USE_MOCK_SERVICES=false `
  --dart-define=FIREBASE_API_KEY=AIzaSyCBunPTV24k9rz2ln5Ih2eFOKN_hLdU6Wo `
  --dart-define=FIREBASE_APP_ID=1:26510180360:web:64a057cecc75baf8ca51bd `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=26510180360 `
  --dart-define=FIREBASE_PROJECT_ID=y-te-a29ef `
  --dart-define=FIREBASE_AUTH_DOMAIN=y-te-a29ef.firebaseapp.com `
  --dart-define=FIREBASE_STORAGE_BUCKET=y-te-a29ef.firebasestorage.app `
  --dart-define=FIREBASE_IOS_BUNDLE_ID=com.example.smartHealthAssistant `
  --dart-define=FUNCTIONS_REGION=us-central1
