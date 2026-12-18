
# 목차
=================
- [Version History](#version-history)
- [샘플 모듈 안내](#샘플-모듈-안내)
- [어플리케이션 설정](#어플리케이션-설정)
  - [ExelBid SDK 추가하기](#exelbid-sdk-추가하기)
  - [Google Library 추가하기](#google-library-추가하기)
  - [프로가드 설정](#프로가드-설정)
  - [AndroidManifest 설정](#androidmanifest-설정)
  - [Permission 설정](#permission-설정)
  - [Android 9 Api Level 28+ 사용 설정시 적용 사항](#android-9-api-level-28-사용-설정시-적용-사항)
- [광고 적용하기](./ad_guide.md)
- [Exelbid Mediation](./mediation_guide.md)
- 타 미디에이션에 Exelbid 연동하기
  - [Google AdMob (Custom Event)](./admob_custom_event.md)
  - [AppLovin MAX (Custom Network)](./applovin_custom_network.md)
- [Motiv Partners](./mp_guide.md)

## 샘플 모듈 안내

연동 시나리오별로 샘플 앱 모듈이 분리되어 있습니다.
각 모듈의 `build.gradle.kts`가 해당 시나리오에 필요한 의존성 전체를 보여줍니다.

| 모듈 | 내용 | 관련 가이드 |
|---|---|---|
| `exelbid-sample-basic` | ExelBid 기본 연동 (배너/전면/네이티브/다이얼로그/비디오) | [광고 적용하기](./ad_guide.md) |
| `exelbid-sample-mp` | Motiv Partners 연동 | [Motiv Partners](./mp_guide.md) |
| `exelbid-sample-mediation` | ExelBid 미디에이션 (타 광고 SDK 7종) | [Exelbid Mediation](./mediation_guide.md) |
| `exelbid-sample-admob` | AdMob 커스텀 이벤트 — 레거시 GMA | [AdMob Custom Event](./admob_custom_event.md) |
| `exelbid-sample-admob-nextgen` | AdMob 커스텀 이벤트 — GMA Next-Gen SDK | [AdMob Custom Event](./admob_custom_event.md) |
| `exelbid-sample-common` | 샘플 공용 코드/리소스 라이브러리 (앱 아님) | - |

```bash
# 예: 기본 연동 샘플 빌드
./gradlew :exelbid-sample-basic:assembleDebug
```

> 레거시 GMA(`play-services-ads`)와 Next-Gen(`ads-mobile-sdk`)은 한 앱에 공존할 수
> 없으므로 AdMob 샘플이 두 모듈로 나뉘어 있습니다. 각 샘플 앱은 applicationId가 달라
> 한 기기에 동시 설치할 수 있습니다.

## Version History

**Version 2.1.5**
- 네이티브 광고 해제(`onDestroy()`) 처리 안정성 개선

**Version 2.1.4**
- R8(코드 축소)을 적용한 릴리스 빌드에서 광고 식별자(ADID)를 수집하지 못하던 문제 수정
  - SDK가 광고 식별자 조회에 사용하는 Google Play 서비스 메서드의 keep 규칙을 SDK에 포함했습니다
  - v2.1.3 이하에서는 앱의 R8이 이 메서드를 제거하거나 이름을 바꾸면 광고 식별자 대신 Android ID로 광고를 요청했습니다. 앱의 R8 설정과 함께 쓰는 라이브러리의 규칙에 따라 발생 여부가 달라집니다
  - v2.1.4는 앱에서 추가할 규칙이 없습니다. v2.1.3 이하를 계속 사용한다면 [광고 식별자 keep 규칙](#v213-이하-사용-시-광고-식별자-keep-규칙)을 추가하세요
- 광고 식별자 권한(`com.google.android.gms.permission.AD_ID`)을 SDK 매니페스트에 선언
  - 앱의 병합 매니페스트에 이 권한이 포함됩니다. Google Play Console의 광고 ID 선언이 "사용함"으로 되어 있는지 확인하세요
  - targetSdk 33 이상 앱에서 이 권한이 없으면 Android 13 이상 기기의 광고 식별자가 0으로 반환됩니다

**Version 2.1.3**
- Android Gradle Plugin 9 대응: SDK가 매체 앱에 함께 배포하는 ProGuard(R8) 규칙에서 앱 전체에 적용되는 옵션(`-ignorewarnings`, `-keeppackagenames` 등)을 제거
  - Android Studio 린트의 `GlobalOptionInConsumerRules` 경고가 더 이상 표시되지 않습니다
  - 광고 동작 변경은 없습니다
- 업데이트 후 릴리스 빌드에서 R8 `Missing class` 오류가 나면 [업데이트 안내](#v213-이상으로-업데이트할-때)를 참고하세요

**Version 2.1.2**
- 전면 비디오 광고가 음소거 상태로 재생을 시작하도록 변경 (사운드 버튼 기본 제공)
  - 사운드가 켜진 상태로 시작하려면 `setMute(false)`를 설정합니다 — [가이드](./ad_guide.md#전면-광고---비디오)
- VAST `mute` / `unmute` 트래킹 이벤트 지원

**Version 2.1.1**
- AppLovin MAX 미디에이션 네이티브 어댑터 개선 (노출 집계 안정화, 이미지 로딩 개선)
- MAX 어댑터 초기화 및 콜백 처리 안정화

**Version 2.1.0**
- Google AdMob 미디에이션 커스텀 이벤트 어댑터 SDK 포함 (배너 / 전면 / 네이티브)
  - 매체에서 어댑터를 직접 구현할 필요 없이 대시보드 등록만으로 연동 — [연동 가이드](./admob_custom_event.md)
- 네이티브 광고 뷰어빌리티 추적 API 추가 (`startViewabilityTracking` / `stopViewabilityTracking`)
  - 외부에서 렌더한 뷰에도 MRC 노출 처리를 적용할 수 있습니다
- 기타 안정성 업데이트

**Version 2.0.2**
- 추가 안정성 업데이트

**Version 2.0.1**
- ExoPlayer Media3 버전으로 라이브러리 업데이트
- 기타 안정성 업데이트

**Version 1.9.9.1**
  - MPartners 기능 추가
<details>
<summary>히스토리 보기</summary>

**Version 1.9.8.1**
  - 프로가드 룰 업데이트

**~~Version 1.9.8~~**
  - 미디에이션 유닛 아이디 적용

**Version 1.9.7**
  - 멀티 지면 미디에이션 관련 업데이트
  - 미디에이션 타입 추가

**Version 1.9.6**
  - 미디에이션 및 인터페이스 관련 업데이트

**Version 1.9.5**
  - 미디에이션 레거시 상태 함수 관련 업데이트

**Version 1.9.4**
  - 미디에이션 레거시 업데이트
    
**Version 1.9.3**
  - Country 코드 조회 실패 시 오류 수정

**~~Version 1.9.2~~**
  - 배너 클릭 처리시 랜딩 URL 캐싱 오류 확인 수정

**Version 1.9.1**
  - 전면 비디오 사용시 콜백 전달 안되는 오류 수정

**Version 1.9.0**
  - Exelbid InApp Browser 에서 Deeplink 처리 오류 케이스 수정(targetSDK 버전에 의한 문제)

**Version 1.8.8**
  - 배너 자동 갱신 기능 수정 업데이트

**Version 1.8.6**
  - v1.8.5에서 광고 이미지 로딩 안되는 경우 문제 수정

**~~Version 1.8.5~~**
  - 네트워크 보안 정책 강화(https 미사용 부분 확인 사용 처리)
  - UID 2.0 설정 추가 업데이트

**Version 1.8.4**
  - UID 2.0 설정 업데이트(Token Update)
  - Bug Fix - 특정 버전(Android 5.0)에서의 오류 발생 수정

**Version 1.8.3**
  - UID2.0 설정 추가

**Version 1.8.1**
  - 네트워크 모듈 안정화 작업

**Version 1.7.9**
  - 전면 네이티브 상품 연동 추가
  - 전면 타이머 기능 추가
  - 공통함수 setRewarded 설정 추가

**Version 1.7.4**
  - 미디에이션 기능 버그 수정
  - 노출 트래킹 업데이트(추가 매크로 반영)
  - 앱러빈 커스텀 네트워크 어댑터 적용

**Version 1.7.3**
  - 전면 비디오 노출 체크 오류 수정
  - 미디에이션 기능 업데이트 및 샘플 추가

**Version 1.7.0**
  - Apache HTTP( org.apache.http.legacy) 클라이언트 사용 제거, Android 기본 지원 HttpURLConnection으로 대체 적용

**~~Version 1.6.8~~**
  - Bug Fix(Custom Adapter 노출 관련)

**~~Version 1.6.7~~**
  - _JCenter 종료에 따른 이관 작업 (to MavenCental)_
  - _Native 응답 Data 제공 함수 추가 적용(click data 등)_

**Version 1.6.2**
  - _~~Adfit Native Mediation 기능 구현 적용~~_
  - _~~Mediation 가이드 별도 적용~~_

**Version 1.6.1**
  - _Bug Fix - WebView UserAgnet 조회 관련_

**Version 1.6.0**
  - _SDK 최적화를 위해서 TargetSdkVersion 29, MinSdkVersion 16 설정 및 빌드 API 수준 안내_

**Version 1.5.4**
  - _X509TrustManager 관련 보안 이슈 수정(Image Downloader 최신 업데이트 버전 적용)_

**Version 1.5.3**
  - _로그 처리등 내부 기능 업데이트_

**Version 1.5.2**
  - _인앱 브라우저 호출 버그 수정_
  - _AndroidManifest Activity 설정시 ExBrowser -> ExelbidBrowser로  명칭 변경_

**Version 1.5.1**
  - _광고 클릭시 랜딩 프로세스 성능 개선_
  - _인앱 브라우저 딥링크 처리 케이스 추가 적용_

**Version 1.4.8**
  - _광고 클릭시 인앱 브라우저(ExelbidBrowser) 랜딩 케이스 구현_

**Version 1.4.7**
  - _광고 클릭시 브라우저 설정 기능 업데이트_

**Version 1.4.6**
  - _광고 클릭시 브라우저 설정 기능 추가_

**Version 1.4.4**
  - _Kakao Adfit 버전 3.0.8업데이트_

**Version 1.4.3**
  - _Android 6.0이하에서 전면 클릭시 오류 케이스 수정_

**Version 1.4.2**
  - _노출 트래킹 시 Scrren on/off상태 확인 기능 제거(오류 확인)_
  
**Version 1.4.1**
  - _다이얼로그 배너 광고 미디에이션 기능 추가 - Kakao Adfit Mediation 기능 추가_
  - _배너 광고 노출 트래킹 최적화 - Scrren 상태 확인 처리_

**Version 1.4.0**
  - _Build gradle 3.2.1 적용_
  - _미디에이션 기능 추가 - Kakao Adfit Mediation 기능 추가_

**Version 1.3.6**
  - _다이얼로그 광고 노출시 광고 없는 경우도 다이얼로그 창 노출 가능하게 적용_
  - _Native, 전면 광고등에서 광고 로드후 노출(show)까지의 시간 확인 기능 추가. (전면 광고 - 3.광고확인 등)_

**Version 1.3.5**
  - _다이얼로그 광고 show시 data 로드 오류 수정_
  - _다이얼로그 광고 Sample추가_

**Version 1.3.3**
  - _Manifest 불필요한 속성(android:allowBackup, android:supportsRtl) 제거_
  - _ExelbidNativeManager 사용 광고 요청시 네트워크 상황에 따라 리스트 순서 설정 안되는 버그 수정_

**Version 1.3.2**
  - _Request시 device정보 parameter 중 Null인 경우에 오류 발생 경우 수정_

**Version 1.3.1**
  - _네이티브 어댑터 사용시 클릭 버그 수정 적용(v1.3.0발생)_

**Version 1.3.0**
  - _AdNativeRecyclerAdapter 사용시 최초 화면 광고 없을시, 다음 인덱스 못가져오는 오류 수정_
  - _배너형 광고 노출 확인 시점 명확하게 수정(실제 뷰가 노출되는 시점)_
  - _Tracking(Impression, click) 클라이언트 처리_

**Version 1.2.2**
  - _AdNativeRecyclerAdapter 에서 화면 갱신 바로 안되는 오류 수정_

**Version 1.2.1**
  - _SDK minSdkVersion 9로 적용._

**Version 1.2.0**
  - _인스턴스 공통 메소드에 [setCoppa](#인스턴스-공통-메소드) 함수 추가._
  - _방송통신위원회 시행령 '온라인 맞춤형 광고 개인정보보호 가이드라인' 에 따라서 네이티브 adInfoImageId 관련  추가 안내_
</details>
<br/>


## 어플리케이션 설정

### ExelBid SDK 추가하기
- Android Studio
  1. repositories 적용
	```gradle
    {
      // jcenter()
      mavenCentral()
    }
	```
	2. 모듈의 build.gradle파일에 dependencies에 아래 항목을 추가합니다.
	```gradle
    dependencies {
        	implementation 'com.onnuridmc.exelbid:exelbid:2.1.5'
	}
    ```
### 빌드 API 수준

- v2.0.0 이상 (현재) — AndroidX 기반
```gradle
    defaultConfig {
        minSdkVersion 21
    }
```
> Google Mobile Ads SDK를 함께 사용하는 경우 GMA 버전에 따라 더 높은 `minSdk`가 필요합니다.
> GMA 22.x는 19, 23.x는 21, **24.0.0 이상은 23**을 요구합니다.

- 구버전 참고 : v1.6.0 ~ v1.9.x는 minSdk 16(AndroidX), v1.6.0 미만은 minSdk 9 기준입니다.

### Google Library 추가하기
> 광고 식별자(ADID) 수집에 대한 Google Play 콘텐츠 가이드라인 준수를 위해 Google Play Services 라이브러리가 필요합니다.
> AdMob 등 `play-services-ads`를 이미 사용 중인 앱은 별도 추가가 필요하지 않습니다.

```gradle
    dependencies {
        implementation 'com.google.android.gms:play-services-ads-identifier:18.0.1'
    }
```

<br/>

### 프로가드 설정

> **v2.1.4 이상에서는 앱에 규칙을 추가하실 필요가 없습니다.**
> Exelbid SDK가 동작에 필요한 규칙을 consumer ProGuard 규칙으로 함께 배포하므로 자동 적용됩니다.

#### v2.1.3 이하 사용 시 광고 식별자 keep 규칙

v2.1.3 이하는 광고 식별자(ADID) 조회에 필요한 규칙이 SDK에 들어 있지 않습니다.
R8(코드 축소)을 적용한 릴리스 빌드에서 앱이나 다른 라이브러리의 규칙이 해당 Google Play 서비스 메서드를 보존하지 않으면,
광고 식별자 대신 Android ID로 광고를 요청하게 됩니다.
v2.1.4 이상으로 업데이트하시거나, 업데이트 전까지 아래 규칙을 앱의 `proguard-rules.pro`에 추가하세요.
v2.1.4로 업데이트한 뒤에 남아 있어도 문제없습니다.

```proguard
-keep class com.google.android.gms.common.GoogleApiAvailabilityLight {
    public static com.google.android.gms.common.GoogleApiAvailabilityLight getInstance();
    public int isGooglePlayServicesAvailable(android.content.Context);
}
-keep class com.google.android.gms.common.GooglePlayServicesUtil {
    public static int isGooglePlayServicesAvailable(android.content.Context);
}
-keep class com.google.android.gms.ads.identifier.AdvertisingIdClient {
    public static com.google.android.gms.ads.identifier.AdvertisingIdClient$Info getAdvertisingIdInfo(android.content.Context);
}
-keep class com.google.android.gms.ads.identifier.AdvertisingIdClient$Info {
    public java.lang.String getId();
    public boolean isLimitAdTrackingEnabled();
}
```

v1.9.8.1 미만은 SDK 클래스 규칙(`-keep class com.onnuridmc.exelbid.** { *; }`)도 함께 추가해야 합니다.

#### v2.1.3 이상으로 업데이트할 때

v2.1.3부터 SDK가 배포하는 규칙에는 SDK 동작에 필요한 규칙만 들어 있고, 앱 전체에 적용되는 옵션은 포함하지 않습니다.

- **R8 `Missing class` 오류**
  v2.1.2 이하의 규칙에 포함된 `-ignorewarnings`는 앱에 함께 들어간 **다른 라이브러리**의 R8 경고까지 억제했습니다.
  v2.1.3으로 업데이트하면 그동안 가려져 있던 경고가 드러나 릴리스 빌드가 아래 오류로 멈출 수 있습니다.

  ```
  ERROR: Missing classes detected while running R8. Please add the missing classes or apply
  additional keep rules that are generated in .../build/outputs/mapping/release/missing_rules.txt.
  ```

  오류 메시지에 표시된 `missing_rules.txt`의 내용을 앱의 `proguard-rules.pro`에 추가한 뒤 다시 빌드하면 됩니다.
  추가되는 규칙은 해당 클래스에 대한 경고만 억제하며, 앱 동작은 이전 버전과 같습니다.
  이 저장소의 샘플에서는 Pangle·Audience Network SDK를 함께 쓸 때와, GMA 23.4.0을 compileSdk 34로 빌드할 때 이 오류가 확인되었습니다.
  추가한 규칙은 [미디에이션 샘플](./exelbid-sample-mediation/proguard-rules.pro)과 [AdMob 샘플](./exelbid-sample-admob/proguard-rules.pro)의 `proguard-rules.pro`에서 볼 수 있습니다.
  Android Gradle Plugin 9 이후 버전은 라이브러리가 배포한 `-ignorewarnings` 같은 옵션을 적용하지 않으므로,
  v2.1.2 이하를 계속 사용하더라도 AGP를 올릴 때 같은 조치가 필요할 수 있습니다.

- **패키지명 난독화와 줄 번호 정보**
  SDK가 앱의 패키지명 난독화(`-keeppackagenames`)와 줄 번호 유지(`-keepattributes SourceFile,LineNumberTable`)에 더 이상 관여하지 않으며, 앱의 설정을 따릅니다.
  크래시 스택트레이스에 줄 번호가 필요하면 앱의 `proguard-rules.pro`에 직접 추가하세요.
  난독화된 스택트레이스는 빌드 시 생성되는 `mapping.txt`로 복원할 수 있습니다.

  ```proguard
  -keepattributes SourceFile,LineNumberTable
  ```

<br/>

### AndroidManifest 설정

>com.onnuridmc.exelbid.common.ExelbidBrowser를 추가합니다. 이 Activity는 인앱 브라우저(WebView)를 구현한 것으로 특정 DeepLink 광고 클릭시에만 사용 됩니다.<br/>
MetaData와 com.onnuridmc.exelbid.common.ExelBidActivity를 AndroidManifest.xml의 `<application>` 태그 안에 추가합니다. 이 Activity는 전면광고를 표시하는데 사용됩니다.<br/>

```xml
<!-- 필수 -->
<activity android:name="com.onnuridmc.exelbid.common.ExelbidBrowser"
          android:configChanges="keyboardHidden|orientation|screenSize">
</activity>
<!-- 필수(전면 광고시) -->
<activity android:name="com.onnuridmc.exelbid.common.ExelBidActivity"
          android:configChanges="keyboardHidden|orientation|screenSize">
</activity>
```

### Permission 설정

- 필수권한
  ```xml
  <uses-permission android:name="android.permission.INTERNET" />
  <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

  // 광고 식별자 권한. 대상 API 수준 33(Android 13) 이상 앱에서 이 권한이 없으면 광고 식별자가 0으로 반환됩니다.
  // v2.1.4 이상은 SDK 매니페스트에 선언되어 있어 추가하지 않아도 됩니다. v2.1.3 이하는 직접 선언하세요.
  <uses-permission android:name="com.google.android.gms.permission.AD_ID"/>
  ```

- 권장권한
  ```xml
  <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
  <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
  <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
  <uses-permission android:name="android.permission.CHANGE_WIFI_STATE" />
  ```

### Android 9 Api Level 28+ 사용 설정시 적용 사항
- Api Level 28+ 부터 적용된 보안 정책
<br/>Android P를 대상으로 하는 앱이 암호화되지 않은 연결을 허용하지 않는것을 기본으로 합니다.
<br/>http:// -> https:// 전환을 필요로 합니다.
<br/>Exelbid에서는 광고 요청등의 Api에 https를 사용하지만 Exelbid에 연결된 많은 광고주 플랫폼사들의 광고 소재 리소스(image, js등)의 원할한 활용을 위해 http사용 허가 설정이 필요합니다.

  아래 1번 혹은 2번 형태로 적용 가능합니다.

  1. `res/xml`에 networkSecurityConfig 파일을 구성한 후 AndroidManifest.xml의 application 속성에
     `android:networkSecurityConfig="@xml/network_security_config"`를 설정합니다.

     ```xml
     <!-- res/xml/network_security_config.xml -->
     <?xml version="1.0" encoding="utf-8"?>
     <network-security-config>
         <base-config cleartextTrafficPermitted="true" />
     </network-security-config>
     ```

     ```xml
     <!-- AndroidManifest.xml -->
     <application
         ...
         android:networkSecurityConfig="@xml/network_security_config">
     ```

  2. AndroidManifest.xml의 application 속성에 `android:usesCleartextTraffic="true"`를 직접 설정합니다.

     ```xml
     <application
         ...
         android:usesCleartextTraffic="true">
     ```

## 관련 가이드

- [광고 적용하기](./ad_guide.md)
- [Exelbid Mediation](./mediation_guide.md)
- [Motiv Partners](./mp_guide.md)

<br/>

>이 문서는 온누리DMC Exelbid 제휴 당사자에 한해 제공되는 자료로 가이드 라인을 포함한 모든 자료의 지적재산권은 주식회사 온누리DMC가 보유합니다.<br/>
Copyright © OnnuriDmc Corp. All rights reserved.
