"""Compare alternate allele indices within each joint VCF record."""
import argparse
import gzip
import re
from collections import Counter


def alleles(value, limit):
    parts = re.split(r"[/|]", value)
    if "." in parts:
        return None
    calls = {int(x) for x in parts}
    if min(calls) < 0 or max(calls) > limit:
        raise ValueError("Allele index outside ALT range")
    return calls - {0}


def compare(path, a, b):
    if a == b:
        raise ValueError("Select distinct samples")
    counts = Counter()
    indices = None
    with (gzip.open if path.endswith(".gz") else open)(path, "rt") as stream:
        for line in stream:
            if line.startswith("##") or not line.strip():
                continue
            row = line.rstrip("\r\n").split("\t")
            if row[0] == "#CHROM":
                indices = [row.index(name, 9) for name in (a, b)]
                continue
            if indices is None:
                raise ValueError("Missing VCF header")
            gt = row[8].split(":").index("GT")
            x, y = [alleles(row[i].split(":")[gt], len(row[4].split(","))) for i in indices]
            if x is None or y is None:
                label = "incomplete"
            elif x & y:
                label = "shared ALT"
            elif x and y:
                label = "different ALT"
            elif x or y:
                label = "first only" if x else "second only"
            else:
                label = "both reference"
            counts[label] += 1
    if indices is None:
        raise ValueError("Missing VCF header")
    return counts


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("vcf", "first", "second"):
        parser.add_argument(field)
    args = parser.parse_args()
    for label, number in sorted(compare(args.vcf, args.first, args.second).items()):
        print(label, number, sep="\t")
