// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting =>
      'Convierte cualquier foto en un gráfico limpio de punto de cruz';

  @override
  String get homeSubhead =>
      '100% sin conexión • Hilos DMC y Anchor reales • Sin suscripción';

  @override
  String get startFromPhoto => 'Empezar con una foto';

  @override
  String get startFromPhotoSub => 'Elige de tu galería o toma una foto nueva';

  @override
  String get pickGallery => 'Galería';

  @override
  String get pickCamera => 'Cámara';

  @override
  String get importOxs => 'Importar gráfico .OXS';

  @override
  String get importOxsSub => 'Abre archivos estándar .oxs de punto de cruz';

  @override
  String get trySampleTitle => 'Probar un diseño de muestra';

  @override
  String get sampleBotanical => 'Amapola y Eucalipto';

  @override
  String get sampleCottageCat => 'Gato en la ventana';

  @override
  String get savedPatternsTitle => 'Tus diseños';

  @override
  String get savedPatternsEmpty =>
      'Los gráficos que guardes aparecerán aquí con tu avance real.';

  @override
  String get nightModeTooltip => 'Alternar modo nocturno cálido';

  @override
  String get stepPick => '1. Foto';

  @override
  String get stepTune => '2. Ajustar';

  @override
  String get stepStitch => '3. Bordar';

  @override
  String get tuneTitle => 'Ajustar gráfico';

  @override
  String get gridSizeLabel => 'Tamaño de cuadrícula';

  @override
  String get fabricCountLabel => 'Tela Aida';

  @override
  String get maxColorsLabel => 'Máx. de colores';

  @override
  String get antiConfettiLabel => 'Anti-Confeti';

  @override
  String get antiConfettiHint =>
      'Une puntadas sueltas de 1–2 cruces para bordar con comodidad';

  @override
  String get threadBrandLabel => 'Marca de hilo';

  @override
  String get adjustmentsLabel => 'Luz y encuadre';

  @override
  String get brightnessLabel => 'Brillo';

  @override
  String get contrastLabel => 'Contraste';

  @override
  String get cropSquare => 'Cuadrado';

  @override
  String get cropFull => 'Original';

  @override
  String get cropTight => 'Acercar';

  @override
  String get finishedSizeLabel => 'Tamaño final';

  @override
  String colorsUsed(Object count) {
    return '$count colores';
  }

  @override
  String stitchesCount(Object count) {
    return '$count puntadas';
  }

  @override
  String confettiCount(Object count) {
    return '$count puntadas sueltas';
  }

  @override
  String get continueToPattern => 'Guardar y abrir';

  @override
  String get generatingPattern => 'Ajustando tonos de hilo…';

  @override
  String get hubTitle => 'Estudio del diseño';

  @override
  String get openTracker => 'Marcador de puntadas';

  @override
  String get openTrackerSub =>
      'Cuadrícula con zoom • Resalta un color • Guarda tu avance';

  @override
  String get openSkeinList => 'Lista de madejas';

  @override
  String get openSkeinListSub => 'Códigos exactos y madejas según tu tela Aida';

  @override
  String get exportPdf => 'PDF imprimible con símbolos';

  @override
  String get exportPdfSub =>
      'Símbolos vectoriales nítidos, cuadrícula 10×10 y leyenda';

  @override
  String get exportSamplePdf => 'Exportar muestra gratis (Página 1)';

  @override
  String get exportFullPdf => 'Exportar PDF multipágina completo';

  @override
  String get pdfColorMode => 'Color + Símbolos';

  @override
  String get pdfMonoMode => 'Símbolos monocromo';

  @override
  String get skeinListTitle => 'Lista de madejas';

  @override
  String skeinsNeeded(Object count) {
    return '$count madejas';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$skeins madejas en $colors colores';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$checked de $total listas';
  }

  @override
  String get trackerTitle => 'Seguimiento de puntadas';

  @override
  String get allColors => 'Todos';

  @override
  String get markMode => 'Marcar';

  @override
  String get panMode => 'Mover';

  @override
  String get undoAction => 'Deshacer';

  @override
  String get showSymbols => 'Símbolos';

  @override
  String progressDone(Object percent) {
    return '$percent% listo';
  }

  @override
  String stitchesRemaining(Object count) {
    return 'Faltan $count';
  }

  @override
  String get paywallTitle => 'Desbloquea PDFs completos';

  @override
  String get paywallSubtitle =>
      'Pago único. Funciona sin conexión y sin suscripciones.';

  @override
  String get paywallBenefitPdf =>
      'PDFs vectoriales multipágina completos listos para imprimir';

  @override
  String get paywallBenefitSlots =>
      'Diseños guardados y seguimiento activo ilimitados';

  @override
  String get paywallBenefitOffline =>
      '100% privado y sin conexión — paga una vez, borda siempre';

  @override
  String get lifetimeProTitle => 'Pro de por vida';

  @override
  String get lifetimeProBadge => 'Mejor valor';

  @override
  String get lifetimeProDesc =>
      'Exports PDF completos y proyectos ilimitados para siempre';

  @override
  String get pack3Title => 'Paquete de 3 diseños';

  @override
  String get pack3Desc =>
      'Desbloquea la exportación completa de 3 gráficos grandes';

  @override
  String usePatternCredit(Object remaining) {
    return 'Usar 1 crédito (quedan $remaining)';
  }

  @override
  String get priceLoading => 'Cargando precio…';

  @override
  String get priceUnavailable => 'No disponible';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get freeSampleNote =>
      'Los gráficos pequeños (hasta 60×60) y la Página 1 de muestra son siempre gratis.';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '$count créditos';
  }

  @override
  String get slotLimitReached =>
      'La versión gratuita incluye 1 proyecto activo. Desbloquea Pro de por vida para proyectos ilimitados.';

  @override
  String get importOxsError => 'No se pudo leer este archivo .oxs.';

  @override
  String get exportReady => 'PDF listo para imprimir o compartir';

  @override
  String get deletePattern => 'Eliminar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get appearanceSection => 'Apariencia';

  @override
  String get warmNightModeTitle => 'Modo nocturno cálido';

  @override
  String get warmNightModeSub =>
      'Tema cálido sin deslumbramiento para bordar de noche';

  @override
  String get unlockSection => 'Desbloqueo Pro';

  @override
  String get moreAppsSection => 'Del creador de AidaLens';

  @override
  String get sewLensTitle => 'SewLens — Patrones de costura';

  @override
  String get sewLensDesc =>
      'Convierte fotos de prendas en patrones imprimibles a tu medida';

  @override
  String get aboutFooter =>
      'AidaLens es una app independiente, no afiliada con DMC ni Anchor. 100% sin conexión.';

  @override
  String get helpSection => 'Ayuda y aspectos legales';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get supportLabel => 'Soporte';

  @override
  String get rateApp => 'Valorar AidaLens';

  @override
  String get linkOpenFailed =>
      'No se pudo abrir ese enlace. Inténtalo de nuevo.';

  @override
  String get restoreSuccess => 'Compras restauradas.';

  @override
  String get restoreNothing =>
      'No se encontraron compras anteriores para restaurar.';

  @override
  String get restoreFailed =>
      'No se pudieron restaurar las compras. Inténtalo de nuevo.';

  @override
  String get storeUnavailableRetry =>
      'Tienda no disponible — inténtalo de nuevo.';

  @override
  String get purchaseFailed =>
      'No se pudo completar la compra. Inténtalo de nuevo.';

  @override
  String get purchaseSuccessLifetime => 'Lifetime Pro está desbloqueado.';

  @override
  String get purchaseSuccessPack => 'Se añadieron 3 créditos de patrón.';
}
