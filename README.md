# SmartTube 32.99.3

Unofficial build based on [SmartTube](https://github.com/yuliskov/SmartTube) by yuliskov and contributors. Fixes a bug that would bring app to foreground upon a get\_status request from mobile playback and adds the option to bring app to foreground upon media control under the remote tab in settings. ChatGPT's astra 6.3 was used to find the bug and add this option. The original MIT license is included.

## Install and use

Install the universal APK for SmartTube 32.99.3 on your Android TV or Fire TV device. It has separate settings and pairing data. The original SmartTube installation can stay installed. Link your phone to this copy when testing. If another copy handles casting or media keys, close that copy before testing.

Go to Settings → Remote control → Bring SmartTube to the foreground on media controls.

* Off by default. Play, pause, seek, fast-forward, rewind, next and previous control an existing session without requesting focus. When there is no player, a transport command alone will not reopen the last video.
* On. A transport command delivered to SmartTube can bring the player forward.
* Either setting. A GET\_STATE poll reports playback state without requesting focus. Explicitly casting a new video still opens it. This preference does not intercept buttons that the OS delivers to another app.

This fork skips automatic checks for official builds. Install future fork updates signed with the same key. To remove it, uninstall the unofficial build after checking its version in Android settings. Do not uninstall your original app.

## Source and testing

This branch includes the changes to [SmartTube 32.99](https://github.com/yuliskov/SmartTube/commit/c056940aa7074b767f610992f6b4c1b0c6f49c24). The Android package is 'org.smarttube.community'. It installs separately from other versions. Pair your phone again after installing.

Initialize the submodules with git submodule update --init --recursive. Use JDK 17 and the upstream Android SDK setup. Run Test-Transport.ps1 from the repository root in PowerShell. It checks 48 simulated remote commands and status requests against a mock player. The device checks below cover Android focus behavior.

For the community build, run gradlew.bat :smarttubetv:assembleStstableRelease -PsmartTubeCommunity and sign the resulting universal APK with your own release key. The signing key is private and is not included. Independent builds need their own signing identity.

## Device checks for contributors

1. Start playback with background playback enabled and switch to another app.
2. With the switch off, use a linked phone to pause, resume, seek and change videos. Confirm the foreground app stays visible.
3. Repeat with the switch on and confirm the player comes forward. Test Android media buttons when SmartTube owns the media session.
4. With both settings, check that a passive phone status refresh never opens SmartTube. Also test explicitly casting a new video.
5. Restart and verify that the switch remains as selected.

