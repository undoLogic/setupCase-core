# iOS (init-mobile/ios)

SetupCase by undoLogic.

> **Coming soon.** Nothing in this folder is ready to use yet.

## Planned

iOS will follow the same three app levels as Android (see `../android/level3/README.md`):

1. **Web + PWA:** already works on iPhone through the CakePHP app ("Add to Home Screen" in Safari).
2. **Store app (Capacitor):** shared project for iOS and Android, in `init-mobile/level2/`. Not tested yet.
3. **Native (Swift):** separate iOS project, for deep hardware needs. Coming soon.

## Planned structure (coming soon)

```
init-mobile/ios/
  README.md      this file
  template/      boilerplate Xcode project (coming soon)
```

Like Android, the template would be copied into `sourceFilesIOS/` at the project root, next to `sourceFiles/` and `sourceFilesAndroid/`. Coming soon.

## Notes for later

- iOS builds need a Mac with Xcode; they can't run in Docker on Linux.
- App Store distribution needs an Apple Developer account (yearly fee).
- Apple often rejects apps that are only a website in a wrapper, so level 2 apps need real native features.
