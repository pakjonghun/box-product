# 재고 스캐너 앱 API 문서

## 개요

이 문서는 Flutter 재고 스캐너 앱에서 필요로 하는 백엔드 API의 명세를 정의합니다.

### 기본 정보

- **Base URL**: `https://your-api-url.com/api`
- **Content-Type**: `application/json`
- **인증**: 필요 시 추가 (현재 미구현)
- **페이지네이션**: 불필요 (제품/박스 각 100개 미만 예상)

### 데이터 모델

앱에서 사용하는 핵심 데이터 모델입니다.

---

## 1. 제품 (Product) API

### 1.1. 제품 목록 조회

전체 제품 목록을 조회합니다.

#### Request

```http
GET /products
```

**Headers:**
```
Content-Type: application/json
```

**Query Parameters:** 없음

#### Response

**Success (200 OK)**

```typescript
{
  // Response Body: Product[]
}
```

**Product 인터페이스:**
```typescript
interface Product {
  id: string;              // 제품 고유 ID
  name: string;            // 제품명
  size: string;            // 사이즈 (예: "270", "265")
  color: string;           // 색상 (예: "블랙", "화이트")
  barcode: string;         // 바코드 번호 (고유값)
  quantity: number;        // 원본 재고 수량 (API에서 관리, 읽기 전용)
  realStock: number;       // 실제 재고 수량 (바코드 스캔으로 측정, 앱에서 관리)
  imagePath?: string;      // 제품 이미지 경로 (옵션, 앱 로컬 저장용)
}
```

**예시:**
```json
[
  {
    "id": "1",
    "name": "나이키 에어맥스",
    "size": "270",
    "color": "블랙",
    "barcode": "8801234567890",
    "quantity": 5,
    "realStock": 0,
    "imagePath": null
  },
  {
    "id": "2",
    "name": "아디다스 슈퍼스타",
    "size": "265",
    "color": "화이트",
    "barcode": "8801234567891",
    "quantity": 3,
    "realStock": 3,
    "imagePath": null
  }
]
```

**Error Responses:**

- `500 Internal Server Error`: 서버 오류

---

### 1.2. 바코드로 제품 검색

바코드 번호로 특정 제품을 검색합니다.

#### Request

```http
GET /products/barcode/{barcode}
```

**Path Parameters:**
- `barcode` (string, required): 검색할 바코드 번호

**Headers:**
```
Content-Type: application/json
```

**예시:**
```
GET /products/barcode/8801234567890
```

#### Response

**Success (200 OK)**

```typescript
{
  // Response Body: Product
}
```

**Product 인터페이스:**
```typescript
interface Product {
  id: string;
  name: string;
  size: string;
  color: string;
  barcode: string;
  quantity: number;
  realStock: number;
  imagePath?: string;
}
```

**예시:**
```json
{
  "id": "1",
  "name": "나이키 에어맥스",
  "size": "270",
  "color": "블랙",
  "barcode": "8801234567890",
  "quantity": 5,
  "realStock": 2,
  "imagePath": null
}
```

**Error Responses:**

- `404 Not Found`: 해당 바코드의 제품이 존재하지 않음
  ```json
  {
    "error": "Product not found"
  }
  ```
- `500 Internal Server Error`: 서버 오류

---

### 1.3. 제품 정보 업데이트

특정 제품의 정보를 업데이트합니다. 주로 이미지 URL을 업데이트하는 데 사용됩니다.

> **참고**: 이미지를 변경하려면 먼저 `POST /images/upload`로 이미지를 업로드한 후, 반환된 URL을 이 API에 전달합니다.

#### Request

```http
PATCH /products/{productId}
```

**Path Parameters:**
- `productId` (string, required): 업데이트할 제품의 ID

**Headers:**
```
Content-Type: application/json
```

**Body:**
```typescript
interface ProductUpdateRequest {
  imagePath?: string;    // 제품 이미지 URL (S3에 업로드된 이미지 URL)
}
```

**예시:**
```json
{
  "imagePath": "https://your-bucket.s3.amazonaws.com/images/products/1234567890_product.jpg"
}
```

#### Response

**Success (200 OK)**

```typescript
{
  // Response Body: Product
}
```

