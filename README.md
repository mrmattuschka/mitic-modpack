# mitic-modpack
Mod It Till It Crashes - MC Modpack

Dev dependencies:
- packwiz
- Java
- packwiz-installer-bootstrap (for testing; the bootstrap JAR)
- HeadlessMC (for testing; a configured account is required)

Test setup:
```bash
headlessmc launch --packwiz temp/headlessmc-test/pack.toml client neoforge

```

## Headless modpack test

On Linux, run **Tasks: Run Test Task** in VS Code. The task starts `packwiz serve` on port 8080, waits for it to be ready, installs the current client pack into `temp/headlessmc-test`, and launches it with HeadlessMC's headless LWJGL mode.

The bootstrap JAR is not committed. Set `PACKWIZ_INSTALLER_BOOTSTRAP_JAR` to its path, or place it at the repository root as `packwiz-installer-bootstrap.jar`. HeadlessMC must be on `PATH` with a working account configured; run `headlessmc account login` first if needed, or override its executable with `HEADLESSMC_BIN`.

HeadlessMC expects the NeoForge build identifier rather than the full packwiz loader version when resolving a pack manifest. The test script writes a local `hmc-pack.toml` with that compatible identifier (for example, `233` for packwiz's `21.1.233`); installation still uses the live, unchanged packwiz manifest.

The first run reports a missing test world. Create `PackwizHeadlessTest` once by launching `temp/headlessmc-test/hmc-pack.toml` with `headlessmc launch --packwiz temp/headlessmc-test/hmc-pack.toml client neoforge` (without `--headless`), then creating a world with that name. Later runs use `--quickPlaySingleplayer` and pass only after the integrated server reports that the world has loaded. Set `HEADLESSMC_TEST_WORLD` to use another existing world, or `HEADLESSMC_TEST_TIMEOUT_SECONDS` to change the 15-minute timeout. The world and logs remain under the ignored `temp/` directory. Stop the background `Headless test: start packwiz serve` task in VS Code when done.