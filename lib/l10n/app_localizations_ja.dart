// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting => 'お気に入りの写真をきれいなクロスステッチ図案に';

  @override
  String get homeSubhead => '完全オフライン • 本物のDMC＆Anchor刺しゅう糸 • サブスクなし';

  @override
  String get startFromPhoto => '写真から作成';

  @override
  String get startFromPhotoSub => 'アルバムから選ぶかカメラで撮影';

  @override
  String get pickGallery => '写真ライブラリ';

  @override
  String get pickCamera => 'カメラ';

  @override
  String get importOxs => '.OXS図案を読み込む';

  @override
  String get importOxsSub => '標準の .oxs クロスステッチ形式に対応';

  @override
  String get trySampleTitle => 'サンプル図案を試す';

  @override
  String get sampleBotanical => 'ポピーとユーカリ';

  @override
  String get sampleCottageCat => '窓辺の茶トラ猫';

  @override
  String get savedPatternsTitle => '保存した図案';

  @override
  String get savedPatternsEmpty => '保存した図案と刺し進め状況がここに表示されます。';

  @override
  String get nightModeTooltip => 'やさしいナイトモード切替';

  @override
  String get stepPick => '1. 写真';

  @override
  String get stepTune => '2. 調整';

  @override
  String get stepStitch => '3. 刺す';

  @override
  String get tuneTitle => '図案を調整';

  @override
  String get gridSizeLabel => '目数サイズ';

  @override
  String get fabricCountLabel => '布カウント';

  @override
  String get maxColorsLabel => '最大色数';

  @override
  String get antiConfettiLabel => '飛び目軽減';

  @override
  String get antiConfettiHint => '1〜2目だけの孤立した色飛びを馴染ませて刺しやすくします';

  @override
  String get threadBrandLabel => '糸メーカー';

  @override
  String get adjustmentsLabel => '明るさ・トリミング';

  @override
  String get brightnessLabel => '明るさ';

  @override
  String get contrastLabel => 'コントラスト';

  @override
  String get cropSquare => '正方形';

  @override
  String get cropFull => '元の比率';

  @override
  String get cropTight => 'アップ';

  @override
  String get finishedSizeLabel => '仕上がりサイズ';

  @override
  String colorsUsed(Object count) {
    return '$count色';
  }

  @override
  String stitchesCount(Object count) {
    return '$count目';
  }

  @override
  String confettiCount(Object count) {
    return '飛び目 $count目';
  }

  @override
  String get continueToPattern => '保存して開く';

  @override
  String get generatingPattern => '糸の色を合わせています…';

  @override
  String get hubTitle => '図案スタジオ';

  @override
  String get openTracker => 'タップ進捗トラッカー';

  @override
  String get openTrackerSub => '拡大図案 • 1色ハイライト • 刺した目をタップで記録';

  @override
  String get openSkeinList => '刺しゅう糸リスト';

  @override
  String get openSkeinListSub => '布カウントごとの正確な色番と必要本数';

  @override
  String get exportPdf => '印刷用記号PDF';

  @override
  String get exportPdfSub => 'くっきりベクター記号・10×10太線・色番表付き';

  @override
  String get exportSamplePdf => '無料の1ページ目サンプルを出力';

  @override
  String get exportFullPdf => '全ページの印刷用PDFを出力';

  @override
  String get pdfColorMode => 'カラー＋記号';

  @override
  String get pdfMonoMode => 'モノクロ記号';

  @override
  String get skeinListTitle => '刺しゅう糸リスト';

  @override
  String skeinsNeeded(Object count) {
    return '$count本';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$colors色・合計 $skeins本';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$total色中 $checked色を用意済み';
  }

  @override
  String get trackerTitle => 'ステッチトラッカー';

  @override
  String get allColors => 'すべての色';

  @override
  String get markMode => '記録';

  @override
  String get panMode => '移動';

  @override
  String get undoAction => '戻す';

  @override
  String get showSymbols => '記号';

  @override
  String progressDone(Object percent) {
    return '$percent% 完了';
  }

  @override
  String stitchesRemaining(Object count) {
    return '残り $count目';
  }

  @override
  String get paywallTitle => '全ページPDF出力をアンロック';

  @override
  String get paywallSubtitle => '買い切り・サブスクなし。完全オフラインでずっと使えます。';

  @override
  String get paywallBenefitPdf => '複数ページ対応の印刷用ベクター記号PDF';

  @override
  String get paywallBenefitSlots => '図案の保存と進捗トラッカーが無制限';

  @override
  String get paywallBenefitOffline => '完全オフライン＆プライバシー重視 — 一度の購入で永久利用';

  @override
  String get lifetimeProTitle => '買い切り Pro';

  @override
  String get lifetimeProBadge => 'おすすめ';

  @override
  String get lifetimeProDesc => '全ページPDF出力と無制限の図案管理をずっと利用可能';

  @override
  String get pack3Title => '3図案パック';

  @override
  String get pack3Desc => '大きな図案3点分の全ページPDF出力をアンロック';

  @override
  String usePatternCredit(Object remaining) {
    return '図案クレジットを1回使う（残り$remaining）';
  }

  @override
  String get priceLoading => '価格を取得中…';

  @override
  String get priceUnavailable => '利用できません';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get freeSampleNote => '小さな図案（60×60まで）と1ページ目サンプルはいつでも無料です。';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '残り$count回';
  }

  @override
  String get slotLimitReached => '無料版では進行中の図案を1点まで保存できます。買い切りProで無制限に保存できます。';

  @override
  String get importOxsError => 'この .oxs 図案ファイルを読み込めませんでした。';

  @override
  String get exportReady => 'PDFを印刷・共有できます';

  @override
  String get deletePattern => '削除';

  @override
  String get cancel => 'キャンセル';

  @override
  String get close => '閉じる';

  @override
  String get settingsTitle => '設定';

  @override
  String get appearanceSection => '表示';

  @override
  String get warmNightModeTitle => 'やさしいナイトモード';

  @override
  String get warmNightModeSub => '夜の刺しゅうに目にやさしい低反射ダークテーマ';

  @override
  String get unlockSection => 'Pro アンロック';

  @override
  String get moreAppsSection => 'AidaLens 開発者の姉妹アプリ';

  @override
  String get sewLensTitle => 'SewLens — ソーイング型紙';

  @override
  String get sewLensDesc => 'お洋服の写真から自分サイズの印刷用型紙を作成できます';

  @override
  String get aboutFooter => 'AidaLensはDMCおよびAnchorとは提携していない独立アプリです。完全オフライン動作。';

  @override
  String get helpSection => 'ヘルプと法的情報';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get supportLabel => 'サポート';

  @override
  String get rateApp => 'AidaLensを評価';

  @override
  String get linkOpenFailed => 'リンクを開けませんでした。もう一度お試しください。';

  @override
  String get restoreSuccess => '購入を復元しました。';

  @override
  String get restoreNothing => '復元できる以前の購入は見つかりませんでした。';

  @override
  String get restoreFailed => '購入を復元できませんでした。もう一度お試しください。';

  @override
  String get storeUnavailableRetry => 'ストアを利用できません。もう一度お試しください。';

  @override
  String get purchaseFailed => '購入を完了できませんでした。もう一度お試しください。';

  @override
  String get purchaseSuccessLifetime => 'Lifetime Proのロックが解除されました。';

  @override
  String get purchaseSuccessPack => '図案クレジットを3つ追加しました。';
}
