# 개발 환경 설정

## Flutter SDK
- **경로**: `c:\flutter\bin\flutter.bat`
- **Git 경로**: `C:\flutter\bin\mingit\cmd`
- **실행 명령**: `set PATH=C:\flutter\bin\mingit\cmd;%PATH% && c:\flutter\bin\flutter.bat run -d windows`

## 프로젝트 경로
- **워크스페이스**: `c:\Users\hun\Resilio Sync\Sync\app\uppernote`

## 실행 방법
```bash
cd "c:\Users\hun\Resilio Sync\Sync\app\uppernote"
set PATH=C:\flutter\bin\mingit\cmd;%PATH% && c:\flutter\bin\flutter.bat run -d windows
```

## 빌드 방법
### Windows
```bash
set PATH=C:\flutter\bin\mingit\cmd;%PATH% && c:\flutter\bin\flutter.bat build windows --release
```

### Android
```bash
set PATH=C:\flutter\bin\mingit\cmd;%PATH% && c:\flutter\bin\flutter.bat build apk --release
```

## 개발 도구
- OS: Windows
- IDE: VS Code (Amazon Q 플러그인)
- 데이터베이스: sqflite (로컬)
