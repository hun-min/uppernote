# 설치 및 실행 가이드

## 1. Flutter 설치 확인
```bash
flutter --version
```

Flutter가 설치되어 있지 않다면 https://flutter.dev/docs/get-started/install 에서 설치

## 2. 의존성 설치
```bash
cd "c:\Users\hun\Resilio Sync\Sync\app\uppernote"
flutter pub get
```

## 3. 플랫폼별 실행

### Android
```bash
# 에뮬레이터 또는 실제 기기 연결 후
flutter run
```

### Windows
```bash
# Windows 지원 추가 (최초 1회)
flutter create --platforms=windows .

# 실행
flutter run -d windows
```

## 4. 빌드

### Android APK
```bash
flutter build apk --release
# 결과: build/app/outputs/flutter-apk/app-release.apk
```

### Windows EXE
```bash
flutter build windows --release
# 결과: build/windows/runner/Release/
```

## 5. Dropbox Access Token 발급

1. https://www.dropbox.com/developers/apps 접속
2. "Create app" 클릭
3. "Scoped access" 선택
4. "Full Dropbox" 선택
5. 앱 이름 입력 (예: UpperNote)
6. "Create app" 클릭
7. "Permissions" 탭에서 다음 권한 활성화:
   - files.metadata.write
   - files.metadata.read
   - files.content.write
   - files.content.read
8. "Settings" 탭에서 "Generated access token" 생성
9. 토큰 복사하여 앱에서 사용

## 6. Toggl API Token 발급

1. https://track.toggl.com/profile 접속
2. 하단의 "API Token" 섹션에서 토큰 확인
3. 토큰 복사하여 앱에서 사용

## 문제 해결

### sqflite 오류 (Windows)
Windows에서 sqflite 사용 시 `sqflite_common_ffi` 필요:
```bash
flutter pub add sqflite_common_ffi
```

그리고 `lib/main.dart`에 추가:
```dart
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const UpperNoteApp());
}
```
