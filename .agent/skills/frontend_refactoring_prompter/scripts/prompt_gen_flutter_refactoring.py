import os
import sys
import subprocess

def main():
    if len(sys.argv) < 2:
        print("Usage: python prompt_gen_flutter_refactoring.py <frontend_directory>")
        sys.exit(1)

    frontend_dir = sys.argv[1]
    if not os.path.isdir(frontend_dir):
        print(f"Error: Directory '{frontend_dir}' does not exist.")
        sys.exit(1)
        
    original_cwd = os.getcwd()
    os.chdir(frontend_dir)
    
    try:
        # We need dart_code_metrics or similar.
        # Since we might not have it, we'll try to install it globally or check if available.
        # Alternatively, for this environment, we can use a simpler heuristic scanner 
        # (finding long methods or large files) if external tools aren't guaranteed.
        
        # Let's verify 'dart' is available
        try:
           subprocess.run(["dart", "--version"], capture_output=True, check=True)
        except (subprocess.CalledProcessError, FileNotFoundError):
           print("Error: 'dart' command not found.")
           return

        # Simple Heuristic Analysis Plan (No external deps required yet to keep it robust):
        # 1. Scan all .dart files in lib/
        # 2. Count lines per file (Large File detection)
        # 3. Use very basic regex to count indentation depth (Nested Complexity) or lines between braces (Method Length)
        
        long_files = []
        complex_methods = []

        # Thresholds
        MAX_FILE_LINES = 300
        MAX_METHOD_LINES = 60

        for root, _, files in os.walk('lib'):
            for file in files:
                if not file.endswith('.dart'):
                    continue
                
                path = os.path.join(root, file)
                try:
                    with open(path, 'r', encoding='utf-8') as f:
                        lines = f.readlines()
                    
                    if len(lines) > MAX_FILE_LINES:
                        long_files.append({
                            'path': path,
                            'lines': len(lines)
                        })
                    
                    # Basic method scanning
                    # Look for lines ending with { inside class (indent > 0)
                    # This is naive but works for a quick prompt generator without AST parser
                    current_method_start = None
                    brace_balance = 0
                    
                    for i, line in enumerate(lines):
                        stripped = line.strip()
                        # Start of possible method (ignoring one-liners)
                        if (stripped.endswith('{') or stripped.endswith(') {')) and not stripped.startswith('class') and not stripped.startswith('if') and not stripped.startswith('else') and not stripped.startswith('for') and not stripped.startswith('switch') and not stripped.startswith('while'):
                            if brace_balance == 1: # Inside class
                                current_method_start = i
                        
                        brace_balance += line.count('{')
                        brace_balance -= line.count('}')
                        
                        if current_method_start is not None and brace_balance == 1:
                            # Method closed
                            method_len = i - current_method_start
                            if method_len > MAX_METHOD_LINES:
                                complex_methods.append({
                                    'path': path,
                                    'start': current_method_start + 1,
                                    'length': method_len,
                                    'signature': lines[current_method_start].strip()
                                })
                            current_method_start = None

                except Exception:
                    pass

        # Generate Prompt
        if not long_files and not complex_methods:
            print("Frontend code looks clean (no large files or huge methods detected).")
            return

        print("I need you to help me refactor the following Flutter code to improve its maintainability.\n")
        
        if long_files:
            print(f"### Large Files (> {MAX_FILE_LINES} lines)")
            print("The following files are becoming too large and should be split into smaller widgets or services:\n")
            for f in sorted(long_files, key=lambda x: x['lines'], reverse=True)[:5]: # Top 5
                print(f"- `{f['path']}` ({f['lines']} lines)")
            print("")

        if complex_methods:
            print(f"### Complex/Long Methods (> {MAX_METHOD_LINES} lines)")
            print("The following methods are too long and should be extracted:\n")
            
            for m in sorted(complex_methods, key=lambda x: x['length'], reverse=True)[:5]:
                print(f"**Method**: `{m['signature']}` in `{m['path']}` (Length: {m['length']} lines)")
                print("```dart")
                
                # Print local context (truncated)
                try:
                    with open(m['path'], 'r', encoding='utf-8') as f:
                        all_lines = f.readlines()
                        start_idx = m['start'] - 1
                        end_idx = min(start_idx + m['length'], start_idx + 100) # Cap at 100 lines for prompt
                        
                        for i in range(start_idx, end_idx):
                             print(f"{i+1:4d} | {all_lines[i].rstrip()}")
                        if end_idx < (start_idx + m['length']):
                             print(f".... (truncated {start_idx + m['length'] - end_idx} more lines)")
                except:
                     pass
                print("```\n")

        print("## Instructions")
        print("1. Analyze the code structure.")
        print("2. Recommend how to extract widgets or logic.")
        print("3. Provide the refactored code.")

    finally:
        os.chdir(original_cwd)

if __name__ == "__main__":
    main()
