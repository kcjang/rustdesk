# Halos release packaging

How `halos-rustdesk-1.5.5-x86_64.exe` (halos-v1.5.5-1) is produced:

1. `.github/workflows/halos-windows.yml` builds the client files (commit `27015864f`).
2. The .exe/.dll files built here are code signed.
3. `.github/workflows/halos-packer.yml` builds the self-extracting packer without a payload (commit `70d14b9`).
4. `make-package.py <client dir> package.bin` builds the payload (needs the `brotli` module).
5. `inject.ps1 packer-template.exe package.bin <output>` adds it to the packer as the `RDPKG` resource.
6. The resulting installer is code signed.
