# Android release checklist — NeonSurvivor

This checklist is for preparing a real Android release. A passing GitHub validation workflow is not an Android build and does not replace device testing.

## Project identity
- [ ] Confirm the package identifier is available and registered in the Myket developer panel.
- [ ] Keep the exact same package identifier for every update after the first publication.
- [ ] Set that identifier in Godot's Android export preset under **Version / Package → Unique Name**. The project setting `config/identifier` is project metadata; it does not replace the Android export preset.
- [ ] Confirm the public app title, version name, and version code in the export preset.

Proposed identifier: `com.devmind.neonsurvivor`. This is a proposal only until confirmed in the Myket panel and entered into the Android export preset.

## Build environment
- [ ] Use Godot 4.3 and install the matching Android export templates.
- [ ] Configure the Java SDK and Android SDK required by Godot 4.3.
- [ ] Configure Android launcher icons at the required sizes; verify adaptive and legacy icons on a device.
- [ ] Confirm the required Android architecture(s), target SDK, and package format against the current Myket developer panel before release. Do not assume Google Play requirements automatically apply to Myket.

## Signing and security
- [ ] Create or use the publisher's private release keystore.
- [ ] Store the keystore and passwords outside this public repository.
- [ ] Never commit `export_presets.cfg` if it contains signing credentials.
- [ ] Keep a secure backup of the release keystore and passwords. Losing them may prevent signing future updates with the same identity.
- [ ] Export a non-debug release build and verify its signature.

## Quality assurance
- [ ] Install the release build on a physical Android phone.
- [ ] Test portrait layout, touch joystick, pause/resume, gameplay, upgrades, heroes, save/load, and app restart.
- [ ] Test on at least one lower-spec device if possible; check frame rate, heat, memory use, and loading time.
- [ ] Verify offline operation with network disabled.
- [ ] Check that no debug menus, test labels, or placeholder assets remain.
- [ ] Confirm app name, screenshots, feature graphic, description, privacy disclosures, age rating, and other listing materials against Myket's current panel requirements.

## Current status
- Godot project import/startup and arena smoke test run in GitHub Actions.
- No signed APK/AAB has been generated or tested on a physical device yet.
- Myket's current account-specific submission requirements and package availability have not been verified from the developer panel.