**Product 인터페이스:**
```typescript
interface Product {
  id: string;
  name: string;
  size: string;
  color: string;
  barcode: string;
  quantity: number;
  realStock: number;
  imagePath?: string;    // 업데이트된 이미지 URL
}
```

**예시:**
```json
{
  "id": "1",
  "name": "나이키 에어맥스",
  "size": "270",
  "color": "블랙",
  "barcode": "8801234567890",
  "quantity": 5,
  "realStock": 2,
  "imagePath": "https://your-bucket.s3.amazonaws.com/images/products/1234567890_product.jpg"
}
```

**참고사항:**
- `imagePath`를 `null` 또는 빈 문자열로 전달하면 이미지가 제거됩니다
- 다른 필드(`name`, `size`, `color`, `barcode`, `quantity`)는 이 API로 수정할 수 없습니다
- `realStock`은 앱에서 로컬로 관리하므로 이 API로 업데이트하지 않습니다

**Error Responses:**

- `404 Not Found`: 해당 ID의 제품이 존재하지 않음
  ```json
  {
    "success": false,
    "error": "Product not found"
  }
  ```
- `400 Bad Request`: 잘못된 요청 데이터
  ```json
  {
    "success": false,
    "error": "Invalid image URL format"
  }
  ```
- `500 Internal Server Error`: 서버 오류

---

### 1.4. 제품 수량 초기화

모든 제품의 `realStock` 값을 0으로 초기화합니다.

> **참고**: `quantity`는 변경되지 않으며, `realStock`만 0으로 초기화됩니다.

#### Request

```http
POST /products/reset-quantities
```

**Headers:**
```
Content-Type: application/json
```

**Body:** 없음

#### Response

**Success (200 OK)**

```json
{
  "success": true,
  "message": "모든 제품의 실제 재고가 초기화되었습니다"
}
```

**Error Responses:**

- `500 Internal Server Error`: 서버 오류
  ```json
  {
    "success": false,
    "error": "Failed to reset quantities"
  }
  ```

---

### 1.5. 제품 데이터 전체 초기화

모든 제품 데이터를 초기화합니다 (`realStock`을 0으로 설정).

> **주의**: 이 작업은 되돌릴 수 없습니다.

#### Request

```http
POST /products/reset-all
```

**Headers:**
```
Content-Type: application/json
```

**Body:** 없음

#### Response

**Success (200 OK)**

```json
{
  "success": true,
  "message": "모든 제품 데이터가 초기화되었습니다"
}
```

**Error Responses:**

- `500 Internal Server Error`: 서버 오류
  ```json
  {
    "success": false,
    "error": "Failed to reset all data"
  }
  ```

---

### 1.6. 제품 이미지 URL 목록 조회

다운로드 가능한 제품 이미지 URL 목록을 조회합니다.

> **참고**: 앱에서 "제품 이미지 다운로드" 메뉴 선택 시 호출됩니다.

#### Request

```http
GET /products/images
```

**Headers:**
```
Content-Type: application/json
```

#### Response

**Success (200 OK)**

```typescript
{
  // Response Body: string[]
}
```

**예시:**
```json
[
  "https://example.com/images/product1.jpg",
  "https://example.com/images/product2.jpg",
  "https://example.com/images/product3.jpg",
  "https://example.com/images/product4.jpg",
  "https://example.com/images/product5.jpg"
]
```

**참고사항:**
- 반환된 URL은 공개적으로 접근 가능한 이미지 URL이어야 합니다
- 앱은 이 URL에서 이미지를 다운로드하여 기기 갤러리에 저장합니다
- 이미지 형식: JPG, PNG 권장
- 권장 해상도: 400x400px 이상

**Error Responses:**

- `500 Internal Server Error`: 서버 오류

---

## 2. 박스 (Box) API

### 2.1. 박스 목록 조회

전체 박스 목록을 조회합니다.

> **참고**: 현재 앱에서는 Mock 데이터를 사용 중이지만, 실제 API 구현 시 이 엔드포인트가 필요합니다.

#### Request

```http
GET /boxes
```

**Headers:**
```
Content-Type: application/json
```

#### Response

**Success (200 OK)**

```typescript
{
  // Response Body: Box[]
}
```

