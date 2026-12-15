# Publishing a Mac installer

Run these steps from the repository root. They package a Universal 2 app separately from your running development copy. For installation instructions, see [the README](../README.md#install).

## Build and sign

Use a Mac with Xcode, an unlocked Developer ID Application signing identity and a working Apple notarytool Keychain profile for the same team. Set `SIGN_IDENTITY`, `TEAM_ID` and the name of the profile in `NOTARY_PROFILE` in your ignored `.env`. Never copy the private key or app-specific password into the checkout.

1. Check the version and build number in `Config/Info.plist`. Move aside earlier outputs in `dist/` and eject any mounted Hi Skydive image.
2. Run the [test plan](testing.md). Use synthetic audio with the actual distribution binary when another app is present at the repository root.
3. Run the commands below. Finder briefly opens the staging volume to store its layout. macOS may request permission to automate Finder.

```zsh
./build --distribution
./Scripts/dmg.zsh
```

Distribution builds use the public identifier from the tracked manifest and contain arm64 and x86_64 executables. The build removes debug symbols before signing. The packaging script renders the [background](../Assets/Installer.svg) at standard and Retina resolutions, links Applications, positions the icons and signs the compressed disk image.

Inspect the mounted image. Check the icon positions, the Applications link, and the absence of personal paths or credentials in the bundle and Finder metadata. Eject the image before requesting notarization.

## Submit to Apple

The following step sends the signed DMG to Apple. Only run it when authorized to publish the release. Apple documents [notarization of the outermost container](https://developer.apple.com/documentation/xcode/packaging-mac-software-for-distribution).

```zsh
source Scripts/config.zsh
version=$(plutil -extract CFBundleShortVersionString raw -o - Config/Info.plist)
file="Hi-Skydive-$version-universal.dmg"
xcrun notarytool submit "dist/$file" --keychain-profile "$NOTARY_PROFILE" --wait
```

Continue only after Apple returns **Accepted**. If the wait is interrupted, use the submission ID with `notarytool info` or `notarytool wait`. Keep the submission ID and report out of the public repository.

```zsh
xcrun stapler staple "dist/$file"
xcrun stapler validate "dist/$file"
codesign --verify --strict --verbose=2 "dist/$file"
hdiutil verify "dist/$file"
spctl --assess --type open --context context:primary-signature -vv "dist/$file"
hdiutil attach -readonly -noautoopen "dist/$file"
codesign --verify --strict --all-architectures --deep "/Volumes/Hi Skydive/Hi Skydive.app"
spctl --assess --type execute -vv "/Volumes/Hi Skydive/Hi Skydive.app"
hdiutil detach "/Volumes/Hi Skydive"
(cd dist && shasum -a 256 "$file" > SHA256SUMS.txt)
```

Both Gatekeeper checks should report **Notarized Developer ID**. Generate the checksum after stapling. A signed app necessarily exposes the public certificate identity and team ID. Keep local environment values, temporary images and private logs out of release notes and source history.

## Publish

Update the download links in each README and make sure the tag and asset names agree. Push the reviewed commits to `main`. Create a GitHub release for that exact commit with `gh release create`, attaching the DMG and `SHA256SUMS.txt`. Download both from the published release into a fresh directory, run `shasum -a 256 -c SHA256SUMS.txt`, validate the ticket again and check the links.
