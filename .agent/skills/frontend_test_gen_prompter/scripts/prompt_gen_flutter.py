import os
import sys
import subprocess
import shutil

def parse_lcov(lcov_path):
    coverage_data = {}
    current_file = None
    
    if not os.path.exists(lcov_path):
        return {}

    with open(lcov_path, 'r') as f:
        for line in f:
            line = line.strip()
            if line.startswith('SF:'):
                current_file = line[3:]
                if current_file not in coverage_data:
                    coverage_data[current_file] = {'lines': {}, 'total': 0, 'hit': 0}
            elif line.startswith('DA:'):
                if current_file:
                    parts = line[3:].split(',')
                    line_num = int(parts[0])
                    hit_count = int(parts[1])
                    coverage_data[current_file]['lines'][line_num] = hit_count
                    coverage_data[current_file]['total'] += 1
                    if hit_count > 0:
                        coverage_data[current_file]['hit'] += 1
            elif line == 'end_of_record':
                current_file = None
                
    return coverage_data

def main():
    if len(sys.argv) < 2:
        print("Usage: python prompt_gen_flutter.py <frontend_directory>")
        sys.exit(1)

    frontend_dir = sys.argv[1]
    if not os.path.isdir(frontend_dir):
        print(f"Error: Directory '{frontend_dir}' does not exist.")
        sys.exit(1)

    original_cwd = os.getcwd()
    os.chdir(frontend_dir)

    try:
        if not shutil.which("flutter"):
            print("Error: 'flutter' command not found.")
            return

        # Run coverage silently (we don't want stdout polluting the prompt output)
        cmd = ["flutter", "test", "--coverage"]
        subprocess.run(cmd, capture_output=True)
        
        lcov_path = "coverage/lcov.info"
        if not os.path.exists(lcov_path):
            print("Error: Coverage report was not generated.")
            return

        data = parse_lcov(lcov_path)
        
        prompt_output = []
        prompt_output.append("I need you to write `flutter test` unit/widget tests for the following uncovered code scenarios in my Flutter application.\n")
        prompt_output.append("Here are the specific files and code blocks that are missing coverage:\n")
        
        files_found = False
        
        def get_missing_count(item):
            stats = item[1]
            return stats['total'] - stats['hit']

        sorted_files = sorted(data.items(), key=get_missing_count, reverse=True)

        for filename, stats in sorted_files:
            total = stats['total']
            hit = stats['hit']
            if total == 0:
                continue
                
            missing_lines = sorted([ln for ln, count in stats['lines'].items() if count == 0])
            
            if not missing_lines:
                continue

            files_found = True
            percent = (hit / total) * 100
            prompt_output.append(f"### File: `{filename}` (Coverage: {percent:.1f}%)")
            
            if os.path.exists(filename):
                try:
                    with open(filename, 'r', encoding='utf-8') as src_file:
                        source_lines = src_file.readlines()

                    groups = []
                    current_group = [missing_lines[0]]
                    for line in missing_lines[1:]:
                        if line == current_group[-1] + 1:
                            current_group.append(line)
                        else:
                            groups.append(current_group)
                            current_group = [line]
                    groups.append(current_group)

                    prompt_output.append("```dart")
                    for group in groups:
                        for ln in group:
                            idx = ln - 1
                            if 0 <= idx < len(source_lines):
                                line_content = source_lines[idx].rstrip()
                                prompt_output.append(f"{ln:4d} | {line_content}")
                            else:
                                prompt_output.append(f"{ln:4d} | <missing>")
                    prompt_output.append("```\n")
                except Exception as e:
                    prompt_output.append(f"> Error reading file content: {e}\n")
            else:
                 prompt_output.append(f"> File not found locally.\n")

        if not files_found:
             print("Everything is fully covered! No prompt needed.")
             return

        prompt_output.append("## Instructions")
        prompt_output.append("1. Write a test file for each component (e.g., `test/unit_test.dart` or `test/widget_test.dart`).")
        prompt_output.append("2. Use `flutter_test` package.")
        prompt_output.append("3. Use `mockito` or `mocktail` for mocking dependencies if needed.")
        prompt_output.append("4. For Widget tests, use `testWidgets`.")
        
        print("\n".join(prompt_output))

    finally:
        os.chdir(original_cwd)

if __name__ == "__main__":
    main()
