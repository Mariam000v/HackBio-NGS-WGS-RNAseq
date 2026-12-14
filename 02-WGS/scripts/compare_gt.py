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


def compare(path, a, b, min_dp=0, min_gq=0):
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
            keys = row[8].split(":")
            calls = [dict(zip(keys, row[i].split(":"))) for i in indices]
            x, y = [alleles(call.get("GT", "."), len(row[4].split(","))) for call in calls]
            if x is None or y is None:
                label = "incomplete"
            elif any(cutoff > 0 and (call.get(key, ".") == "." or int(call[key]) < cutoff)
                     for call in calls for key, cutoff in (("DP", min_dp), ("GQ", min_gq))):
                label = "below threshold or quality unknown"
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
    parser.add_argument("--min-dp", type=int, default=0, help="Minimum depth in each sample")
    parser.add_argument("--min-gq", type=int, default=0, help="Minimum genotype quality in each sample")
    args = parser.parse_args()
    if min(args.min_dp, args.min_gq) < 0:
        parser.error("Thresholds must be nonnegative")
    for label, number in sorted(compare(args.vcf, args.first, args.second, args.min_dp, args.min_gq).items()):
        print(label, number, sep="\t")
