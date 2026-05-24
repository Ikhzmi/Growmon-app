import os
import re

def extract_comments(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Simple regex to find single-line comments // and doc comments ///
    # We will look for lines starting with whitespace followed by // or ///
    comments = []
    lines = content.splitlines()
    for idx, line in enumerate(lines):
        stripped = line.strip()
        if stripped.startswith('//') or stripped.startswith('///'):
            comments.append((idx + 1, stripped))
    return comments

def main():
    lib_dir = r"d:\Sistem Informasi\Joki\Project App Kesehatan\growmon_app\lib"
    all_comments = []
    for root, dirs, files in os.walk(lib_dir):
        for file in files:
            if file.endswith('.dart'):
                path = os.path.join(root, file)
                comments = extract_comments(path)
                if comments:
                    all_comments.append((os.path.relpath(path, lib_dir), comments))
                    
    # Print comments to a text file for inspection
    out_path = r"d:\Sistem Informasi\Joki\Project App Kesehatan\growmon_app\scratch\extracted_comments.txt"
    with open(out_path, 'w', encoding='utf-8') as f:
        for rel_path, comments in all_comments:
            f.write(f"=== {rel_path} ===\n")
            for line_num, comment in comments:
                f.write(f"{line_num}: {comment}\n")
            f.write("\n")
    print(f"Extracted comments to {out_path}")

if __name__ == '__main__':
    main()
