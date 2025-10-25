# UpperNote 프로젝트 컨텍스트

## 중요 문서 참조
- **변경 이력**: `CHANGELOG.md` 파일을 참조하여 최근 변경사항 확인
- **구현 상세**: `IMPLEMENTATION_NOTES.md` 파일을 참조하여 구현 방식 이해
- **프로젝트 개요**: `README.md` 파일 참조

## 코드 수정 시 규칙
1. 변경사항이 있으면 `CHANGELOG.md`에 기록
2. 복잡한 구현은 `IMPLEMENTATION_NOTES.md`에 상세 설명 추가
3. 최소한의 코드로 구현 (MINIMAL code principle)

## 현재 아키텍처
- **체크박스별 타이머**: 라인 번호 기반 ID (`noteId_line_N`)
- **메타데이터 저장**: content에 `---METADATA---` 구분자로 JSON 저장
- **기본함 고정**: id='inbox'인 노트는 항상 맨 위
- **시간 포맷**: 초 단위 표시 (예: 5m 30s)

## 주요 파일
- `lib/screens/home_screen.dart`: 메인 화면, 타이머 로직
- `lib/models/note.dart`: 노트 모델
- `lib/models/task.dart`: 태스크 모델
- `lib/widgets/calendar_view.dart`: 캘린더 뷰

## 알려진 제한사항
- 라인 추가/삭제 시 타이머 ID 변경 가능
- 메타데이터가 content에 포함됨
- Toggl 연동은 체크박스별로 미분리

## 개발 환경
- Flutter (Windows/Android)
- sqflite (로컬 DB)
- 단축키: Ctrl+Space (체크박스 토글), Ctrl+Shift+D (날짜)
