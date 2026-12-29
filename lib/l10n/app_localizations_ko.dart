// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting => '어떤 사진이든 깔끔한 십자수 도안으로';

  @override
  String get homeSubhead => '100% 오프라인 • 실제 DMC & Anchor 실 색상 • 구독 없음';

  @override
  String get startFromPhoto => '사진으로 시작하기';

  @override
  String get startFromPhotoSub => '앨범에서 고르거나 새 사진을 촬영하세요';

  @override
  String get pickGallery => '사진 보관함';

  @override
  String get pickCamera => '카메라';

  @override
  String get importOxs => '.OXS 도안 가져오기';

  @override
  String get importOxsSub => '표준 .oxs 십자수 파일 열기';

  @override
  String get trySampleTitle => '샘플 도안 바로 체험';

  @override
  String get sampleBotanical => '양귀비와 유칼립투스';

  @override
  String get sampleCottageCat => '창가 치즈 고양이';

  @override
  String get savedPatternsTitle => '내 도안';

  @override
  String get savedPatternsEmpty => '저장한 도안과 실시간 수놓기 진행률이 여기에 표시됩니다.';

  @override
  String get nightModeTooltip => '따뜻한 야간 모드 전환';

  @override
  String get stepPick => '1. 사진';

  @override
  String get stepTune => '2. 조정';

  @override
  String get stepStitch => '3. 수놓기';

  @override
  String get tuneTitle => '도안 조정';

  @override
  String get gridSizeLabel => '격자 크기';

  @override
  String get fabricCountLabel => '원단 카운트';

  @override
  String get maxColorsLabel => '최대 색상 수';

  @override
  String get antiConfettiLabel => '안티 콘페티';

  @override
  String get antiConfettiHint => '1~2칸씩 튀는 잔땀을 정리해 수놓기 편하게 만듭니다';

  @override
  String get threadBrandLabel => '실 브랜드';

  @override
  String get adjustmentsLabel => '밝기 및 자르기';

  @override
  String get brightnessLabel => '밝기';

  @override
  String get contrastLabel => '대비';

  @override
  String get cropSquare => '정사각형';

  @override
  String get cropFull => '원본';

  @override
  String get cropTight => '확대';

  @override
  String get finishedSizeLabel => '완성 크기';

  @override
  String colorsUsed(Object count) {
    return '$count색';
  }

  @override
  String stitchesCount(Object count) {
    return '$count땀';
  }

  @override
  String confettiCount(Object count) {
    return '잔땀 $count칸';
  }

  @override
  String get continueToPattern => '저장하고 열기';

  @override
  String get generatingPattern => '실 색상 매칭 중…';

  @override
  String get hubTitle => '도안 스튜디오';

  @override
  String get openTracker => '터치 진행 트래커';

  @override
  String get openTrackerSub => '확대 가능한 도안 • 한 색상 강조 • 실시간 진행률';

  @override
  String get openSkeinList => '실타래 쇼핑 리스트';

  @override
  String get openSkeinListSub => '원단에 맞는 정확한 실 번호와 필요 타래 수';

  @override
  String get exportPdf => '인쇄용 기호 PDF';

  @override
  String get exportPdfSub => '선명한 벡터 기호, 10×10 굵은 격자 및 색상표';

  @override
  String get exportSamplePdf => '무료 1페이지 샘플 내보내기';

  @override
  String get exportFullPdf => '전체 다중 페이지 PDF 내보내기';

  @override
  String get pdfColorMode => '컬러 + 기호';

  @override
  String get pdfMonoMode => '흑백 기호';

  @override
  String get skeinListTitle => '실타래 쇼핑 리스트';

  @override
  String skeinsNeeded(Object count) {
    return '$count타래';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$colors색 총 $skeins타래';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$total개 중 $checked개 준비됨';
  }

  @override
  String get trackerTitle => '십자수 트래커';

  @override
  String get allColors => '전체 색상';

  @override
  String get markMode => '체크';

  @override
  String get panMode => '이동';

  @override
  String get undoAction => '되돌리기';

  @override
  String get showSymbols => '기호';

  @override
  String progressDone(Object percent) {
    return '$percent% 완료';
  }

  @override
  String stitchesRemaining(Object count) {
    return '$count땀 남음';
  }

  @override
  String get paywallTitle => '전체 PDF 내보내기 잠금 해제';

  @override
  String get paywallSubtitle => '구독 없는 1회 결제. 인터넷 없이 100% 오프라인 동작.';

  @override
  String get paywallBenefitPdf => '인쇄용 전체 다중 페이지 벡터 기호 PDF';

  @override
  String get paywallBenefitSlots => '무제한 도안 저장 및 진행률 트래커';

  @override
  String get paywallBenefitOffline => '100% 비공개 오프라인 — 한 번 결제로 평생 사용';

  @override
  String get lifetimeProTitle => '평생 Pro';

  @override
  String get lifetimeProBadge => '추천';

  @override
  String get lifetimeProDesc => '전체 PDF 내보내기 및 무제한 프로젝트 평생 이용';

  @override
  String get pack3Title => '도안 3개 팩';

  @override
  String get pack3Desc => '큰 도안 3개의 전체 PDF 내보내기 잠금 해제';

  @override
  String usePatternCredit(Object remaining) {
    return '도안 크레딧 1개 사용 ($remaining개 남음)';
  }

  @override
  String get priceLoading => '가격 불러오는 중…';

  @override
  String get priceUnavailable => '사용 불가';

  @override
  String get restorePurchases => '구매 복원';

  @override
  String get freeSampleNote => '작은 격자(60×60 이하)와 1페이지 샘플은 항상 무료입니다.';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '크레딧 $count';
  }

  @override
  String get slotLimitReached => '무료 버전은 활성 프로젝트 1개를 지원합니다. 평생 Pro로 무제한 저장하세요.';

  @override
  String get importOxsError => '해당 .oxs 도안 파일을 읽을 수 없습니다.';

  @override
  String get exportReady => 'PDF를 인쇄하거나 공유할 준비가 되었습니다';

  @override
  String get deletePattern => '삭제';

  @override
  String get cancel => '취소';

  @override
  String get close => '닫기';

  @override
  String get settingsTitle => '설정';

  @override
  String get appearanceSection => '화면 표시';

  @override
  String get warmNightModeTitle => '따뜻한 야간 모드';

  @override
  String get warmNightModeSub => '저녁 수놓기에 눈이 편안한 저반사 다크 테마';

  @override
  String get unlockSection => 'Pro 잠금 해제';

  @override
  String get moreAppsSection => 'AidaLens 제작자의 다른 앱';

  @override
  String get sewLensTitle => 'SewLens — 재봉 패턴';

  @override
  String get sewLensDesc => '옷 사진을 맞춤 인쇄용 재봉 패턴으로 변환해 보세요';

  @override
  String get aboutFooter =>
      'AidaLens는 DMC 또는 Anchor와 제휴하지 않은 독립 앱입니다. 100% 오프라인 동작.';

  @override
  String get helpSection => '도움말 및 법적 고지';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get supportLabel => '지원';

  @override
  String get rateApp => 'AidaLens 평가하기';

  @override
  String get linkOpenFailed => '링크를 열 수 없습니다. 다시 시도해 주세요.';

  @override
  String get restoreSuccess => '구매 내역을 복원했습니다.';

  @override
  String get restoreNothing => '복원할 이전 구매 내역이 없습니다.';

  @override
  String get restoreFailed => '구매 내역을 복원하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get storeUnavailableRetry => '스토어를 사용할 수 없습니다. 다시 시도해 주세요.';

  @override
  String get purchaseFailed => '구매를 완료하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get purchaseSuccessLifetime => 'Lifetime Pro가 잠금 해제되었습니다.';

  @override
  String get purchaseSuccessPack => '도안 크레딧 3개가 추가되었습니다.';
}