**Box 인터페이스:**
```typescript
interface Box {
  id: string;              // 박스 고유 ID
  number: number;          // 박스 번호 (1부터 시작하는 정수)
  imagePath?: string;      // 박스 이미지 경로 (옵션, 앱 로컬 저장용)
}
```

**예시:**
```json
[
  {
    "id": "box_1",
    "number": 1,
    "imagePath": null
  },
  {
    "id": "box_2",
    "number": 2,
    "imagePath": null
  },
  {
    "id": "box_3",
    "number": 3,
    "imagePath": "/path/to/image.jpg"
  }
]
```

**참고사항:**
- 박스는 `number` 필드로 구분되며, 1부터 시작하는 정수입니다
- 앱에서는 "1번 박스", "2번 박스" 형태로 표시됩니다
- 박스는 번호순으로 정렬되어 반환되어야 합니다

**Error Responses:**

- `500 Internal Server Error`: 서버 오류

---

### 2.2. 박스 추가

새로운 박스를 추가합니다.

> **참고**: 박스 번호는 서버에서 자동으로 할당됩니다 (현재 최대 번호 + 1).

#### Request

```http
POST /boxes
```

**Headers:**
```
Content-Type: application/json
```

**Body:** 없음

#### Response

**Success (201 Created)**

```typescript
{
  // Response Body: Box
}
```

**Box 인터페이스:**
```typescript
interface Box {
  id: string;
  number: number;
  imagePath?: string;
}
```

**예시:**
```json
{
  "id": "box_11",
  "number": 11,
  "imagePath": null
}
```

**참고사항:**
- 서버는 현재 존재하는 박스 중 가장 큰 번호를 찾아 +1한 값을 새 박스의 번호로 할당합니다
- 박스가 하나도 없으면 1번부터 시작합니다
- ID는 서버에서 생성합니다 (예: "box_{number}")

**Error Responses:**

- `500 Internal Server Error`: 서버 오류
  ```json
  {
    "success": false,
    "error": "Failed to create box"
  }
  ```

---

### 2.3. 박스 정보 업데이트

특정 박스의 정보를 업데이트합니다. 주로 이미지 URL을 업데이트하는 데 사용됩니다.

> **참고**: 이미지를 변경하려면 먼저 `POST /images/upload`로 이미지를 업로드한 후, 반환된 URL을 이 API에 전달합니다.

#### Request

```http
PATCH /boxes/{boxId}
```

**Path Parameters:**
- `boxId` (string, required): 업데이트할 박스의 ID

**Headers:**
```
Content-Type: application/json
```

**Body:**
```typescript
interface BoxUpdateRequest {
  imagePath?: string;    // 박스 이미지 URL (S3에 업로드된 이미지 URL)
}
```

**예시:**
```json
{
  "imagePath": "https://your-bucket.s3.amazonaws.com/images/boxes/1234567890_box.jpg"
}
```

#### Response

**Success (200 OK)**

```typescript
{
  // Response Body: Box
}
```

**Box 인터페이스:**
```typescript
interface Box {
  id: string;
  number: number;
  imagePath?: string;    // 업데이트된 이미지 URL
}
```

**예시:**
```json
{
  "id": "box_5",
  "number": 5,
  "imagePath": "https://your-bucket.s3.amazonaws.com/images/boxes/1234567890_box.jpg"
}
```

**참고사항:**
- `imagePath`를 `null` 또는 빈 문자열로 전달하면 이미지가 제거됩니다
- `number` 필드는 이 API로 수정할 수 없습니다

**Error Responses:**

- `404 Not Found`: 해당 ID의 박스가 존재하지 않음
  ```json
  {
    "success": false,
    "error": "Box not found"
  }
  ```
- `400 Bad Request`: 잘못된 요청 데이터
  ```json
  {
    "success": false,
    "error": "Invalid image URL format"
  }
  ```
- `500 Internal Server Error`: 서버 오류

---

### 2.4. 박스 삭제

특정 박스를 삭제합니다.

> **주의**: 이 작업은 되돌릴 수 없으며, 연관된 이미지도 함께 삭제됩니다.

#### Request

```http
DELETE /boxes/{boxId}
```

**Path Parameters:**
- `boxId` (string, required): 삭제할 박스의 ID

**Headers:**
```
Content-Type: application/json
```

