# Stock Mod Templates from Cities: Skylines II

> Reference maintainer(s): @toverux

This is a repo containing the two unpacked mod templates from the CS2 official modding tooclhain.

The purpose of this repository is to track changes in templates and tag versions of the game for each change.

- The `dotnet` directory contains a C# mod deployed using `dotnet new csiimod`.
- The `ui` directory contains a UI mod deployed using `npm x create-csii-ui-mod`.

To update the templates, install the modding toolchain and run `./update.ps1` in PowerShell. It also runs on Linux under
`pwsh`, once the toolchain is set up by hand: it reads the game folder from `CSII_INSTALLATIONPATH`.
