import os
import sys
import json
import subprocess
import shutil

def main():
    if len(sys.argv) < 2:
        print("Usage: python find_uncovered.py <backend_directory>")
        sys.exit(1)

    backend_dir = sys.argv[1]
    if not os.path.isdir(backend_dir):
        print(f"Error: Directory '{backend_dir}' does not exist.")
        sys.exit(1)

    # Change to backend directory
    original_cwd = os.getcwd()
    os.chdir(backend_dir)

    try:
        # Check if pytest-cov is installed
        try:
            subprocess.run([sys.executable, "-m", "pytest", "--help"], capture_output=True, check=True)
        except subprocess.CalledProcessError:
             print("Error: pytest is not installed or not found.")
             print("Please run: pip install pytest pytest-cov")
             return

        print(f"Running coverage analysis in {backend_dir}...")
        
        # Add parent directory to PYTHONPATH to allow imports like 'from backend.app...'
        # We are currently in the backend directory due to os.chdir(backend_dir)
        project_root = os.path.dirname(os.getcwd())
        env = os.environ.copy()
        current_pythonpath = env.get("PYTHONPATH", "")
        env["PYTHONPATH"] = f"{project_root}{os.pathsep}{current_pythonpath}"

        # Run pytest with coverage
        # We target the 'app' module/directory for coverage
        cmd = [
            sys.executable, "-m", "pytest", 
            "--cov=app", 
            "--cov-report=json:coverage_report.json",
            "-q" # quiet mode
        ]
        
        result = subprocess.run(cmd, capture_output=True, text=True, env=env)
        
        if result.returncode != 0 and result.returncode != 5: # 5 means no tests collected, which is possible but we might still get report?
             # Note: pytest returns 1 if tests fail. We still want the coverage report.
             print("Tests failed or had issues, but attempting to read coverage report...")
             print(result.stderr)
        
        report_path = "coverage_report.json"
        if not os.path.exists(report_path):
            print("Error: Coverage report was not generated.")
            print(result.stdout)
            print(result.stderr)
            return

        with open(report_path, "r") as f:
            data = json.load(f)

        print("\n=== Uncovered Code Audit ===\n")
        
        files_found = False
        files = data.get("files", {})
        
        # Sort files by missing lines count (descending) to prioritize checks
        sorted_files = sorted(files.items(), key=lambda x: x[1]['summary']['missing_lines'], reverse=True)

        for filename, stats in sorted_files:
            summary = stats.get("summary", {})
            missing_lines = stats.get("missing_lines", [])
            percent = summary.get("percent_covered", 0)
            
            if missing_lines:
                files_found = True
                print(f"File: {filename}")
                print(f"  Coverage: {percent:.1f}%")
                print(f"  Missing Lines: {summary.get('missing_lines')}")
                
                # Format ranges for readability
                ranges = []
                if missing_lines:
                    start = missing_lines[0]
                    end = missing_lines[0]
                    for line in missing_lines[1:]:
                        if line == end + 1:
                            end = line
                        else:
                            ranges.append(f"{start}-{end}" if start != end else str(start))
                            start = line
                            end = line
                    ranges.append(f"{start}-{end}" if start != end else str(start))
                    
                print(f"  Gap Ranges: {', '.join(ranges)}")
                
                print("\n  Uncovered Code Snippets:")
                try:
                    if os.path.exists(filename):
                        with open(filename, 'r', encoding='utf-8') as src_file:
                            source_lines = src_file.readlines()
                        
                        # Group consecutive lines for display
                        # Reuse the logic or re-group (ranges were just strings)
                        current_group = [missing_lines[0]]
                        groups = []
                        for line in missing_lines[1:]:
                            if line == current_group[-1] + 1:
                                current_group.append(line)
                            else:
                                groups.append(current_group)
                                current_group = [line]
                        groups.append(current_group)

                        for group in groups:
                            start = group[0]
                            end = group[-1]
                            location_str = f"Line {start}" if start == end else f"Lines {start}-{end}"
                            print(f"    [{location_str}]:")
                            
                            for ln in group:
                                idx = ln - 1
                                if 0 <= idx < len(source_lines):
                                    print(f"      {source_lines[idx].rstrip()}")
                    else:
                        print(f"    (File {filename} not found)")
                except Exception as e:
                    print(f"    (Error reading source: {e})")

                print("-" * 40)
        
        if not files_found:
             print("Excellent! 100% coverage achieved (or no files found to cover).")

        # Clean up
        if os.path.exists(report_path):
            os.remove(report_path)
            
    finally:
        os.chdir(original_cwd)

if __name__ == "__main__":
    main()
