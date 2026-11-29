{
  description = "Flutter + Android development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system (pkgsFor system));
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
            android_sdk.accept_license = true;
          };
        };

      # Versions expected by Flutter 3.50 (FlutterExtension.kt) and AGP 9.3.
      # The SDK in the Nix store is read-only: Gradle cannot download what is
      # missing here, so keep these in step with android/app/build.gradle.kts.
      platformVersion = "36";
      ndkVersion = "28.2.13676358";
      abiFor = system: if nixpkgs.lib.hasPrefix "aarch64" system then "arm64-v8a" else "x86_64";

      androidSdkArgs = system: {
        # Plugins compile against their own SDK level (firebase_core uses 34).
        platformVersions = [
          "34"
          "35"
          platformVersion
        ];
        buildToolsVersions = [
          "35.0.0"
          "36.0.0"
        ];
        includeNDK = true;
        ndkVersions = [ ndkVersion ];
        cmakeVersions = [ "3.22.1" ];
        includeEmulator = true;
        includeSystemImages = true;
        systemImageTypes = [ "google_apis_playstore" ];
        abiVersions = [ (abiFor system) ];
      };
    in
    {
      devShells = forAllSystems (
        system: pkgs:
        let
          androidSdk = (pkgs.androidenv.composeAndroidPackages (androidSdkArgs system)).androidsdk;
          sdkRoot = "${androidSdk}/libexec/android-sdk";
        in
        {
          # No C toolchain from Nix: native code (e.g. the objective_c package that
          # `flutter test` builds on macOS) must use the system one, Xcode on macOS.
          default = pkgs.mkShellNoCC {
            packages = [
              pkgs.flutter
              pkgs.jdk17
              androidSdk
              pkgs.firebase-tools
            ];

            ANDROID_HOME = sdkRoot;
            ANDROID_SDK_ROOT = sdkRoot;
            ANDROID_NDK_HOME = "${sdkRoot}/ndk/${ndkVersion}";
            JAVA_HOME = pkgs.jdk17.home;

            # The aapt2 that Gradle downloads from Maven does not run on NixOS.
            GRADLE_OPTS = pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux "-Dorg.gradle.project.android.aapt2FromMavenOverride=${sdkRoot}/build-tools/36.0.0/aapt2";

            shellHook = ''
              # flutterfire_cli is installed with `dart pub global activate flutterfire_cli`.
              export PATH="$HOME/.pub-cache/bin:$PATH"
            '';
          };
        }
      );

      packages = forAllSystems (
        system: pkgs: {
          emulator = pkgs.androidenv.emulateApp {
            name = "emulator";
            deviceName = "pixel";
            inherit platformVersion;
            abiVersion = abiFor system;
            systemImageType = "google_apis_playstore";
            # Persistent device, so the Google account sign-in survives restarts.
            androidUserHome = "$HOME/.android";
            configOptions = {
              "hw.gpu.enabled" = "yes";
              "hw.gpu.mode" = "auto";
              "hw.ramSize" = "4096";
              "hw.keyboard" = "yes";
              "disk.dataPartition.size" = "8G";
            };
            sdkExtraArgs = androidSdkArgs system;
          };
        }
      );

      apps = forAllSystems (
        system: _: {
          emulator = {
            type = "app";
            program = "${self.packages.${system}.emulator}/bin/run-test-emulator";
          };
        }
      );
    };
}