**예시:**
```
DELETE /boxes/box_5
```

#### Response

**Success (200 OK)**

```json
{
  "success": true,
  "message": "박스가 삭제되었습니다"
}
```

**Error Responses:**

- `404 Not Found`: 해당 ID의 박스가 존재하지 않음
  ```json
  {
    "success": false,
    "error": "Box not found"
  }
  ```
- `500 Internal Server Error`: 서버 오류
  ```json
  {
    "success": false,
    "error": "Failed to delete box"
  }
  ```

---

### 2.5. 박스 이미지 URL 목록 조회

다운로드 가능한 박스 이미지 URL 목록을 조회합니다.

> **참고**: 앱에서 "박스 이미지 다운로드" 메뉴 선택 시 호출됩니다.

#### Request

```http
GET /boxes/images
```

**Headers:**
```
Content-Type: application/json
```

#### Response

**Success (200 OK)**

```typescript
{
  // Response Body: string[]
}
```

**예시:**
```json
[
  "https://example.com/images/box1.jpg",
  "https://example.com/images/box2.jpg",
  "https://example.com/images/box3.jpg"
]
```

**참고사항:**
- 반환된 URL은 공개적으로 접근 가능한 이미지 URL이어야 합니다
- 앱은 이 URL에서 이미지를 다운로드하여 기기 갤러리에 저장합니다
- 이미지 형식: JPG, PNG 권장
- 권장 해상도: 400x400px 이상

**Error Responses:**

- `500 Internal Server Error`: 서버 오류

---

### 2.6. 박스 데이터 초기화

모든 박스 데이터를 초기화합니다.

> **주의**: 이 작업은 되돌릴 수 없습니다.

#### Request

```http
POST /boxes/reset-all
```

**Headers:**
```
Content-Type: application/json
```

**Body:** 없음

#### Response

**Success (200 OK)**

```json
{
  "success": true,
  "message": "모든 박스 데이터가 초기화되었습니다"
}
```

**Error Responses:**

- `500 Internal Server Error`: 서버 오류
  ```json
  {
    "success": false,
    "error": "Failed to reset box data"
  }
  ```

---

## 3. 이미지 (Image) API

### 3.1. 이미지 업로드

이미지를 AWS S3에 업로드하고 업로드된 이미지의 URL을 반환합니다.

> **참고**: 제품 또는 박스에 이미지를 연결하려면 먼저 이 API를 호출하여 이미지를 업로드한 후, 반환된 URL을 제품/박스 업데이트 API에 전달해야 합니다.

#### Request

```http
POST /images/upload
```

**Headers:**
```
Content-Type: multipart/form-data
```

**Body (multipart/form-data):**
```
image: <binary file data>
```

**예시 (cURL):**
```bash
curl -X POST https://your-api-url.com/api/images/upload \
  -H "Content-Type: multipart/form-data" \
  -F "image=@/path/to/image.jpg"
```

#### Response

**Success (200 OK)**

```typescript
interface ImageUploadResponse {
  success: true;
  imageUrl: string;      // S3에 업로드된 이미지의 공개 URL
  fileName: string;      // 업로드된 파일명
  fileSize: number;      // 파일 크기 (bytes)
  uploadedAt: string;    // 업로드 시간 (ISO 8601 형식)
}
```

**예시:**
```json
{
  "success": true,
  "imageUrl": "https://your-bucket.s3.amazonaws.com/images/products/1234567890_product.jpg",
  "fileName": "1234567890_product.jpg",
  "fileSize": 245680,
  "uploadedAt": "2024-01-24T12:34:56.789Z"
}
```

**참고사항:**
- 지원하는 이미지 형식: JPG, JPEG, PNG
- 최대 파일 크기: 10MB
- 파일명은 서버에서 자동으로 생성 (타임스탬프 + 랜덤 문자열)
- 업로드된 이미지는 공개 읽기 권한으로 설정됨
- S3 버킷 경로 구조: `images/products/` 또는 `images/boxes/`

**Error Responses:**

- `400 Bad Request`: 잘못된 요청 (파일 없음, 잘못된 형식 등)
  ```json
  {
    "success": false,
    "error": "No image file provided"
  }
  ```
  ```json
  {
    "success": false,
    "error": "Invalid image format. Only JPG, JPEG, PNG are allowed"
  }
  ```
  ```json
  {
    "success": false,
    "error": "File size exceeds 10MB limit"
  }
  ```
