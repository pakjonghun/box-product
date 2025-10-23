# 빠른 시작 가이드 ⚡

## 바로 실행하기 (5분 완성)

### 1단계: 앱 실행 (1분)

```bash
# 프로젝트 디렉토리로 이동
cd /Users/jeonghunbag/work/inventory_scanner_app

# 의존성 설치 (최초 1회만)
flutter pub get

# 앱 실행
flutter run
```

### 2단계: 앱 테스트 (4분)

#### ✅ 제품 리스트 확인 (1분)
- 앱이 열리면 10개의 제품 카드가 표시됩니다
- 스크롤하여 모든 제품 확인

#### ✅ 수량 변경 (1분)
1. 아무 제품 카드나 탭
2. 수량 입력 (예: 15)
3. '확인' 버튼 클릭
4. 카드의 수량이 변경되었는지 확인

#### ✅ 바코드 스캔 테스트 (2분)
1. 우측 하단 '바코드 스캔' 버튼 탭
2. 카메라 권한 허용
3. 이 바코드 번호를 온라인 생성기로 만들어 스캔:
   - **8801234567890** (나이키 에어맥스)
   - **8801234567891** (아디다스 슈퍼스타)
4. 제품 정보가 나타나면 수량 입력 및 저장

**바코드 생성 방법:**
- https://barcode.tec-it.com/en 접속
- 바코드 번호 입력
- 생성된 바코드를 스마트폰 화면에 표시하고 스캔

#### ✅ 초기화 기능 테스트 (30초)
1. 우측 상단 메뉴(⋮) 탭
2. '수량 초기화' 선택 → 모든 수량이 0이 됨
3. 다시 메뉴에서 '전체 초기화' 선택 → 원래 수량으로 복원

---

## 현재 설정

### ✅ Mock 모드 활성화됨
- 백엔드 없이 즉시 테스트 가능
- 10개의 샘플 제품 제공
- 모든 기능 작동

### 📱 지원 플랫폼
- ✅ Android
- ✅ iOS

### 📦 빌드 파일
- Android APK: `build/app/outputs/flutter-apk/app-debug.apk`

---

## 테스트 가능한 바코드 목록

스캔하여 테스트할 수 있는 바코드:

```
8801234567890 → 나이키 에어맥스 (270, 블랙)
8801234567891 → 아디다스 슈퍼스타 (265, 화이트)
8801234567892 → 뉴발란스 992 (275, 그레이)
8801234567893 → 컨버스 척테일러 (260, 블랙)
8801234567894 → 반스 올드스쿨 (270, 블랙/화이트)
8801234567895 → 푸마 스웨이드 (265, 네이비)
8801234567896 → 리복 클래식 (280, 화이트)
8801234567897 → 언더아머 호버 (275, 레드)
8801234567898 → 아식스 젤카야노 (270, 블루)
8801234567899 → 살로몬 스피드크로스 (285, 그린)
```

---

## 빌드하기

### Android APK
```bash
# Debug APK (테스트용)
flutter build apk --debug

# Release APK (배포용)
flutter build apk --release
```

### iOS
```bash
# Release 빌드
flutter build ios --release

# 그 다음 Xcode에서 Archive
open ios/Runner.xcworkspace
```

---

## 실제 백엔드 연결하기

백엔드가 준비되면:

1. **`lib/services/api_service.dart` 수정:**
```dart
static const bool useMockData = false;  // true → false로 변경
static const String baseUrl = 'https://your-api.com/api';  // 실제 URL 입력
```

2. **앱 재시작:**
```bash
flutter run
```

---

## 필요한 백엔드 API

| 메서드 | 엔드포인트 | 설명 |
|--------|-----------|------|
| GET | `/products` | 제품 리스트 |
| GET | `/products/barcode/:barcode` | 바코드 검색 |
| PUT | `/products/:id/quantity` | 수량 업데이트 |
| POST | `/products/reset-quantities` | 수량 초기화 |
| POST | `/products/reset-all` | 전체 초기화 |

**Product JSON 형식:**
```json
{
  "id": "string",
  "name": "string",
  "size": "string",
  "color": "string",
  "barcode": "string",
  "quantity": number
}
```

---

## 문제 해결

### 앱이 안 열릴 때
```bash
flutter clean
flutter pub get
flutter run
```

### 기기가 인식 안 될 때
```bash
flutter devices
```

### 로그 확인
```bash
flutter logs
```

---

## 더 많은 정보

- 📖 **상세 가이드**: `README_KO.md`
- 🔧 **Mock 모드 설명**: `MOCK_MODE_GUIDE.md`
- 📊 **프로젝트 요약**: `PROJECT_SUMMARY.md`

---

## 완료! 🎉

이제 앱이 작동합니다. 백엔드가 준비되면 위의 "실제 백엔드 연결하기" 섹션을 참고하세요.
