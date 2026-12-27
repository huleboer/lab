#!/bin/bash
# make-audio.sh - turn course markdown files into MP3 audiobooks using edge-tts
#   docs/courses/ai/make-audio.sh                     # converts all modules in docs/courses/ai/
#   docs/courses/ai/make-audio.sh 16b-operations.md    # converts one file
#   docs/courses/ai/make-audio.sh docs/certs/lfcs.md   # converts any cert guide
set -euo pipefail

VOICE=${AI_VOICE:-"en-US-GuyNeural"}
OUT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/audio"
mkdir -p "$OUT_DIR"

if ! command -v edge-tts >/dev/null 2>&1; then
    echo "edge-tts is required. Install with: pip install edge-tts (or pipx install edge-tts)" >&2
    exit 1
fi

clean_markdown() {
    # Strip code blocks, image links, raw URLs, and markdown formatting so speech sounds natural
    python3 -B - <<'EOF'
import sys, re

text = sys.stdin.read()
# Replace code blocks with brief note
text = re.sub(r'```[a-zA-Z0-9_-]*\n.*?```', '\n(Code block omitted)\n', text, flags=re.DOTALL)
# Strip inline code ticks
text = re.sub(r'`([^`]+)`', r'\1', text)
# Strip markdown image tags ![alt](url)
text = re.sub(r'!\[([^]]*)\]\([^)]*\)', '', text)
# Strip markdown links [label](url) -> label
text = re.sub(r'\[([^]]+)\]\([^)]+\)', r'\1', text)
# Strip remaining raw URLs
text = re.sub(r'https?://\S+', '', text)
# Replace markdown table separators |---|---|
text = re.sub(r'\|[-:| ]+\|', '', text)
# Replace table pipe delimiters with commas
text = re.sub(r'\|', ', ', text)
# Strip header markers (#)
text = re.sub(r'^#+\s*', '', text, flags=re.MULTILINE)
# Strip bold/italic markers
text = re.sub(r'[*_]{1,3}', '', text)
# Collapse multiple blank lines
text = re.sub(r'\n{3,}', '\n\n', text)
sys.stdout.write(text.strip())
EOF
}

convert_file() {
    local src=$1
    [[ -f $src ]] || { echo "File not found: $src" >&2; return 1; }
    local base
    base=$(basename "$src" .md)
    local out="$OUT_DIR/${base}.mp3"

    echo "Converting $src -> $out (voice: $VOICE)..."
    clean_markdown < "$src" | edge-tts --voice "$VOICE" --text - --write-media "$out"
    echo "Done: $out"
}

if [[ $# -gt 0 ]]; then
    for target in "$@"; do
        if [[ -f $target ]]; then
            convert_file "$target"
        elif [[ -f "$(dirname "${BASH_SOURCE[0]}")/$target" ]]; then
            convert_file "$(dirname "${BASH_SOURCE[0]}")/$target"
        else
            echo "Cannot find $target" >&2
            exit 1
        fi
    done
else
    dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    for f in "$dir"/[0-9]*.md; do
        [[ -f $f ]] || continue
        convert_file "$f"
    done
fi
