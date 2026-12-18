# AppLovin MAX에서의 Exelbid Mediation (Custom Network)

AppLovin MAX 미디에이션 워터폴에 Exelbid를 커스텀 네트워크로 추가하는 방법입니다.

- 어댑터(`com.applovin.adapter.ExelbidMediationAdapter`)는 Exelbid SDK에 포함되어 있으므로 직접 구현할 필요가 없습니다.
- 앱에는 Exelbid SDK 의존성만 추가하고, AppLovin 대시보드에 커스텀 네트워크를 등록합니다.
- 광고 호출 코드는 기본 MAX 연동 그대로입니다.

## 목차
- [지원 범위](#지원-범위)
- [1. 앱 설정](#1-앱-설정)
- [2. 커스텀 네트워크 등록 (AppLovin 대시보드)](#2-커스텀-네트워크-등록-applovin-대시보드)
- [알아두실 사항](#알아두실-사항)

---

## 지원 범위

| 항목 | 내용 |
|---|---|
| Exelbid SDK | **2.1.1 이상** (최신 버전 사용 권장) |
| AppLovin MAX SDK | 매체 앱에서 사용 중인 버전 (Exelbid SDK에는 포함되지 않습니다) |
| 지원 광고 형식 | 배너, 전면광고, 네이티브 |
| 미지원 광고 형식 | 보상형, 보상형 전면 |
| 미디에이션 방식 | 폭포식(워터폴). 입찰(비딩)은 지원하지 않습니다 |

미지원 형식으로 요청이 들어오면 어댑터가 즉시 실패를 반환하여 MAX가 워터폴의 다음 소스로 넘어갑니다.

### SDK 버전별 어댑터 포함 여부

| Exelbid SDK | 어댑터 |
|---|---|
| 1.7.4 ~ 1.9.8.1 | 포함 |
| 1.9.9.2 ~ 2.0.1 | **포함되지 않음** |
| 2.0.2 ~ 2.1.0 | 포함. 단, 네이티브 광고의 노출·클릭이 Exelbid에 집계되지 않는 문제가 있어 2.1.1 이상으로 업데이트가 필요합니다 |
| **2.1.1 이상** | 포함 |

---

## 1. 앱 설정

```gradle
dependencies {
    implementation 'com.onnuridmc.exelbid:exelbid:2.1.5'
    // AppLovin (매체 앱에서 사용 중인 버전)
    implementation 'com.applovin:applovin-sdk:<version>'
}
```

- Exelbid SDK의 기본 설정(Permission, AndroidManifest 등)은 [README](./README.md)를 따릅니다.
- 어댑터에 필요한 ProGuard(R8) 규칙은 SDK에 포함되어 있어 별도로 추가할 필요가 없습니다.
- v2.1.2 이하에서 v2.1.3 이상으로 업데이트할 때는 [업데이트 안내](./README.md#v213-이상으로-업데이트할-때)를 확인하세요.

---

## 2. 커스텀 네트워크 등록 (AppLovin 대시보드)

[AppLovin 대시보드](https://dash.applovin.com/)에서 생성한 광고 Unit Id에 Exelbid 광고 Unit Id를 연결합니다.

### Creating a Custom Network for Exelbid
  1. **Manage → Networks**로 가서 최하단 **Click here to add a Custom Network**를 선택해 생성합니다.
  2. Adapter Class Name에 Exelbid SDK에 포함된 **com.applovin.adapter.ExelbidMediationAdapter**를 입력합니다.
  ![import](./img/applovin_create_network.jpg)

### Edit Ad Unit
  1. **Manage → Ad Units**에서 해당 Unit Id를 선택합니다.
  2. 생성한 Custom Network의 Placement ID에 연결할 Exelbid Unit Id를 입력합니다.
  ![import](./img/applovin_unit_setting_network.jpg)

---

## 알아두실 사항

- **배너:** 갱신 주기는 MAX가 관리합니다. 노출이 중복 집계되지 않도록 어댑터가 Exelbid 자체 자동 갱신을 끕니다.
- **네이티브:** 광고 영역 전체가 클릭 영역입니다. 제목, 버튼 문구(CTA), 메인 이미지가 없는 소재는 노출하지 않고 실패로 처리합니다.
- **전면 비디오:** v2.1.2부터 소리 없이 재생을 시작하며, 화면의 사운드 버튼으로 켤 수 있습니다. MAX 연동에서는 시작 시 음소거 여부를 변경할 수 없습니다.
