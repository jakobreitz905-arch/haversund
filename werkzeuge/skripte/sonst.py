#!/usr/bin/env python3
"""Meldet Zeilen wie "if a:x();if b:y()", auf die ein else/elif folgt: GDScript haengt das else an das INNERE if.
Mit --beheben wird das aeussere if zu einem Block aufgeloest."""
import glob
import re
import sys


def ohne_text(z: str) -> str:
    """Texte und Kommentare durch gleich lange Platzhalter ersetzen."""
    z = re.sub(r'"(?:\\.|[^"\\])*"', lambda m: "_" * len(m.group()), z)
    return re.sub(r"#.*", lambda m: "_" * len(m.group()), z)


def flach(z: str) -> str:
    """Alles in Klammern (auch Lambdas darin) unkenntlich machen."""
    o, tief = [], 0
    for c in z:
        if c in ")]}":
            tief -= 1
        o.append("_" if tief > 0 else c)
        if c in "([{":
            tief += 1
    return "".join(o)


def main() -> int:
    beheben = "--beheben" in sys.argv
    n = 0
    for p in sorted(glob.glob("skripte/*.gd") + glob.glob("test/*.gd")):
        with open(p, encoding="utf-8") as f:
            zeilen = f.read().split("\n")
        o = []
        for i, a in enumerate(zeilen):
            b = zeilen[i + 1] if i + 1 < len(zeilen) else ""
            ta = len(a) - len(a.lstrip("\t"))
            tb = len(b) - len(b.lstrip("\t"))
            k = flach(ohne_text(a))
            if ta == tb and re.match(r"\t*(else|elif)\b", b) and len(re.findall(r"(?:^|[;:])\s*(?:if|elif) ", k.strip())) >= 2:
                n += 1
                print(f"{p}:{i + 1}: else gehoert hier zum inneren if")
                if beheben and re.match(r"\t*(if|elif) ", a):
                    d = k.index(":")
                    o += [a[: d + 1], "\t" * (ta + 1) + a[d + 1 :]]
                    continue
            o.append(a)
        if beheben:
            with open(p, "w", encoding="utf-8") as f:
                f.write("\n".join(o))
    return 1 if n and not beheben else 0


if __name__ == "__main__":
    sys.exit(main())