- `500 Internal Server Error`: 서버 또는 S3 업로드 오류
  ```json
  {
    "success": false,
    "error": "Failed to upload image to S3"
  }
  ```

---

## 4. 앱 동작 흐름

### 4.1. 제품 재고 관리 흐름

```
1. 앱 시작 → GET /products (제품 목록 로드)

2. 바코드 스캔
   ↓
   GET /products/barcode/{barcode} (제품 검색)
   ↓
   앱 내부에서 realStock++ (로컬 증가)
   ↓
   UI 업데이트 (색상 변경)

3. 재고 초기화
   ↓
   POST /products/reset-quantities
   ↓
   모든 제품의 realStock = 0
```

### 4.2. 이미지 업로드 및 연결 흐름

#### 제품 이미지 업로드

```
1. 사용자가 제품 카드에서 이미지 아이콘 클릭
   ↓
2. 카메라 촬영 또는 갤러리에서 이미지 선택
   ↓
3. 앱에서 선택한 이미지를 S3에 업로드
   POST /images/upload
   Body: multipart/form-data { image: <binary> }
   ↓
4. 서버 응답으로 S3 이미지 URL 수신
   Response: { imageUrl: "https://...s3.amazonaws.com/.../image.jpg" }
   ↓
5. 수신한 imageUrl을 제품 정보에 연결
   PATCH /products/{productId}
   Body: { imagePath: "https://...s3.amazonaws.com/.../image.jpg" }
   ↓
6. 앱에서 UI 업데이트 (제품 카드에 이미지 표시)
```

#### 박스 이미지 업로드

```
1. 사용자가 박스 카드에서 이미지 아이콘 클릭
   ↓
2. 카메라 촬영 또는 갤러리에서 이미지 선택
   ↓
3. 앱에서 선택한 이미지를 S3에 업로드
   POST /images/upload
   Body: multipart/form-data { image: <binary> }
   ↓
4. 서버 응답으로 S3 이미지 URL 수신
   Response: { imageUrl: "https://...s3.amazonaws.com/.../image.jpg" }
   ↓
5. 수신한 imageUrl을 박스 정보에 연결
   PATCH /boxes/{boxId}
   Body: { imagePath: "https://...s3.amazonaws.com/.../image.jpg" }
   ↓
6. 앱에서 UI 업데이트 (박스 카드에 이미지 표시)
```

**중요 사항:**
- 이미지 업로드와 엔티티 업데이트는 **2단계 프로세스**입니다
- 먼저 S3에 이미지를 업로드하고 URL을 받은 후, 해당 URL을 제품/박스에 연결합니다
- 앱은 로컬에 이미지를 저장하지 않고, S3 URL을 통해 이미지를 표시합니다
- 이미지 삭제 시에도 동일하게 `PATCH` 요청으로 `imagePath`를 `null`로 업데이트합니다

### 4.3. 색상 코딩 규칙

앱은 `realStock`과 `quantity`를 비교하여 UI에 색상을 표시합니다:

- **회색**: `realStock == 0` (아직 스캔 안 함)
- **녹색**: `realStock == quantity` (재고 일치)
- **빨간색**: `realStock < quantity` (재고 부족)
- **노란색**: `realStock > quantity` (재고 초과)

### 4.4. 중요 개념

#### quantity vs realStock

- **`quantity`**:
  - API에서 관리하는 원본 재고 수량
  - 읽기 전용 (앱에서 변경 불가)
  - 데이터베이스의 공식 재고 수량

- **`realStock`**:
  - 바코드 스캔으로 측정한 실제 재고
  - 앱에서 관리 (로컬에서 증가/감소)
  - 재고 조사 결과

---

## 5. 구현 참고사항

### 5.1. 데이터베이스 스키마 (예시)

#### Products 테이블

```sql
CREATE TABLE products (
  id VARCHAR(50) PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  size VARCHAR(50) NOT NULL,
  color VARCHAR(100) NOT NULL,
  barcode VARCHAR(100) UNIQUE NOT NULL,
  quantity INT DEFAULT 0,
  real_stock INT DEFAULT 0,
  image_path VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE INDEX idx_barcode ON products(barcode);
```

