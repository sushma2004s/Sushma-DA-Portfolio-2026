"""Step 1: download this project's dataset into ./data

Option A, automatic (needs a free Kaggle API token):
  1. Go to kaggle.com, then Settings, then API, then "Create New Token"
  2. Move the downloaded kaggle.json to ~/.kaggle/kaggle.json
  3. Run: python get_data.py

Option B, manual:
  Open https://www.kaggle.com/datasets/ahmedmohamed2003/cafe-sales-dirty-data-for-cleaning-training
  click Download, and unzip the files into a folder called "data" inside this project.
"""
from pathlib import Path

DATASET = "ahmedmohamed2003/cafe-sales-dirty-data-for-cleaning-training"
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
    print("Done. Files in ./data:")
    for f in sorted(DATA_DIR.iterdir()):
        print("  -", f.name)


if __name__ == "__main__":
    main()
