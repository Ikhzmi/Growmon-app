import os
import re

def should_keep_comment(comment):
    # Keep doc comments
    if comment.startswith('///'):
        return True
    # Keep lint ignores
    if 'ignore:' in comment or 'ignore_for_file:' in comment:
        return True
    # Keep structural dividers / palette borders
    if '──' in comment or '───' in comment or '────' in comment:
        return True
    # Keep comments that are just TODOs or FIXMEs (often useful, not just tutorial)
    if 'TODO' in comment.upper() or 'FIXME' in comment.upper():
        return True
    return False

def remove_comments_from_line(line):
    # State machine to find the start of a comment while ignoring strings
    in_single_quote = False
    in_double_quote = False
    escaped = False
    
    i = 0
    while i < len(line):
        char = line[i]
        
        if escaped:
            escaped = False
            i += 1
            continue
            
        if char == '\\':
            escaped = True
            i += 1
            continue
            
        if char == "'" and not in_double_quote:
            in_single_quote = not in_single_quote
        elif char == '"' and not in_single_quote:
            in_double_quote = not in_double_quote
            
        if not in_single_quote and not in_double_quote:
            # Check for double slash comments (//)
            if i + 1 < len(line) and line[i] == '/' and line[i+1] == '/':
                comment_part = line[i:]
                if should_keep_comment(comment_part):
                    return line
                else:
                    # Found comment to remove. Check if line before comment has only whitespace.
                    before_comment = line[:i]
                    if before_comment.strip() == "":
                        return None # Remove whole line
                    else:
                        return before_comment.rstrip() + '\n'
                        
        i += 1
    return line

def process_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
        
    new_lines = []
    for line in lines:
        processed = remove_comments_from_line(line)
        if processed is not None:
            new_lines.append(processed)
            
    # Write back if changed
    if new_lines != lines:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.writelines(new_lines)
        print(f"Processed and cleaned: {file_path}")

def main():
    lib_dir = r"d:\Sistem Informasi\Joki\Project App Kesehatan\growmon_app\lib"
    for root, dirs, files in os.walk(lib_dir):
        for file in files:
            if file.endswith('.dart'):
                process_file(os.path.join(root, file))

if __name__ == '__main__':
    main()
