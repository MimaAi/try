Automa - Desktop wrapper (JavaFX)
================================

Quick overview
--------------

- This folder contains a minimal JavaFX wrapper that loads a static web build of the Automa UI from `resources/static/index.html` using a `WebView`.
- The recommended workflow is to build the web UI first (from the root project) then copy the build output into `desktop-java/src/main/resources/static/` replacing the placeholder.

Build steps (developer machine)
------------------------------

1. Build the web app (from project root):

```bash
# from /workspaces/automa
npm install
npm run build
```

The webpack build outputs the static files used for the extension. Copy the relevant output (the folder containing `index.html`, CSS, JS, assets) into the Java resources directory:

```bash
# Example (adjust paths according to your build output)
rm -rf desktop-java/src/main/resources/static/*
cp -r dist/* desktop-java/src/main/resources/static/
```

2. Build the JavaFX application (requires JDK 17+):

```bash
cd desktop-java
mvn -U clean package
```

This creates `target/automa-desktop-0.1.0-jar-with-dependencies.jar` which you can run with:

```bash
java -jar target/automa-desktop-0.1.0-jar-with-dependencies.jar
```

Packaging notes
---------------

- Windows 7 32-bit:
  - You will need a 32-bit JRE/JDK (Java 17 32-bit) and `jpackage` that matches the target platform.
  - Cross-building an installer for Win32 from Linux is not reliably supported — best to run `jpackage` on a Windows 32-bit or 64-bit machine (or use a CI runner targeting Windows). Alternatively use `launch4j` plus NSIS/Inno Setup.

- Linux arm64:
  - Build on an arm64 machine or use a cross-compile toolchain. Use `jlink`/`jpackage` to create a runtime image for arm64.

Example jpackage (run on the target OS / matching arch):

```bash
# Example for Linux (arm64) on arm64 host
jpackage --type app-image --name AutomaDesktop \
  --input target --main-jar automa-desktop-0.1.0-jar-with-dependencies.jar \
  --main-class app.automa.desktop.Main
```

Limitations & next steps
------------------------

- The `WebView` engine may not fully match modern Chromium browsers; some web features may not work. For best compatibility consider embedding Chromium (JCEF/JxBrowser), which is more complex to build and may have licensing costs.
- Mapping browser-extension APIs (tabs, content script access, extension storage, permissions) to native desktop equivalents requires additional implementation. The current wrapper only hosts the UI; background features must be re-implemented or proxied.

If you'd like, I can:
- Implement an automatic copy step that runs `npm run build` and copies files into the Java resources, then builds the fat JAR.
- Add `jpackage` config and CI scripts for building artifacts (note: Windows exe building usually requires a Windows build agent).

Automated scripts included
-------------------------

- Root npm script: `npm run build:desktop` — runs the web build, copies the output into `desktop-java/src/main/resources/static/` and then builds the Java package with Maven.
- Copy helper: `utils/copy-build-to-desktop.js` is used by the npm script.
- `desktop-java/scripts/package-jpackage.sh` contains example `jpackage` commands for creating platform artifacts (run on matching host/architecture).

Example: run full automated flow on a Linux machine (or CI runner):

```bash
npm run build:desktop
cd desktop-java
./scripts/package-jpackage.sh local
```

For Windows 7 32-bit: run `jpackage` on a Windows 32-bit host with a matching JDK (or use `launch4j` + Inno Setup). See notes above.
