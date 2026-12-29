import sys
from pathlib import Path

MEMORY_BYTES = 64 * 1024
WORD_BYTES = 4

source, output = map(Path, sys.argv[1:])
image = source.read_bytes()
if len(image) > MEMORY_BYTES:
    sys.exit(f"{len(image)} bytes exceeds {MEMORY_BYTES}-byte unified memory")

image += b"\0" * (-len(image) % WORD_BYTES)
words = [
    f"{int.from_bytes(image[offset:offset + WORD_BYTES], 'little'):08X}"
    for offset in range(0, len(image), WORD_BYTES)
]
output.write_text("\n".join(words) + "\n", encoding="ascii")
print(f"{len(words)} words -> {output}")
