"""Step 1: download this project's dataset into ./data

Option A, automatic (needs a free Kaggle API token):
  1. Go to kaggle.com, then Settings, then API, then "Create New Token"
  2. Move the downloaded kaggle.json to ~/.kaggle/kaggle.json
  3. Run: python get_data.py

Option B, manual:
  Open https://www.kaggle.com/datasets/carrie1/ecommerce-data
  click Download, and unzip the files into a folder called "data" inside this project.
  Then run python get_data.py once anyway. It skips the download and fixes the file encoding.
"""
from pathlib import Path

DATASET = "carrie1/ecommerce-data"
DATA_DIR = Path(__file__).resolve().parent / "data"


def download() -> None:
    from kaggle.api.kaggle_api_extended import KaggleApi

    api = KaggleApi()
    api.authenticate()
    print(f"Downloading {DATASET} into {DATA_DIR} ...")
    api.dataset_download_files(DATASET, path=str(DATA_DIR), unzip=True)


def main() -> None:
    DATA_DIR.mkdir(exist_ok=True)
    if any(DATA_DIR.glob("*.csv")):
        print("CSV files already in ./data, skipping the download.")
    else:
        download()

    # This file is not saved as UTF-8, which DuckDB can't read.
    # Re-save it as UTF-8 once, keeping every value exactly as it was (skipped if already done).
    path = DATA_DIR / "data.csv"
    try:
        path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        import pandas as pd
        pd.read_csv(path, encoding="latin-1", dtype=str, keep_default_na=False).to_csv(path, index=False, encoding="utf-8")
        print("Converted data.csv to UTF-8")
    print("Done. Files in ./data:")
    for f in sorted(DATA_DIR.iterdir()):
        print("  -", f.name)


if __name__ == "__main__":
    main()
