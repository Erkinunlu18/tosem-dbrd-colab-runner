# TOSEM-DBRD Eclipse Reproduction (Windsurf edit + Colab run)

## Colab Run
1) Upload dataset zip to Colab as `/content/data.zip`
   OR upload to Google Drive as `MyDrive/TOSEM-DBRD-data.zip` and mount drive.
2) Run:

```bash
!git clone https://github.com/<YOUR_USER>/<YOUR_REPRO_REPO>.git
%cd <YOUR_REPRO_REPO>
!chmod +x scripts/*.sh
!bash scripts/run_all_eclipse.sh
