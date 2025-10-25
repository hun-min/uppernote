# UpperNote 변경 이력

## 2025-01-25 빌드 실패 및 복구

### 문제 발생
- Visual Studio CMake 빌드 에러 발생
- 원인: windows 폴더를 잘못 교체하여 프로젝트 손상
- 결과: 2시간 소요 (불필요한 Visual Studio 재설치 포함)

### 복구 방법
```bash
# windows 폴더 재생성
rmdir /s /q windows
flutter create --platforms=windows .
flutter run -d windows
```

### 교훈
- 중요 폴더 수정 전 반드시 백업
- 최소한의 조치부터 시도 (flutter clean → pub get)
- 에러 메시지 정확히 분석 후 조치

---

## 2024-12-20 업데이트

### 1. 목표 시간 입력 개선
- **변경 전**: 초 단위로만 입력
- **변경 후**: 시/분/초로 구분하여 입력
- **파일**: lib/screens/home_screen.dart

### 2. 플레이 버튼 위치 조정
- **변경 전**: 하단 바 오른쪽 끝에 위치
- **변경 후**: 목표 시간 버튼 바로 옆으로 이동
- **파일**: lib/screens/home_screen.dart

### 3. 캘린더 타입 에러 수정
- **문제**: type '() => List<dynamic>' is not a subtype of type '() => List<String>'
- **해결**: 타입 캐스팅 추가 (as Map<String, List<String>>)
- **파일**: lib/widgets/calendar_view.dart

### 4. 체크박스별 목표 시간 실시간 업데이트
- **문제**: 커서 이동 시 목표 시간이 변경되지 않음
- **해결**: TextField에 onTap, onChanged 리스너 추가하여 setState 호출
- **파일**: lib/screens/home_screen.dart

### 5. 캘린더 UI 개선
- **변경 전**: 큰 캘린더, 클릭 시 팝업으로 할일 표시
- **변경 후**: 
  - 캘린더 크기 축소 (height: 280)
  - 하단에 할일 목록/타임라인 표시
  - 날짜 클릭 시 하단에 해당 날짜 할일 표시
  - 날짜 선택 안하면 타임라인 표시 (모든 날짜 순서대로)
- **파일**: lib/widgets/calendar_view.dart

## 2024-01-XX 주요 업데이트

### 1. 체크박스별 타이머 시스템
- **변경 전**: 리스트(노트)별로 목표/실제 시간 관리
- **변경 후**: 각 체크박스(할일)별로 독립적인 타이머 관리
- **구현 방식**: 
  - 새로운 Task 모델 생성 (`lib/models/task.dart`)
  - 노트 content에 메타데이터 저장 (`---METADATA---` 구분자 사용)
  - 각 라인별 고유 ID로 타이머 데이터 관리

### 2. 하단 레이아웃 심플화
- **변경 전**: 2줄 레이아웃 (버튼들 / 타이머 정보)
- **변경 후**: 1줄 심플 레이아웃
- **구성**:
  ```
  [체크박스] [들여쓰기] [내어쓰기] [날짜] | [목표: 0s] | 실제: 0s [실시간: 0s] [▶/■]
  ```
- **기능**:
  - 목표시간 버튼 클릭 → 다이얼로그로 초 단위 입력
  - 실제 시간 초 단위 표시 (예: 5m 30s, 1h 2m 15s)
  - 타이머 실행 중 실시간 카운터 표시

### 3. 리스트 순서 고정
- **변경 전**: ReorderableListView로 드래그 가능, 클릭 시 맨 위로 이동
- **변경 후**: 일반 ListView로 변경, 순서 고정
- **기본함**: 항상 맨 위에 고정 (id: 'inbox')

### 4. 휴지통 아이콘 개선
- **변경 전**: 항상 표시
- **변경 후**: 마우스 hover 시에만 표시
- **구현**: _DeleteButton 위젯 (MouseRegion + AnimatedOpacity)

### 5. 체크박스 토글 수정
- **단축키**: Ctrl + Space
- **동작**: ☐ ↔ ☑ 토글
- **자동 저장**: 토글 시 자동으로 메타데이터 포함하여 저장

### 6. 캘린더 뷰 개선
- **날짜 선택**: 드롭다운 메뉴로 변경 (24개월 범위)
- **할일 통계**: 각 날짜에 "완료/전체" 숫자 표시 (예: 3/5)
- **데이터 구조**: 
  ```dart
  {
    'tasks': Map<String, List<String>>,
    'total': int,
    'completed': int
  }
  ```

## 파일 변경 내역

### 새로 생성된 파일
- `lib/models/task.dart` - 체크박스별 타이머 관리 모델

### 수정된 파일
1. **lib/models/note.dart**
   - `estimatedMinutes`, `actualMinutes` 필드 추가
   - copyWith 메서드 업데이트

2. **lib/screens/home_screen.dart**
   - 체크박스별 타이머 시스템 구현
   - 메타데이터 저장/로드 로직 추가
   - 하단 레이아웃 1줄로 심플화
   - ListView로 변경 (순서 고정)
   - _DeleteButton 위젯 추가
   - 시간 포맷팅 함수 추가 (_formatTime)

3. **lib/widgets/calendar_view.dart**
   - PopupMenuButton으로 날짜 선택 변경
   - 완료/전체 할일 숫자 표시
   - _getTasksByDate 반환 타입 변경

## 데이터 구조

### 노트 Content 형식
```
실제 노트 내용
☐ 할일 1
☑ 완료된 할일
---METADATA---
{"inbox_line_0":{"estimated":300,"actual":150},"inbox_line_1":{"estimated":600,"actual":0}}
```

### Task Timer 데이터
```dart
Map<String, Map<String, dynamic>> {
  'noteId_line_lineNumber': {
    'estimated': int,  // 목표 시간 (초)
    'actual': int,     // 실제 시간 (초)
  }
}
```

## 주요 함수

### home_screen.dart
- `_getCurrentTaskId()` - 현재 커서 위치의 태스크 ID 반환
- `_getCurrentTaskData()` - 현재 태스크의 타이머 데이터 반환
- `_loadTaskTimers()` - 노트에서 메타데이터 로드
- `_saveTaskTimers()` - 메타데이터 저장
- `_startTimer()` - 타이머 시작
- `_stopTimer()` - 타이머 정지 및 저장
- `_setEstimatedTime()` - 목표 시간 설정 다이얼로그
- `_formatTime(int seconds)` - 시간 포맷팅 (예: "5m 30s")

## 단축키

- `Ctrl + Shift + D` - 날짜 삽입
- `Tab` - 들여쓰기
- `Shift + Tab` - 내어쓰기
- `Alt + ↑/↓` - 라인 이동
- `Ctrl + Space` - 체크박스 토글

## 알려진 이슈 및 개선 사항

### 현재 제한사항
1. 메타데이터가 노트 content에 포함되어 저장됨
2. 라인 번호 기반 ID로 인해 라인 추가/삭제 시 ID 변경 가능
3. Toggl 연동은 아직 체크박스별로 분리되지 않음

### 향후 개선 계획
1. 별도 테이블로 타이머 데이터 관리
2. 체크박스별 고유 UUID 부여
3. 안드로이드 키보드 대응 (하단 레이아웃 자동 올라가기)
4. Toggl 체크박스별 연동
5. 타이머 히스토리 조회 기능

## 기술 스택
- Flutter
- sqflite (로컬 DB)
- shared_preferences (설정)
- intl (날짜 포맷)
- http (Dropbox/Toggl API)
