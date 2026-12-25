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

package me.efesser.flauncher;

import android.content.ContentResolver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.media.tv.TvContract;
import android.net.Uri;
import android.os.Build;

import androidx.annotation.RequiresApi;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.Serializable;
import java.net.URL;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Lee los "Canales"/Watch Next que otras apps (Netflix, YouTube, Prime, etc.) publican para el
 * launcher de Android TV (TvContract.Channels/PreviewPrograms/WatchNextPrograms), para mostrar
 * filas de contenido real en el inicio, como hace el launcher nativo de Google TV.
 *
 * El sistema solo deja leer canales de otras apps a quien tenga el rol de Home/leanback launcher
 * (o sea permiso de sistema); en muchos dispositivos sideloaded esto devuelve vacío o lanza
 * SecurityException, así que todo acá falla en silencio hacia una lista vacía.
 */
@RequiresApi(api = Build.VERSION_CODES.O)
public class TvChannelsHelper {

    public static List<Map<String, Serializable>> getChannels(Context context) {
        List<Map<String, Serializable>> result = new ArrayList<>();
        ContentResolver resolver = context.getContentResolver();
        String ownPackage = context.getPackageName();
        PackageManager packageManager = context.getPackageManager();

        String[] channelProjection = {
                TvContract.Channels._ID,
                TvContract.Channels.COLUMN_PACKAGE_NAME,
                TvContract.Channels.COLUMN_DISPLAY_NAME,
        };

        try (Cursor channelsCursor = resolver.query(
                TvContract.Channels.CONTENT_URI, channelProjection, null, null, null)) {
            if (channelsCursor == null) {
                return result;
            }

            while (channelsCursor.moveToNext()) {
                long channelId = channelsCursor.getLong(0);
                String packageName = channelsCursor.getString(1);
                String displayName = channelsCursor.getString(2);

                if (packageName == null || packageName.equals(ownPackage)) {
                    continue;
                }

                List<Map<String, Serializable>> programs = getPreviewPrograms(resolver, channelId);
                if (programs.isEmpty()) {
                    continue;
                }

                String appLabel = packageName;
                try {
                    ApplicationInfo info = packageManager.getApplicationInfo(packageName, 0);
                    appLabel = packageManager.getApplicationLabel(info).toString();
                } catch (PackageManager.NameNotFoundException ignored) { }

                Map<String, Serializable> channelMap = new HashMap<>();
                channelMap.put("id", channelId);
                channelMap.put("packageName", packageName);
                channelMap.put("displayName", (displayName != null && !displayName.isEmpty()) ? displayName : appLabel);
                channelMap.put("programs", (Serializable) programs);
                result.add(channelMap);
            }
        } catch (SecurityException ignored) {
            // La app no tiene permiso para leer canales de otros paquetes en este dispositivo.
        }

        return result;
    }

    private static List<Map<String, Serializable>> getPreviewPrograms(ContentResolver resolver, long channelId) {
        List<Map<String, Serializable>> programs = new ArrayList<>();

        String[] projection = {
                TvContract.PreviewPrograms._ID,
                TvContract.PreviewPrograms.COLUMN_TITLE,
                TvContract.PreviewPrograms.COLUMN_POSTER_ART_URI,
                TvContract.PreviewPrograms.COLUMN_INTENT_URI,
        };
        String selection = TvContract.PreviewPrograms.COLUMN_CHANNEL_ID + " = ?";
        String[] selectionArgs = {String.valueOf(channelId)};
        String sortOrder = TvContract.PreviewPrograms.COLUMN_WEIGHT + " DESC";

        try (Cursor cursor = resolver.query(
                TvContract.PreviewPrograms.CONTENT_URI, projection, selection, selectionArgs, sortOrder)) {
            if (cursor == null) {
                return programs;
            }

            while (cursor.moveToNext()) {
                Map<String, Serializable> programMap = new HashMap<>();
                programMap.put("id", cursor.getLong(0));
                programMap.put("title", cursor.getString(1));
                programMap.put("posterArtUri", cursor.getString(2));
                programMap.put("intentUri", cursor.getString(3));
                programs.add(programMap);
            }
        }

        return programs;
    }

    public static List<Map<String, Serializable>> getWatchNextPrograms(Context context) {
        List<Map<String, Serializable>> programs = new ArrayList<>();
        ContentResolver resolver = context.getContentResolver();
        PackageManager packageManager = context.getPackageManager();

        String[] projection = {
                TvContract.WatchNextPrograms._ID,
                TvContract.WatchNextPrograms.COLUMN_PACKAGE_NAME,
                TvContract.WatchNextPrograms.COLUMN_TITLE,
                TvContract.WatchNextPrograms.COLUMN_POSTER_ART_URI,
                TvContract.WatchNextPrograms.COLUMN_INTENT_URI,
        };

        try (Cursor cursor = resolver.query(
                TvContract.WatchNextPrograms.CONTENT_URI, projection, null, null, null)) {
            if (cursor == null) {
                return programs;
            }

            while (cursor.moveToNext()) {
                String packageName = cursor.getString(1);
                String appLabel = packageName;
                if (packageName != null) {
                    try {
                        ApplicationInfo info = packageManager.getApplicationInfo(packageName, 0);
                        appLabel = packageManager.getApplicationLabel(info).toString();
                    } catch (PackageManager.NameNotFoundException ignored) { }
                }

                Map<String, Serializable> programMap = new HashMap<>();
                programMap.put("id", cursor.getLong(0));
                programMap.put("packageName", packageName);
                programMap.put("appLabel", appLabel);
                programMap.put("title", cursor.getString(2));
                programMap.put("posterArtUri", cursor.getString(3));
                programMap.put("intentUri", cursor.getString(4));
                programs.add(programMap);
            }
        } catch (SecurityException ignored) { }

        return programs;
    }

    public static byte[] loadPoster(Context context, String uriString) {
        if (uriString == null || uriString.isEmpty()) {
            return new byte[0];
        }

        try (InputStream input = openPosterStream(context, uriString)) {
            if (input == null) {
                return new byte[0];
            }

            ByteArrayOutputStream output = new ByteArrayOutputStream();
            byte[] buffer = new byte[8192];
            int read;
            while ((read = input.read(buffer)) != -1) {
                output.write(buffer, 0, read);
            }
            return output.toByteArray();
        } catch (Exception e) {
            return new byte[0];
        }
    }

    private static InputStream openPosterStream(Context context, String uriString) throws Exception {
        Uri uri = Uri.parse(uriString);
        String scheme = uri.getScheme();

        if ("http".equals(scheme) || "https".equals(scheme)) {
            return new URL(uriString).openStream();
        }

        return context.getContentResolver().openInputStream(uri);
    }

    public static boolean launchProgram(Context context, String intentUriString) {
        if (intentUriString == null || intentUriString.isEmpty()) {
            return false;
        }

        try {
            Intent intent = Intent.parseUri(intentUriString, Intent.URI_INTENT_SCHEME);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            context.startActivity(intent);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}
