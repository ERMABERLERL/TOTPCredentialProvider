# Windows x64 build

This source tree builds the native Windows credential provider; it is not converted into a Linux application. The project files have been retargeted from the `v145` toolset to the widely available Visual Studio 2022 `v143` toolset.

## Build locally

1. Install Visual Studio 2022 with **Desktop development with C++** and a Windows 10/11 SDK.
2. Open PowerShell in this folder.
3. Run:

   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\build_windows.ps1
   ```

4. The three deliverables will be copied to `artifacts\`:
   - `TOTPSetup.exe`
   - `TOTPCredentialProvider.dll`
   - `TOTPCredentialProviderFilter.dll`

## Build using GitHub Actions

Push this folder to a GitHub repository, then open **Actions → Build Windows x64 → Run workflow**. The workflow builds on a Windows Server 2022 runner and publishes a downloadable artifact named `TOTPCredentialProvider-x64-Release`. A push to `main` or `master` also triggers a build.

## Important

The pre-existing DLL files in `Setup\` are upstream-provided binaries and are retained as source assets; the build script compiles all three targets from source and the setup project embeds the freshly built DLLs. This package has not been compiled or runtime-tested in this Linux environment. Test installation in a disposable Windows VM with a snapshot and a separate administrator recovery path before using it on a production machine.
