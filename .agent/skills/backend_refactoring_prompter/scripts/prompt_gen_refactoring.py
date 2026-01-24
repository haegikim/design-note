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
            
            # Read snippet if possible
            if os.path.exists(file_path):
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        lines = f.readlines()
                    
                    start = item['lineno'] - 1
                    # Simple heuristic: Read until indentation returns to same level or EOF
                    # This is rough, ast parsing would be better but this is a lightweight script
                    # For now, let's just grab 50 lines or until next definition
                    
                    prompt_output.append("```python")
                    
                    # Print declaration line
                    if start < len(lines):
                         indent = len(lines[start]) - len(lines[start].lstrip())
                         
                         for i in range(start, min(start + 100, len(lines))):
                             line = lines[i]
                             prompt_output.append(f"{i+1:4d} | {line.rstrip()}")
                             
                             # Stop if we hit a new def/class at same indentation level (after first line)
                             if i > start:
                                 current_indent = len(line) - len(line.lstrip())
                                 if line.strip() and current_indent <= indent and (line.strip().startswith('def ') or line.strip().startswith('class ') or line.strip().startswith('@')):
                                     break
                                     
                    prompt_output.append("```\n")
                except Exception as e:
                    prompt_output.append(f"> Error reading source: {e}\n")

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
