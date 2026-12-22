# The Sylheti Vibe — Flutter Android source

A bilingual (Bangla/English), no-login public folk-music app connected to the configured Supabase project.

## Implemented in this source revision
- Loads artist records from `public.artists`.
- Loads published songs from `public.songs`, including artist-specific song lists.
- Plays uploaded MP3 files from each song's `audio_url` using `just_audio`.
- Loads the live radio stream URL and station titles from `public.radio_settings`.
- Purple two-column artist UI and three main tabs, based on the supplied app references.
- Language toggle for Bangla and English.
- GitHub Actions workflow to build a release APK.

## Build APK
1. Install Flutter stable and Android Studio (Android SDK) on a computer. This source archive contains Dart/app files; Flutter generates the standard Android platform folder with the command below.
2. Extract this ZIP and open the `the_sylheti_vibe` folder in Android Studio, or run:
   ```bash
   flutter create . --platforms android --org com.thesylhetivibe
   flutter pub get
   flutter build apk --release
   ```
3. APK output: `build/app/outputs/flutter-apk/app-release.apk`.

A GitHub Actions workflow is included at `.github/workflows/build-apk.yml`. Push the project to a GitHub repository and run the workflow to obtain an APK artifact without installing Flutter locally.

## Supabase configuration
The project URL and publishable key are configured in `lib/services/backend_config.dart`. These are public client values, not service-role secrets. Never place a Supabase secret/service-role key in a mobile app.

Expected table columns:
- `artists`: `id`, `name_bn`, `name_en`, `bio_bn`, `bio_en`, `image_url`
- `songs`: `id`, `artist_id`, `title_bn`, `title_en`, `singer`, `audio_url`, `cover_url`, `is_published`, `created_at`
- `radio_settings`: `id`, `stream_url`, `title_bn`, `title_en`

The mobile app is read-only and requires public SELECT policies for artists, published songs and radio settings. Song files and artist images should be readable from public `music` and `artist-images` buckets. Admin writes remain in the separate admin panel.

## Notes / remaining production work
- A working live radio endpoint must be entered through the Admin Panel; the app reads it from `radio_settings`.
- Test the actual Supabase rows and URLs on a device. A Storage file existing does not prove the `songs.audio_url` and `cover_url` columns contain its public URL.
- Background playback, lock-screen media controls, search, favourites, playlist, album management and full accessibility/localization QA are not included in this first connected build.
- This environment does not have the Flutter SDK/Android build toolchain, so an APK has not been compiled here. The complete Flutter source and a reproducible APK workflow are included.

## Live radio placeholder
The Live Radio screen is included even when no stream URL is configured. It displays a Bengali/English “coming soon” message and keeps playback disabled until the admin adds a valid HTTPS stream URL through the admin panel. No placeholder or invented stream URL is used.

## Build APK
The repository includes `.github/workflows/build-apk.yml`. Push the extracted project to a GitHub repository, then open Actions → Build Android APK → Run workflow. Download the `the-sylheti-vibe-release-apk` artifact after the workflow succeeds. The ZIP is source code; it is not itself an installed APK.
