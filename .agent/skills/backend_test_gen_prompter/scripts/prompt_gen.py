import os
import sys
import json
import subprocess

def main():
    if len(sys.argv) < 2:
        print("Usage: python prompt_gen.py <backend_directory>")
        sys.exit(1)

    backend_dir = sys.argv[1]
    if not os.path.isdir(backend_dir):
        print(f"Error: Directory '{backend_dir}' does not exist.")
        sys.exit(1)

    # Change to backend directory
    original_cwd = os.getcwd()
    os.chdir(backend_dir)

    try:
        # 1. Setup Environment similar to find_uncovered.py logic
        project_root = os.path.dirname(os.getcwd())
        env = os.environ.copy()
        current_pythonpath = env.get("PYTHONPATH", "")
        env["PYTHONPATH"] = f"{project_root}{os.pathsep}{current_pythonpath}"

        # 2. Run coverage analysis
        report_path = "coverage_report_gen.json"
        cmd = [
            sys.executable, "-m", "pytest", 
            "--cov=app", 
            f"--cov-report=json:{report_path}",
            "-q"
        ]
        
        # We don't want to see the pytest output in the prompt generation, just the result
        result = subprocess.run(cmd, capture_output=True, text=True, env=env)
        
        if not os.path.exists(report_path):
            print("Error: Coverage report was not generated.")
            print("STDERR:", result.stderr)
            return

        with open(report_path, "r") as f:
            data = json.load(f)

        # 3. Generate the Prompt
        files = data.get("files", {})
        sorted_files = sorted(files.items(), key=lambda x: x[1]['summary']['missing_lines'], reverse=True)

        prompt_output = []
        prompt_output.append("I need you to write `pytest` unit tests for the following uncovered code scenarios in my FastAPI application.\n")
        prompt_output.append("Here are the specific files and code blocks that are missing coverage:\n")

        files_found = False
        for filename, stats in sorted_files:
            summary = stats.get("summary", {})
            missing_lines = stats.get("missing_lines", [])
            percent = summary.get("percent_covered", 0)

            if not missing_lines:
                continue

            files_found = True
            prompt_output.append(f"### File: `{filename}` (Coverage: {percent:.1f}%)")
            
            if os.path.exists(filename):
                try:
                    with open(filename, 'r', encoding='utf-8') as src_file:
                        source_lines = src_file.readlines()

                    # Group consecutive lines
                    groups = []
                    if missing_lines:
                        current_group = [missing_lines[0]]
                        for line in missing_lines[1:]:
                            if line == current_group[-1] + 1:
                                current_group.append(line)
                            else:
                                groups.append(current_group)
                                current_group = [line]
                        groups.append(current_group)

                    prompt_output.append("```python")
                    for group in groups:
                        start = group[0]
                        end = group[-1]
                        # prompt_output.append(f"# Missing lines {start}-{end}")
                        for ln in group:
                            idx = ln - 1
                            if 0 <= idx < len(source_lines):
                                line_content = source_lines[idx].rstrip()
                                prompt_output.append(f"{ln:4d} | {line_content}")
                            else:
                                prompt_output.append(f"{ln:4d} | <lines missing from file?>")
                    prompt_output.append("```\n")
                except Exception as e:
                    prompt_output.append(f"> Error reading file content: {e}\n")
            else:
                prompt_output.append(f"> File not found locally.\n")

        if not files_found:
             print("Everything is fully covered! No prompt needed.")
             return

        prompt_output.append("## Instructions")
        prompt_output.append("1. Write a test file for each component above (e.g., `tests/test_filename.py`).")
        prompt_output.append("2. Use `pytest` fixtures where appropriate.")
        prompt_output.append("3. Mock external dependencies or DB sessions if the code requires it.")
        prompt_output.append("4. Aim to cover the specific lines shown above.")
        
        print("\n".join(prompt_output))

        # Cleanup
        if os.path.exists(report_path):
            os.remove(report_path)

    finally:
        os.chdir(original_cwd)

if __name__ == "__main__":
    main()
