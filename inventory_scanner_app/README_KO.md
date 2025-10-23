# 재고 관리 스캐너 앱

Flutter 기반의 재고 관리 애플리케이션입니다. 바코드 스캔을 통해 제품을 검색하고 수량을 관리할 수 있습니다.

## 주요 기능

1. **제품 리스트 보기**: 백엔드에 등록된 제품을 큰 카드 형태로 표시
2. **바코드 스캔**: 바코드를 스캔하여 제품 검색 및 수량 입력
3. **수량 초기화**: 모든 제품의 수량을 0으로 초기화
4. **데이터 초기화**: 모든 데이터 완전 초기화

## 기술 스택

- **Framework**: Flutter 3.32.8
- **언어**: Dart 3.8.1
- **상태관리**: Provider
- **바코드 스캔**: mobile_scanner
- **HTTP 통신**: http
- **로컬 저장소**: shared_preferences

## 프로젝트 구조

```
lib/
├── main.dart                 # 앱 진입점
├── models/
│   └── product.dart          # 제품 데이터 모델
├── services/
│   └── api_service.dart      # API 통신 레이어
├── providers/
│   └── product_provider.dart # 상태 관리
├── screens/
│   ├── product_list_screen.dart    # 제품 리스트 화면
│   └── barcode_scanner_screen.dart # 바코드 스캔 화면
└── widgets/
    └── product_card.dart     # 제품 카드 위젯
```

## 백엔드 API 설정

`lib/services/api_service.dart` 파일에서 백엔드 URL을 설정하세요:

```dart
static const String baseUrl = 'https://your-api-url.com/api';
```

## 필요한 API 엔드포인트

백엔드에서 다음 API를 제공해야 합니다:

1. **GET** `/products` - 제품 리스트 조회
2. **GET** `/products/barcode/:barcode` - 바코드로 제품 검색
3. **PUT** `/products/:id/quantity` - 제품 수량 업데이트
4. **POST** `/products/reset-quantities` - 모든 제품 수량 초기화
5. **POST** `/products/reset-all` - 모든 데이터 초기화

### API 응답 형식

**제품 객체:**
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

## 설치 및 실행

### 1. 사전 요구사항

- Flutter SDK 3.0 이상
- Android Studio / Xcode
- Android SDK (Android 빌드 시)
- Xcode 14+ (iOS 빌드 시)

### 2. 의존성 설치

```bash
flutter pub get
```

### 3. 개발 모드 실행

```bash
flutter run
```

## 빌드 방법

### Android APK 빌드

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Split APK (ABI별)
flutter build apk --split-per-abi --release
```

빌드 파일 위치: `build/app/outputs/flutter-apk/`

### Android App Bundle 빌드 (Google Play)

```bash
flutter build appbundle --release
```

빌드 파일 위치: `build/app/outputs/bundle/release/`

### iOS 빌드

```bash
# Debug 빌드
flutter build ios --debug

# Release 빌드
flutter build ios --release
```

Xcode에서 추가 작업:
1. `ios/Runner.xcworkspace` 파일을 Xcode에서 열기
2. Signing & Capabilities 설정
3. Archive를 통해 IPA 생성

빌드 파일 위치: `build/ios/iphoneos/`

### 빌드 파일 찾기

```bash
# Android
find build/app/outputs -name "*.apk" -o -name "*.aab"

# iOS
find build/ios -name "*.app"
```

## 권한 설정

### Android

`android/app/src/main/AndroidManifest.xml`에 이미 다음 권한이 추가되어 있습니다:
- 카메라 권한 (바코드 스캔)
- 인터넷 권한 (API 통신)

### iOS

`ios/Runner/Info.plist`에 이미 다음 권한이 추가되어 있습니다:
- NSCameraUsageDescription (카메라 사용 설명)

## 주요 화면

### 1. 제품 리스트 화면
- 백엔드에서 제품 목록을 가져와 큰 카드 형태로 표시
- 각 카드를 탭하여 수량 입력 가능
- Pull-to-refresh로 목록 새로고침
- 우측 상단 메뉴에서 초기화 기능 접근

### 2. 바코드 스캔 화면
- 카메라를 통해 바코드 스캔
- 스캔된 제품 정보 표시 (이름, 사이즈, 색상)
- 수량 입력 및 저장
- 플래시 및 카메라 전환 기능

## 개발 가이드

### 새로운 기능 추가

1. **모델 수정**: `lib/models/` 에서 데이터 구조 정의
2. **API 추가**: `lib/services/api_service.dart`에 API 메서드 추가
3. **상태 관리**: `lib/providers/`에서 비즈니스 로직 구현
4. **UI 구현**: `lib/screens/` 또는 `lib/widgets/`에서 UI 작성

### 디버깅

```bash
# 디버그 로그 확인
flutter logs

# 특정 기기에서 실행
flutter devices
flutter run -d <device-id>
```

## 문제 해결

### 카메라 권한 문제
- Android: 설정 > 앱 > 권한에서 카메라 권한 확인
- iOS: 설정 > 개인정보 보호 > 카메라에서 앱 권한 확인

### 빌드 오류
```bash
# 캐시 정리
flutter clean
flutter pub get

# 의존성 업그레이드
flutter pub upgrade
```

### API 연결 문제
- `lib/services/api_service.dart`에서 baseUrl 확인
- 네트워크 연결 상태 확인
- 백엔드 서버 상태 확인

## 라이선스

MIT License

## 지원

문제가 발생하면 Issue를 등록해주세요.
