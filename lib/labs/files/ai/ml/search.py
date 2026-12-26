"""Search by meaning, not by word: the first half of RAG, with a model from Hugging Face."""
import os
import pathlib
import sys

from sentence_transformers import SentenceTransformer

question = " ".join(sys.argv[1:]) or sys.exit("usage: search.py QUESTION")
folder = pathlib.Path(os.environ.get("DOCS", "."))
chunks = [(f, text.strip()) for f in sorted(folder.rglob("*.md")) if ".venv" not in f.parts
          for text in f.read_text(errors="replace").split("\n\n") if len(text.strip()) > 40]
if not chunks:
    sys.exit(f"no .md files in {folder}")

# a pinned revision: a model is a download from the Internet like any other
model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2",
                            revision="1110a243fdf4706b3f48f1d95db1a4f5529b4d41")
vectors = model.encode([text for _, text in chunks], normalize_embeddings=True)
query = model.encode(question, normalize_embeddings=True)
scores = vectors @ query                       # 1.0 = same meaning, 0 = nothing in common
print(f"{len(chunks)} pieces of text, each now {vectors.shape[1]} numbers\n")
for i in scores.argsort()[::-1][:3]:
    file, text = chunks[i]
    print(f"{scores[i]:.2f}  {file}\n      {' '.join(text.split())[:200]}\n")
