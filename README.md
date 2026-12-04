# iphone-sim-test

Test: does the iOS Simulator render and record video on a GitHub-hosted macOS runner?
The workflow boots an iPhone simulator, opens a few built-in apps, and uploads screenshots plus an MP4.

## Layout
- `.github/workflows/mac.yml` - films Mac desktop tutorials (`mac/flows/*.sh`), clicks via cliclick + `mac/ax.py`.
- `.github/workflows/iphone.yml` - films iPhone Simulator tutorials (`flows/*.yaml`, Maestro).
