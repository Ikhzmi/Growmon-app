#!/usr/bin/env python3
"""Script to remove comments from Dart files while preserving:
1. Decorative section headers: // ─── Title ──
2. Dartdoc comments: ///
3. TODO comments: // TODO:
"""

import os
import re
from pathlib import Path

def is_decorative_header(line):
    """Check if line is a decorative header comment with dashes."""
    stripped = line.strip()
    # Pattern: starts with //, contains dashes (at least 3), and the title content
    # Examples: // ─── Title ──, // ───── Title ─────
    if not stripped.startswith('//'):
        return False
    # Remove the //
    content = stripped[2:]
    # Check if it has decorative dashes pattern
    # Must have at least 3 dashes and be mostly dashes
    if re.match(r'^[\s]*[\-═][\s]+[\w\s]+[\s]+[\-═]+[\s]*$', content):
        return True
    if re.match(r'^[\s]*[\-═]+[\s]+.*[\-═]*$', content):
        # Check if it's a significant decorative line (mostly dashes)
        dash_count = content.replace(' ', '').replace('-', '').replace('=', '')
        if len(dash_count) == 0 and len(content.replace(' ', '')) >= 6:
            return True
    return False

def is_decorative_only_line(line):
    """Check if line is ONLY decorative dashes (no text)."""
    stripped = line.strip()
    if not stripped.startswith('//'):
        return False
    content = stripped[2:].strip()
    # If it's only dashes (at least 4)
    if re.match(r'^[\-═]{4,}$', content):
        return True
    return False

def process_file(filepath):
    """Process a single Dart file to remove unwanted comments."""
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    lines = content.split('\n')
    new_lines = []
    i = 0

    while i < len(lines):
        line = lines[i]

        # Check for multi-line comments
        if '/*' in line:
            # Find the start of multi-line comment
            start_idx = line.find('/*')
            before = line[:start_idx]

            # Check if there's an end on the same line
            end_idx = line.find('*/', start_idx)
            if end_idx != -1:
                # Single line multi-line comment
                after = line[end_idx + 2:]
                if before.strip():
                    new_lines.append(before)
                if after.strip():
                    # Process the after part
                    if not after.strip().startswith('//'):
                        new_lines.append(after)
                    elif is_decorative_header(after):
                        new_lines.append(after)
                    elif is_decorative_only_line(after):
                        new_lines.append(after)
                i += 1
                continue
            else:
                # Multi-line comment continues
                # Keep the before part if it's meaningful
                if before.strip():
                    new_lines.append(before)
                # Skip until we find */
                i += 1
                while i < len(lines):
                    if '*/' in lines[i]:
                        i += 1
                        break
                    i += 1
                continue

        # Check for dartdoc comments (keep them)
        stripped = line.strip()
        if stripped.startswith('///'):
            new_lines.append(line)
            i += 1
            continue

        # Check for TODO comments (keep them)
        if '// TODO' in stripped.upper() and stripped.startswith('//'):
            new_lines.append(line)
            i += 1
            continue

        # Check for decorative headers (keep them)
        if is_decorative_header(line):
            new_lines.append(line)
            i += 1
            continue

        # Check for decorative-only lines
        if is_decorative_only_line(line):
            new_lines.append(line)
            i += 1
            continue

        # Check for inline comments on code lines
        if '//' in line and not stripped.startswith('//'):
            # This is an inline comment
            idx = line.find('//')
            before = line[:idx]
            after = line[idx:]
            # Keep the code part if it has content
            if before.strip():
                new_lines.append(before.rstrip())
            # Don't add the comment
            i += 1
            continue

        # Regular line - check if it's a comment-only line that should be removed
        if stripped.startswith('//'):
            # It's a regular single-line comment - remove it
            i += 1
            continue

        # Normal code line
        new_lines.append(line)
        i += 1

    return '\n'.join(new_lines)

def process_directory(base_path):
    """Process all Dart files in the directory."""
    dart_files = list(Path(base_path).rglob('*.dart'))
    processed = 0
    skipped = 0

    for filepath in dart_files:
        try:
            original = filepath.read_text(encoding='utf-8')
            processed_content = process_file(filepath)

            if original != processed_content:
                filepath.write_text(processed_content, encoding='utf-8')
                print(f"Processed: {filepath}")
                processed += 1
            else:
                skipped += 1
        except Exception as e:
            print(f"Error processing {filepath}: {e}")

    print(f"\nTotal: {len(dart_files)} files")
    print(f"Processed: {processed} files")
    print(f"Unchanged: {skipped} files")

if __name__ == '__main__':
    import sys
    if len(sys.argv) > 1:
        base_path = sys.argv[1]
    else:
        base_path = 'lib'

    print(f"Processing Dart files in: {base_path}")
    process_directory(base_path)
