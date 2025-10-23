# 재고 관리 스캐너 앱 프로젝트 요약

## 프로젝트 개요

Flutter로 개발된 재고 관리 모바일 애플리케이션입니다. 바코드 스캔을 통해 제품을 검색하고 수량을 관리할 수 있는 간단하고 직관적인 앱입니다.

## 완료된 작업

### ✅ 1. 프로젝트 초기화
- Flutter 프로젝트 생성 완료
- 필요한 패키지 설치:
  - `mobile_scanner` (바코드 스캔)
  - `http` (API 통신)
  - `provider` (상태 관리)
  - `shared_preferences` (로컬 저장소)

### ✅ 2. 프로젝트 구조 구성
```
lib/
├── main.dart
├── models/
│   └── product.dart
├── services/
│   └── api_service.dart
├── providers/
│   └── product_provider.dart
├── screens/
│   ├── product_list_screen.dart
│   └── barcode_scanner_screen.dart
└── widgets/
    └── product_card.dart
```

### ✅ 3. 핵심 기능 구현

#### 1) 제품 리스트 화면 (`product_list_screen.dart`)
- 백엔드에서 제품 목록을 가져와 큰 카드 형태로 표시
- Pull-to-refresh로 목록 새로고침
- 각 카드 탭으로 수량 입력 가능
- 로딩 상태, 에러 상태, 빈 상태 처리
- 우측 상단 메뉴에서:
  - **수량 초기화**: 모든 제품 수량을 0으로 초기화
  - **전체 초기화**: 모든 데이터 완전 초기화

#### 2) 제품 카드 위젯 (`product_card.dart`)
- 제품 정보를 큰 카드 형태로 표시:
  - 제품 이름 (큰 글씨)
  - 사이즈 (아이콘 포함)
  - 색상 (아이콘 포함)
  - 바코드 번호
  - 현재 수량 (강조 표시)
- 카드 탭으로 수량 입력 다이얼로그 열기
- 수량에 따른 시각적 피드백 (색상 변경)

#### 3) 바코드 스캔 화면 (`barcode_scanner_screen.dart`)
- 실시간 바코드 스캔
- 스캔된 제품 정보 표시:
  - 제품 이름
  - 사이즈
  - 색상
  - 바코드 번호
- 수량 입력 및 저장
- 카메라 제어:
  - 플래시 토글
  - 카메라 전환 (전/후면)
- 스캔 가이드 표시
- 중복 스캔 방지 (3초 쿨다운)

#### 4) API 서비스 레이어 (`api_service.dart`)
구현된 API 메서드:
- `getProducts()`: 제품 리스트 조회
- `getProductByBarcode(barcode)`: 바코드로 제품 검색
- `updateProductQuantity(productId, quantity)`: 제품 수량 업데이트
- `resetAllQuantities()`: 모든 제품 수량 초기화
- `resetAllData()`: 모든 데이터 초기화

#### 5) 상태 관리 (`product_provider.dart`)
Provider 패턴으로 앱 전체 상태 관리:
- 제품 목록 상태
- 로딩 상태
- 에러 메시지
- 로컬 및 서버 동기화

### ✅ 4. 플랫폼 설정

#### Android 설정
- `AndroidManifest.xml`에 권한 추가:
  - 카메라 권한
  - 인터넷 권한
- 최소 SDK: Flutter 기본값
- 빌드 설정 완료

#### iOS 설정
- `Info.plist`에 권한 추가:
  - `NSCameraUsageDescription`: 카메라 사용 설명
- 빌드 설정 완료

### ✅ 5. 빌드 테스트
- Android Debug APK 빌드 성공 ✓
- 빌드 파일 위치: `build/app/outputs/flutter-apk/app-debug.apk`
- 파일 크기: 98MB

## 필요한 백엔드 API

앱을 완전히 작동시키려면 다음 API 엔드포인트가 필요합니다:

### API 설정
`lib/services/api_service.dart` 파일의 `baseUrl`을 수정하세요:
```dart
static const String baseUrl = 'https://your-api-url.com/api';
```

### 필수 엔드포인트

1. **GET `/products`**
   - 전체 제품 리스트 반환
   - 응답: `Product[]` 배열

2. **GET `/products/barcode/:barcode`**
   - 바코드로 제품 검색
   - 응답: 단일 `Product` 객체 또는 404

3. **PUT `/products/:id/quantity`**
   - 제품 수량 업데이트
   - Body: `{ "quantity": number }`
   - 응답: 성공 상태

