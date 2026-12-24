/// Clasificación por defecto de apps conocidas en las categorías iniciales
/// de FLauncherPro (Streaming / Juegos / Herramientas), usada una sola vez
/// cuando se crea la base de datos por primera vez.
class DefaultCategories {
  DefaultCategories._();

  static const Set<String> streaming = {
    "com.amazon.amazonvideo.livingroom", // Prime Video
    "com.crunchyroll.crunchyroid", // Crunchyroll
    "com.disney.disneyplus", // Disney+
    "com.google.android.videos", // Google Play Películas
    "com.google.android.youtube.tv", // YouTube
    "com.google.android.youtube.tvmusic", // YouTube Music
    "com.netflix.ninja", // Netflix
    "com.plexapp.android", // Plex
    "com.tdtchannels.player", // TDTChannels Player
    "com.wbd.stream", // HBO Max
    "org.smarttube.stable", // SmartTube
    "tv.pluto.android", // Pluto TV
    "org.xbmc.kodi", // Kodi
    "com.hoppr.androidtv.thumper.prodtv", // hopprTV
    "com.droidlogic.android.tv", // TV (en vivo)
  };

  static const Set<String> juegos = {
    "com.google.android.play.games", // Play Juegos
    "com.figuras.bodtele", // Book of Dungeon
    "com.figuras.islavolcanica", // Isla Volcánica
    "com.limelight", // Moonlight
    "tv.parsec.client", // Parsec
  };

  static const Set<String> herramientas = {
    "ch.protonvpn.android", // Proton VPN
    "com.alphainventor.filemanager", // Gestor de archivos +
    "com.android.vending", // Play Store
    "com.apkmirror.helper.prod", // APKMirror Installer
    "com.cybercat.acbridge", // ACBridge
    "com.esaba.downloader", // Downloader
    "com.internet.tvbrowser", // NAVEGADOR
    "com.android.tv.settings", // Ajustes
  };

  /// Apps destacadas que aparecen primero, en su propia categoría.
  static const Set<String> favoritos = {
    "org.smarttube.stable", // SmartTube
    "com.netflix.ninja", // Netflix
    "com.amazon.amazonvideo.livingroom", // Prime Video
    "com.disney.disneyplus", // Disney+
    "com.plexapp.android", // Plex
    "com.google.android.youtube.tv", // YouTube
    "com.tdtchannels.player", // TDTChannels Player
  };

  /// Apps que se ocultan por defecto (quedan instaladas y usables, pero
  /// no se muestran en la parrilla; el usuario puede revelarlas desde
  /// Ajustes > Aplicaciones > Ocultas).
  static const Set<String> hiddenByDefault = {
    "com.cybercat.acbridge", // ACBridge
    "me.efesser.flauncher", // el propio launcher
  };
}
