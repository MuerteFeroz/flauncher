/*
 * FLauncher
 * Copyright (C) 2021  Oscar Rojas
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

/// Un programa publicado por otra app en el sistema de canales de Android TV
/// (TvContract PreviewPrograms/WatchNextPrograms): un episodio, película o
/// contenido puntual que esa app ofrece para mostrarse en el inicio.
class TvProgram {
  final int id;
  final String title;
  final String? posterArtUri;
  final String? intentUri;
  final String? packageName;
  final String? appLabel;

  TvProgram({
    required this.id,
    required this.title,
    this.posterArtUri,
    this.intentUri,
    this.packageName,
    this.appLabel,
  });

  factory TvProgram.fromMap(Map<dynamic, dynamic> map) => TvProgram(
        id: map["id"] as int,
        title: (map["title"] as String?) ?? "",
        posterArtUri: map["posterArtUri"] as String?,
        intentUri: map["intentUri"] as String?,
        packageName: map["packageName"] as String?,
        appLabel: map["appLabel"] as String?,
      );
}

/// Un "canal" publicado por otra app (por ejemplo "Lo nuevo en Netflix"), con
/// los programas que esa app quiere destacar en el inicio del launcher.
class TvChannel {
  final int id;
  final String packageName;
  final String displayName;
  final List<TvProgram> programs;

  TvChannel({
    required this.id,
    required this.packageName,
    required this.displayName,
    required this.programs,
  });

  factory TvChannel.fromMap(Map<dynamic, dynamic> map) => TvChannel(
        id: map["id"] as int,
        packageName: map["packageName"] as String,
        displayName: (map["displayName"] as String?) ?? map["packageName"] as String,
        programs: ((map["programs"] as List?) ?? const [])
            .cast<Map<dynamic, dynamic>>()
            .map(TvProgram.fromMap)
            .toList(),
      );
}