#### Boxes 테이블

```sql
CREATE TABLE boxes (
  id VARCHAR(50) PRIMARY KEY,
  number INT NOT NULL UNIQUE,
  image_path VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE INDEX idx_box_number ON boxes(number);
```

### 5.2. API 응답 속도 권장사항

- 제품 목록 조회: < 500ms
- 바코드 검색: < 300ms
- 초기화 작업: < 500ms
- 이미지 URL 조회: < 500ms

### 5.3. CORS 설정

웹 환경에서 테스트 시 CORS 설정이 필요할 수 있습니다:

```
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, OPTIONS
Access-Control-Allow-Headers: Content-Type
```

### 5.4. 에러 응답 형식 (권장)

일관된 에러 응답 형식:

```json
{
  "success": false,
  "error": "Error message",
  "code": "ERROR_CODE",
  "timestamp": "2024-01-01T00:00:00Z"
}
```

### 5.5. AWS S3 설정 (이미지 호스팅)

#### S3 버킷 구조

```
your-bucket/
├── images/
│   ├── products/
│   │   ├── 1234567890_product.jpg
│   │   ├── 1234567891_product.jpg
│   │   └── ...
│   └── boxes/
│       ├── 1234567890_box.jpg
│       ├── 1234567891_box.jpg
│       └── ...
```

#### S3 버킷 권한 설정

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::your-bucket/images/*"
    }
  ]
}
```

#### CORS 설정

```json
[
  {
    "AllowedHeaders": ["*"],
    "AllowedMethods": ["GET", "PUT", "POST"],
    "AllowedOrigins": ["*"],
    "ExposeHeaders": ["ETag"]
  }
]
```

#### 권장 사항

- **버킷 이름**: 고유하고 의미 있는 이름 사용
- **리전**: 앱 사용자와 가까운 리전 선택 (예: ap-northeast-2 for Seoul)
- **암호화**: S3 서버 측 암호화 (SSE-S3) 활성화
- **라이프사이클**: 오래된 이미지 자동 삭제 정책 설정
- **CloudFront**: CDN 사용으로 이미지 로딩 속도 개선 권장
- **이미지 최적화**: 업로드 전 압축 및 리사이징 (권장 크기: 800x800px)
- **파일명 규칙**: `{timestamp}_{type}.{ext}` 형식 (예: 1234567890_product.jpg)

---

## 6. 테스트 데이터 예시

### 제품 테스트 데이터

```json
[
  {
    "id": "1",
    "name": "나이키 에어맥스",
    "size": "270",
    "color": "블랙",
    "barcode": "8801234567890",
    "quantity": 5,
    "realStock": 0
  },
  {
    "id": "2",
    "name": "아디다스 슈퍼스타",
    "size": "265",
    "color": "화이트",
    "barcode": "8801234567891",
    "quantity": 3,
    "realStock": 3
  },
  {
    "id": "3",
    "name": "뉴발란스 992",
    "size": "275",
    "color": "그레이",
    "barcode": "8801234567892",
    "quantity": 6,
    "realStock": 2
  }
]
```

### 박스 테스트 데이터

```json
[
  {
    "id": "box_1",
    "number": 1
  },
  {
    "id": "box_2",
    "number": 2
  },
  {
    "id": "box_3",
    "number": 3
  }
]
```

---

## 7. API 버전 관리

현재 버전: **v1**

향후 API 변경 시 버전 관리 권장:
- URL 방식: `/api/v1/products`, `/api/v2/products`
- Header 방식: `API-Version: 1`

---

## 8. 보안 고려사항

### 8.1. 인증/인가 (향후 구현 권장)

현재는 미구현이지만, 프로덕션 환경에서는 다음 보안 기능 권장:

- JWT 토큰 기반 인증
- API Key 인증
- Rate Limiting
- HTTPS 필수

### 8.2. 입력 검증

- 바코드 형식 검증
- SQL Injection 방지
- XSS 방지

---

## 9. 문의 및 지원

API 구현 관련 문의사항이 있으시면 개발팀에 연락 주시기 바랍니다.

**문서 버전**: 1.0
**최종 업데이트**: 2024-01-24
