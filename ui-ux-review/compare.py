"""Rank label similarities for manual review. Only use synthetic or public labels."""

import csv
import math
import sys
from pathlib import Path

from sentence_transformers import SentenceTransformer

ROOT = Path(__file__).parent
MODEL = "sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"
REVISION = "e8f8c211226b894fcb81acc59f3b34ba3efd5f42"


def distance(a, b):
    """Shortest distance between two rectangles, in CSS pixels."""

    def gap(pos, length):
        x, y = float(a[pos]), float(b[pos])
        return max(0, x - y - float(b[length]), y - x - float(a[length]))

    return math.hypot(gap("x", "width"), gap("y", "height"))


def main():
    with (ROOT / "controls.csv").open(encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    with (ROOT / "pairs.csv").open(encoding="utf-8") as f:
        pairs = list(csv.DictReader(f))
    labels = sorted(
        {r[k] for r in rows for k in ("name", "group") if r[k]}
        | {p[k] for p in pairs for k in ("from", "to")}
    )
    model = (
        SentenceTransformer(sys.argv[1], local_files_only=True)
        if len(sys.argv) > 1
        else SentenceTransformer(MODEL, revision=REVISION, device="cpu")
    )
    vectors = dict(
        zip(labels, model.encode(labels, normalize_embeddings=True, show_progress_bar=False), strict=True)
    )

    def cosine(a, b):
        return float(vectors[a] @ vectors[b])

    for p in pairs:
        print(p["from"], p["to"], f"{cosine(p['from'], p['to']):.3f}", sep="\t")
    # Compare only items coexisting in the same view. Repeated rows are deduplicated in the fixture.
    with Path("neighbors.csv").open("w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(
            [
                "version",
                "screen",
                "name",
                "group",
                "group_cos",
                "nearest_label",
                "nearest_cos",
                "gap_px",
                "most_similar",
                "max_cos",
                "similar_gap_px",
            ]
        )
        for row in rows:
            label, group = row["name"], row["group"]
            others = [
                r
                for r in rows
                if (r["version"], r["screen"]) == (row["version"], row["screen"]) and r["name"] != label
            ]
            if not others:
                continue
            near = min(others, key=lambda b: distance(row, b))
            best = max(others, key=lambda b: cosine(label, b["name"]))
            writer.writerow(
                [
                    row["version"],
                    row["screen"],
                    label,
                    group,
                    round(cosine(label, group), 3) if group else "",
                    near["name"],
                    round(cosine(label, near["name"]), 3),
                    round(distance(row, near), 1),
                    best["name"],
                    round(cosine(label, best["name"]), 3),
                    round(distance(row, best), 1),
                ]
            )


if __name__ == "__main__":
    main()
