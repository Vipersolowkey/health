$envFile = Join-Path $PSScriptRoot '.env.web'
if (-not (Test-Path $envFile)) {
  Write-Host '.env.web was not found. Create it and add OPENAI_API_KEY or GROQ_API_KEY.' -ForegroundColor Red
  exit 1
}

$envMap = @{}
Get-Content $envFile | ForEach-Object {
  $line = $_.Trim()
  if (-not $line -or $line.StartsWith('#')) { return }
  $parts = $line.Split('=', 2)
  if ($parts.Length -eq 2) {
    $envMap[$parts[0].Trim()] = $parts[1].Trim()
  }
}

$provider = $envMap['LLM_PROVIDER']
if (-not $provider) {
  if ($envMap['GROQ_API_KEY']) {
    $provider = 'groq'
  } else {
    $provider = 'openai'
  }
}

$openAiKey = $envMap['OPENAI_API_KEY']
$groqKey = $envMap['GROQ_API_KEY']
if ($provider -eq 'groq' -and -not $groqKey) {
  Write-Host 'Open .env.web and set GROQ_API_KEY before running this script.' -ForegroundColor Yellow
  exit 1
}
if ($provider -eq 'openai' -and -not $openAiKey) {
  Write-Host 'Open .env.web and set OPENAI_API_KEY before running this script.' -ForegroundColor Yellow
  exit 1
}

$model = $envMap['LLM_MODEL']
if (-not $model) {
  if ($provider -eq 'groq') {
    $model = 'llama-3.3-70b-versatile'
  } else {
    $model = 'gpt-5-mini'
  }
}

Write-Host "Warning: This script injects a $provider API key directly into a Flutter web build." -ForegroundColor Yellow
Write-Host 'This is for local testing only and is not safe for production.' -ForegroundColor Yellow

flutter run -d chrome `
  --dart-define=USE_MOCK_SERVICES=false `
  --dart-define=FIREBASE_API_KEY=AIzaSyCBunPTV24k9rz2ln5Ih2eFOKN_hLdU6Wo `
  --dart-define=FIREBASE_APP_ID=1:26510180360:web:64a057cecc75baf8ca51bd `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=26510180360 `
  --dart-define=FIREBASE_PROJECT_ID=y-te-a29ef `
  --dart-define=FIREBASE_AUTH_DOMAIN=y-te-a29ef.firebaseapp.com `
  --dart-define=FIREBASE_STORAGE_BUCKET=y-te-a29ef.firebasestorage.app `
  --dart-define=FIREBASE_IOS_BUNDLE_ID=com.example.smartHealthAssistant `
  --dart-define=FUNCTIONS_REGION=us-central1 `
  --dart-define=LLM_PROVIDER=$provider `
  --dart-define=OPENAI_API_KEY=$openAiKey `
  --dart-define=GROQ_API_KEY=$groqKey `
  --dart-define=LLM_MODEL=$model
