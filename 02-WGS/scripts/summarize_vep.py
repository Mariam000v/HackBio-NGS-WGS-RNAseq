"""Count annotation rows and distinct location-allele pairs for one gene."""
import argparse
import csv
from pathlib import Path


def summarize(path, gene):
    pairs = set()
    count = 0
    with path.open(encoding="utf-8-sig", newline="") as stream:
        rows = csv.DictReader((line for line in stream if not line.startswith("##")), delimiter="\t")
        required = {"SYMBOL", "Location", "Allele"}
        if not required.issubset(rows.fieldnames or []):
            raise ValueError("Expected SYMBOL, Location and Allele columns")
        for row in rows:
            if row["SYMBOL"] == gene:
                if not row["Location"] or not row["Allele"]:
                    raise ValueError("Missing location or allele")
                count += 1
                pairs.add((row["Location"], row["Allele"]))
    return count, len(pairs)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("table", type=Path)
    parser.add_argument("gene")
    args = parser.parse_args()
    count, distinct = summarize(args.table, args.gene)
    print("Gene:", args.gene)
    print("Annotation rows:", count)
    print("Location-allele pairs:", distinct)