4. **POST `/products/reset-quantities`**
   - 모든 제품 수량을 0으로 초기화
   - 응답: 성공 상태

5. **POST `/products/reset-all`**
   - 모든 데이터 초기화
   - 응답: 성공 상태

### Product 데이터 모델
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

## 빌드 방법

### Android

#### Debug APK
```bash
flutter build apk --debug
```
출력: `build/app/outputs/flutter-apk/app-debug.apk`

#### Release APK
```bash
flutter build apk --release
```
출력: `build/app/outputs/flutter-apk/app-release.apk`

#### Release APK (ABI별 분할)
```bash
flutter build apk --split-per-abi --release
```
출력:
- `app-armeabi-v7a-release.apk`
- `app-arm64-v8a-release.apk`
- `app-x86_64-release.apk`

#### App Bundle (Google Play)
```bash
flutter build appbundle --release
```
출력: `build/app/outputs/bundle/release/app-release.aab`

### iOS

#### Debug
```bash
flutter build ios --debug
```

#### Release
```bash
flutter build ios --release
```

그 다음:
1. Xcode에서 `ios/Runner.xcworkspace` 열기
2. Signing & Capabilities 설정
3. Product > Archive로 IPA 생성

## 테스트 방법

### 1. 시뮬레이터/에뮬레이터에서 실행
```bash
flutter run
```

### 2. 연결된 실제 기기에서 실행
```bash
flutter devices        # 사용 가능한 기기 목록
flutter run -d [device-id]
```

### 3. 핫 리로드
- 코드 수정 후 `r` 키를 눌러 핫 리로드
- 전체 재시작은 `R` 키

## 주요 특징

### 사용자 경험
- ✅ 직관적인 큰 카드 형태의 제품 리스트
- ✅ 원터치 바코드 스캔
- ✅ 실시간 수량 업데이트
- ✅ Pull-to-refresh로 데이터 새로고침
- ✅ 로딩 및 에러 상태 표시
- ✅ 빈 상태 안내 메시지

### 개발자 경험
- ✅ 명확한 프로젝트 구조
- ✅ Provider 패턴으로 상태 관리
- ✅ 재사용 가능한 위젯
- ✅ API 레이어 분리
- ✅ 에러 처리 완비
- ✅ 코드 주석 포함

## 향후 개선 가능 사항

### 기능 추가
- [ ] 오프라인 모드 지원
- [ ] 제품 검색 기능
- [ ] 수량 변경 이력 보기
- [ ] 여러 제품 일괄 업데이트
- [ ] 제품 필터링 및 정렬

### UI/UX 개선
- [ ] 다크 모드 지원
- [ ] 애니메이션 추가
- [ ] 제스처 지원 (스와이프 등)
- [ ] 제품 이미지 표시

### 성능 최적화
- [ ] 이미지 캐싱
- [ ] 페이지네이션
- [ ] 백그라운드 동기화

### 보안
- [ ] API 인증 토큰
- [ ] HTTPS 강제
- [ ] 데이터 암호화

## 파일 위치 요약

```
프로젝트 루트: /Users/jeonghunbag/work/inventory_scanner_app

주요 파일:
- Android APK: build/app/outputs/flutter-apk/app-debug.apk
- iOS 빌드: build/ios/iphoneos/Runner.app
- 소스 코드: lib/
- 문서: README_KO.md, PROJECT_SUMMARY.md
```

## 의존성 버전

```yaml
- Flutter: 3.32.8
- Dart: 3.8.1
- mobile_scanner: ^5.2.3
- http: ^1.2.2
- provider: ^6.1.2
- shared_preferences: ^2.3.3
```

## 프로젝트 통계

- **총 Dart 파일**: 7개
- **총 코드 라인**: ~1,500줄
- **화면 수**: 2개
- **위젯 수**: 1개
- **API 메서드**: 5개
- **빌드 시간**: ~97초 (안드로이드)

## 참고 사항

1. **백엔드 URL 설정 필수**: `lib/services/api_service.dart`에서 실제 백엔드 URL로 변경해야 합니다.

2. **권한 필요**: 앱 첫 실행 시 카메라 권한을 사용자에게 요청합니다.

3. **네트워크 필요**: 모든 데이터는 백엔드에서 가져오므로 인터넷 연결이 필요합니다.

4. **테스트 데이터**: 백엔드에 최소 1개 이상의 제품 데이터가 있어야 앱이 정상 작동합니다.

## 지원

추가 질문이나 문제가 있으면 README_KO.md 파일을 참고하세요.
