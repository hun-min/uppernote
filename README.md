# UpperNote

텍스트 + 할일 마크다운 + Dropbox 자동백업 + Toggl 시간 추적 앱

## 기능

- **마크다운 노트**: 텍스트 작성 및 마크다운 미리보기
- **할일 체크박스**: `- [ ]` 문법으로 할일 관리
- **들여쓰기**: 계층적 노트 작성 지원
- **타이머**: 노트별 목표 시간 설정 및 실제 작업 시간 추적
- **Toggl 연동**: 타이머 시작/정지 시 Toggl과 자동 동기화
- **Dropbox 백업**: 앱 시작 시 자동 백업/복원, 토큰 만료 시 재연결

## 설치

### Android
```bash
flutter build apk --release
```

### Windows
```bash
flutter build windows --release
```

## 설정

### Dropbox 연동
1. 홈 화면 상단의 클라우드 아이콘 클릭
2. Dropbox Access Token 입력
3. 앱 시작 시 자동으로 백업/복원됨

### Toggl 연동
1. 노트 편집 화면 상단의 시계 아이콘 클릭
2. Toggl API Token 입력
3. 타이머 시작/정지 시 Toggl과 동기화

## 사용법

### 노트 작성
- 제목과 내용 입력
- 예상 시간(분) 설정
- 체크박스 버튼으로 할일 추가: `- [ ] 할일`
- 들여쓰기/내어쓰기 버튼으로 계층 구조 생성

### 타이머
- 예상 시간 입력 시 타이머 위젯 표시
- 재생 버튼: Toggl 타이머 시작
- 정지 버튼: Toggl 타이머 종료 및 실제 시간 기록

### 마크다운
- 미리보기 아이콘으로 렌더링된 마크다운 확인
- 편집 아이콘으로 편집 모드 전환

## 의존성

- flutter_markdown: 마크다운 렌더링
- sqflite: 로컬 데이터베이스
- shared_preferences: 설정 저장
- http: Dropbox/Toggl API 통신
