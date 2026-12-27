#!/bin/bash
# make-audio.sh - turn course markdown files into MP3 audiobooks using edge-tts
#   docs/courses/ai/make-audio.sh                     # converts all modules in docs/courses/ai/
#   docs/courses/ai/make-audio.sh 16b-operations.md    # converts one file
#   docs/courses/ai/make-audio.sh docs/certs/lfcs.md   # converts any cert guide
#   docs/courses/ai/make-audio.sh --text FILE.md       # only prints the text that would be read
# One file at a time: the free service slows down or refuses several at once.
set -euo pipefail

VOICE=${AI_VOICE:-"en-US-GuyNeural"}
OUT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/audio"
clean_markdown() {
    # Strip code blocks, image links, raw URLs, and markdown formatting so speech sounds natural
    python3 -B - "$1" <<'EOF'
import sys, re
from pathlib import Path

text = Path(sys.argv[1]).read_text(encoding="utf-8")
# Replace code blocks with brief note (also indented ones, inside lists)
text = re.sub(r'^([ ]*(?:\d+\.|[-*])?[ ]*)```[^\n]*\n.*?^[ ]*```[ ]*$', r'\1(Code block omitted.)\n', text, flags=re.DOTALL | re.MULTILINE)
# Strip markdown images, keep the label of links, drop raw URLs and HTML tags
text = re.sub(r'!\[([^]]*)\]\([^)]*\)', '', text)
text = re.sub(r'\[([^]]+)\]\([^)]+\)', r'\1', text)
text = re.sub(r'<https?://[^\s>)]+>', '(link in the text)', text)
text = re.sub(r'https?://[^\s>)]+', '', text)
text = re.sub(r'<br ?/?>', ' ', text)

def speak_table(match):
    """A table as sentences: 'Row. Column: value; column: value.'"""
    rows = [[c.replace('\0', '|').strip(' *') for c in re.sub(r'\\\|', '\0', line.strip()).strip('|').split('|')]
            for line in match.group(0).strip().splitlines()]
    head, out = rows[0], []
    for row in rows[2:]:
        cells = [(h, c) for h, c in zip(head[1:], row[1:]) if c and c not in ('–', '-')]
        if len(head) == 2:
            out.append(f"{row[0]}: {cells[0][1] if cells else 'none'}.")
        else:
            out.append(f"{row[0]}. " + '; '.join(f"{h}: {c}" if h else c for h, c in cells) + '.')
    return '\n' + '\n'.join(out) + '\n'

text = re.sub(r'^[ ]*\|.*\n[ ]*\|[-:| ]+\|[ ]*\n(?:[ ]*\|.*(?:\n|\Z))+', speak_table, text, flags=re.MULTILINE)
# Strip inline code ticks, tick boxes and signs nobody says
text = re.sub(r'`([^`]+)`', r'\1', text)
text = re.sub(r'^([ ]*[-*] )\[[ x]\] ', r'\1', text, flags=re.MULTILINE)
text = text.replace('★', '').replace('→', ' to ').replace('_', ' ')
text = re.sub(r'^> ?', '', text, flags=re.MULTILINE).replace(' | ', ', ')
# Strip header markers (#)
text = re.sub(r'^#+\s*', '', text, flags=re.MULTILINE)
# Strip bold/italic markers
text = re.sub(r'\*{1,3}', '', text)
# Collapse multiple blank lines
text = re.sub(r'\n{3,}', '\n\n', text)
sys.stdout.write(text.strip())
EOF
}

if [[ ${1:-} == --text ]]; then
    clean_markdown "${2:?--text needs a file}"
    exit
fi
if ! command -v edge-tts >/dev/null 2>&1; then
    echo "edge-tts is required. Install with: uv tool install edge-tts" >&2
    exit 1
fi
mkdir -p "$OUT_DIR"

convert_file() (
    local src=$1
    [[ -f $src ]] || { echo "File not found: $src" >&2; return 1; }
    local base
    base=$(basename "$src" .md)
    local out="$OUT_DIR/${base}.mp3"
    local partial
    partial=$(mktemp "$OUT_DIR/.${base}.XXXXXX")
    trap 'rm -f -- "$partial"' EXIT

    echo "Converting $src -> $out (voice: $VOICE)..."
    local try
    for try in 1 2 3 4; do
        clean_markdown "$src" | edge-tts --voice "$VOICE" --file /dev/stdin --write-media "$partial" && break
        [[ $try -lt 4 ]] || { echo "Gave up on $src" >&2; return 1; }
        echo "No answer from the speech service, waiting $((try * 60)) s..." >&2
        sleep $((try * 60))
    done
    [[ -s $partial ]] || { echo "No audio produced for $src" >&2; return 1; }
    mv -f -- "$partial" "$out"
    echo "Done: $out"
)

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
