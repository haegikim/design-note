import os
import sys
import subprocess
import json

def run_radon_cc(directory):
    cmd = [sys.executable, "-m", "radon", "cc", directory, "-j", "-s"]
    result = subprocess.run(cmd, capture_output=True, text=True)
    try:
        return json.loads(result.stdout)
    except json.JSONDecodeError:
        return {}

def run_radon_mi(directory):
    cmd = [sys.executable, "-m", "radon", "mi", directory, "-j"]
    result = subprocess.run(cmd, capture_output=True, text=True)
    try:
        return json.loads(result.stdout)
    except json.JSONDecodeError:
        return {}

def main():
    if len(sys.argv) < 2:
        print("Usage: python prompt_gen_refactoring.py <backend_directory>")
        sys.exit(1)

    target_dir = sys.argv[1]
    if not os.path.isdir(target_dir):
        print(f"Error: Directory '{target_dir}' does not exist.")
        sys.exit(1)

    # 1. Run Analysis
    cc_data = run_radon_cc(target_dir)
    mi_data = run_radon_mi(target_dir)

    complex_functions = []
    for filename, blocks in cc_data.items():
        for block in blocks:
            if block['type'] in ('function', 'method'):
                if block['complexity'] > 10:
                    complex_functions.append({
                        'file': filename,
                        'name': block['name'],
                        'complexity': block['complexity'],
                        'rank': block['rank'],
                        'lineno': block['lineno']
                    })

    low_mi_files = []
    for filename, score in mi_data.items():
        if score['mi'] < 20: 
             low_mi_files.append({
                 'file': filename,
                 'mi': score['mi'],
                 'rank': score['rank']
             })

    if not complex_functions and not low_mi_files:
        print("The analysis shows the code is clean. No prompt needed.")
        return

    # 2. Build Prompt
    prompt_output = []
    prompt_output.append("I need you to help me refactor the following backend code to improve its quality.\n")
    
    if complex_functions:
        prompt_output.append("### High Complexity Functions")
        prompt_output.append("The following functions have high Cyclomatic Complexity and need to be simplified/split:\n")
        
        for item in complex_functions:
            file_path = item['file']
            prompt_output.append(f"**Function**: `{item['name']}` in `{file_path}` (Complexity: {item['complexity']})")
            
            # Print simple file link with line range
            # Heuristic for end line: start + 50 (or similar reasonable chunk size if exact end unknown)
            # Radon gives start line. We don't know exact end line easily without parsing.
            # We will just point to the start line.
            
            print(f"- **Function**: `{item['name']}` (Complexity: {item['complexity']})")
            print(f"  - Location: `{file_path}:{item['lineno']}`")
            # If we want a range, we can guess, but single line is safer if we don't know end.
            # User asked for start/end lines, but radon only gives start. 
            # We can try to guess end by next function, similar to before, but just print the range string.
            
            end_line = "?"
            if os.path.exists(file_path):
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        lines = f.readlines()
                    start = item['lineno'] - 1
                    indent = len(lines[start]) - len(lines[start].lstrip())
                    for i in range(start + 1, len(lines)):
                         line = lines[i]
                         if line.strip():
                             current_indent = len(line) - len(line.lstrip())
                             if current_indent <= indent and (line.strip().startswith('def ') or line.strip().startswith('class ') or line.strip().startswith('@')):
                                 end_line = i
                                 break
                    if end_line == "?":
                        end_line = len(lines)
                except:
                    pass

            prompt_output.append(f"- [{item['name']}]({file_path}#L{item['lineno']}-L{end_line}) (Complexity: {item['complexity']})")

    if low_mi_files:
        prompt_output.append("### Low Maintainability Files")
        prompt_output.append("The following files have a low Maintainability Index. Please suggest ways to modularize or clean them up:\n")
        for item in low_mi_files:
            prompt_output.append(f"- `{item['file']}` (MI Score: {item['mi']:.2f})")
    
    prompt_output.append("\n## Instructions")
    prompt_output.append("1. Analyze the code snippets provided.")
    prompt_output.append("2. Suggest specific refactoring steps (e.g., extract method, remove nested loops/conditions).")
    prompt_output.append("3. Provide the refactored code.")
    
    print("\n".join(prompt_output))

if __name__ == "__main__":
    main()
