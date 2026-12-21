# CleanCab website releases

Keep the working copy on the GitHub Pages settings for testing at `https://pholmes777.github.io/cleancab/`.

To make a Scott release, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\set-deployment.ps1
```

The script temporarily sets the manifest for Scott's root website, reads the app version from `index.html` and creates `release/cleancab-<version-without-the-dot>.zip` with the same website files as `cleancab-111.zip`. Re-running for the same version replaces that release zip, then restores the manifest to GitHub Pages settings. The service worker and its registration resolve paths relative to their own location, so they work at both site roots. Check the generated zip in `release/` before sending it.


