# models.py <task/model> ...: gets models into MACHINE_LEARNING_CACHE_FOLDER, where the machine learning of Immich looks for them.
# That program runs without internet, so it cannot get them itself.
import sys
from concurrent.futures import ThreadPoolExecutor

from huggingface_hub import snapshot_download
from immich_ml.config import clean_name, settings


def get(spec):
    task, name = spec.split("/", 1)
    folder = settings.cache_folder / task / clean_name(name) / settings.model_revision
    snapshot_download(
        f"{settings.model_organization}/{clean_name(name)}",
        revision=settings.model_revision,
        local_dir=folder,
        ignore_patterns=["*.armnn", "*.rknn"],
    )
    return spec


with ThreadPoolExecutor(4) as pool:
    for done in pool.map(get, sys.argv[1:]):
        print("  model ready:", done)
