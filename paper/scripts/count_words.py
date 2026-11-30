#!/usr/bin/env python3
"""Count the manuscript's words the way the SoftwareX Guide for Authors does.

    python3 paper/scripts/count_words.py [manuscript.tex]

The limit for an Original Software Publication is 4000 words (the template,
paper/docs/softwarex-osp-template.tex: "Our word limit is 4,000 words"). The guide
counts the abstract, the main text and the captions, and leaves out the title, the
authors, the references and the two metadata tables. This script also leaves out
the cells of the other tables; their captions are counted, and so are the two
code listings.

Each \\claim{id} counts as one word, as the number it prints does. The text is
passed through detex, so a command name is never counted as a word. DETEX names
the detex to run (inside the VS Code flatpak: DETEX="flatpak-spawn --host detex").
Prints the three counts and their sum; exits 1 above LIMIT (default 4000).
"""
import os
import re
import shlex
import subprocess
import sys

LIMIT = int(os.environ.get("LIMIT", "4000"))
DETEX = shlex.split(os.environ.get("DETEX", "detex"))
METADATA_TABLES = ("tab:code", "tab:exec")


def strip_comments(tex):
    out = []
    for line in tex.split("\n"):
        if line.lstrip().startswith("%"):
            continue
        out.append(re.sub(r"\s*(?<!\\)%.*$", "", line))
    return "\n".join(out)


def braced(tex, start):
    """The text of the brace group that opens at tex[start], and the index after it."""
    depth = 0
    for i in range(start, len(tex)):
        if tex[i] == "{" and tex[i - 1] != "\\":
            depth += 1
        elif tex[i] == "}" and tex[i - 1] != "\\":
            depth -= 1
            if depth == 0:
                return tex[start + 1:i], i + 1
    raise ValueError("unbalanced braces after position %d" % start)


def words(tex):
    r = subprocess.run(DETEX, input=tex, capture_output=True, text=True, check=True)
    return len(r.stdout.split())


def main(path):
    tex = strip_comments(open(path).read())
    tex = re.sub(r"\\claim\{[^}]*\}", "7", tex)

    abstract = re.search(r"\\begin\{abstract\}(.*?)\\end\{abstract\}", tex, re.S).group(1)

    captions = []
    for env in re.finditer(r"\\begin\{(table|figure)\}.*?\\end\{\1\}", tex, re.S):
        block = env.group(0)
        if any("\\label{%s}" % t in block for t in METADATA_TABLES):
            continue
        for m in re.finditer(r"\\caption", block):
            captions.append(braced(block, block.index("{", m.end()))[0])

    start = tex.index("\\textbf{Main text}")
    end = tex.index("\\section*{CRediT")
    body = re.sub(r"\\begin\{(table|figure)\}.*?\\end\{\1\}", "", tex[start:end], flags=re.S)

    counts = [("abstract", words(abstract)), ("main text", words(body)),
              ("captions", words(" ".join(captions)))]
    total = sum(n for _, n in counts)
    for name, n in counts:
        print("%-10s %5d" % (name, n))
    print("%-10s %5d  (limit %d)" % ("total", total, LIMIT))
    return 0 if total <= LIMIT else 1


if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1
                  else os.path.join(here, "..", "manuscript_softwarex_revision.tex")))
