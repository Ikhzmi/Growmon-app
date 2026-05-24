import os
import re

def is_tutorial_marker(comment_text):
    text_upper = comment_text.upper().strip()
    
    # Check if empty (or only containing spaces/slashes)
    if not text_upper.replace('/', '').strip():
        return False
        
    markers = [
        'DEV B:', 'DEV A:', 'SIAP SPRINT', 'SPRINT 1', 'SPRINT 2', 'SPRINT 3', 'SPRINT 4', 'SPRINT 5',
        'CARA PAKAI:', 'CONTOH:', 'CONTOH PENGGUNAAN', 'SESUAI PLAN_DEVA.MD', 'WATCH INI', 'READ INI',
        'TUTORIAL VIDEO', 'REF.WATCH(', 'REF.READ('
    ]
    for marker in markers:
        if marker in text_upper:
            return True
    return False

def should_keep_comment(comment_line):
    stripped = comment_line.strip()
    
    # Determine comment type
    is_doc = stripped.startswith('///')
    is_normal = not is_doc and stripped.startswith('//')
    
    if not is_doc and not is_normal:
        return True # Not a comment line
        
    # Keep lint ignores
    if 'ignore:' in stripped or 'ignore_for_file:' in stripped:
        return True
    # Keep structural dividers / palette borders
    if '──' in stripped or '───' in stripped or '────' in stripped:
        return True
    # Keep comments that are just TODOs or FIXMEs
    if 'TODO' in stripped.upper() or 'FIXME' in stripped.upper():
        return True
        
    # Check tutorial markers
    if is_doc:
        doc_text = stripped[3:].strip()
        if is_tutorial_marker(doc_text):
            return False
        return True
    else:
        # For double-slash comments, by default remove unless they are todo/ignore/divider
        return False

def process_file_content(content):
    lines = content.splitlines(keepends=True)
    new_lines = []
    
    in_code_block = False
    
    i = 0
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()
        
        # Check for code blocks in doc comments
        if stripped.startswith('///') and '```' in stripped:
            in_code_block = not in_code_block
            i += 1
            continue
            
        if in_code_block:
            # Skip code block lines
            if stripped.startswith('///'):
                i += 1
                continue
            else:
                # If we somehow exited comment block without ending it, reset state
                in_code_block = False
                
        # Handle regular checking
        if stripped.startswith('//') or stripped.startswith('///'):
            if should_keep_comment(line):
                new_lines.append(line)
            else:
                # Removed
                pass
        else:
            new_lines.append(line)
        i += 1
        
    # Post-process to remove trailing empty doc comments and clean up consecutive empty doc lines
    final_lines = []
    j = 0
    while j < len(new_lines):
        line = new_lines[j]
        stripped = line.strip()
        
        if stripped == '///' or stripped == '//':
            has_next_content = False
            k = j + 1
            while k < len(new_lines):
                next_stripped = new_lines[k].strip()
                if next_stripped.startswith(stripped[:2]):
                    if next_stripped.replace('/', '').strip():
                        has_next_content = True
                        break
                    k += 1
                else:
                    break
                    
            has_prev_content = False
            k = j - 1
            while k >= 0:
                prev_stripped = new_lines[k].strip()
                if prev_stripped.startswith(stripped[:2]):
                    if prev_stripped.replace('/', '').strip():
                        has_prev_content = True
                        break
                    k -= 1
                else:
                    break
                    
            if not has_next_content and not has_prev_content:
                # Standalone empty comment line - remove it
                j += 1
                continue
                
        final_lines.append(line)
        j += 1
        
    return "".join(final_lines)

def process_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
        
    new_content = process_file_content(content)
    
    if new_content != content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Processed and cleaned: {file_path}")

def main():
    lib_dir = r"d:\Sistem Informasi\Joki\Project App Kesehatan\growmon_app\lib"
    for root, dirs, files in os.walk(lib_dir):
        for file in files:
            if file.endswith('.dart'):
                process_file(os.path.join(root, file))

if __name__ == '__main__':
    main()
