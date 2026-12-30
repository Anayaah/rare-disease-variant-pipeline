#!/usr/bin/env python3
"""Simulate sequencing depth for the m.3243 variant.

Usage: simulate_depth.py input.vcf DEPTH REPLICATES SEED output.tsv [ERROR_RATE]

At a true allele fraction p, each of DEPTH reads carries the variant
with probability p. The observed fraction is (variant reads) / DEPTH.
"""
import random
import sys

vcf, depth, reps, seed, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]), sys.argv[5]

error = float(sys.argv[6]) if len(sys.argv) > 6 else 0.0  # chance a read is misread

true_af = None
with open(vcf) as f:
    for line in f:
        if line.startswith("#"):
            continue
        cols = line.rstrip("\n").split("\t")
        if cols[1] == "3243":
            true_af = float(cols[9].split(":")[1])
if true_af is None:
    sys.exit("position 3243 not found in " + vcf)

p_mutant_read = true_af * (1 - error) + (1 - true_af) * error

rng = random.Random(seed)
with open(out, "w") as o:
    o.write("true_af\tdepth\trep\tobserved_af\n")
    for rep in range(1, reps + 1):
        alt_reads = sum(rng.random() < p_mutant_read for _ in range(depth))
        o.write(f"{true_af:.2f}\t{depth}\t{rep}\t{alt_reads / depth:.4f}\n")
