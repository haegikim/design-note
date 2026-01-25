import os
import sys
import re

# Simple pattern-based vulnerability scanner
RULES = [
    # Generic
    {
        "id": "hardcoded_secret",
        "pattern": r"(?i)(api_?key|secret|password|token|auth)\s*=\s*['\"][a-zA-Z0-9_\-]{8,}['\"]",
        "description": "Possible hardcoded secret/password/token.",
        "severity": "High"
    },
    {
        "id": "insecure_http",
        "pattern": r"http://",
        "description": "Usage of insecure HTTP instead of HTTPS.",
        "severity": "Medium"
    },
    # Python Specific
    {
        "id": "py_debug_true",
        "pattern": r"debug\s*=\s*True",
        "description": "Debug mode enabled (unsafe for production).",
        "extensions": [".py"],
        "severity": "High"
    },
    {
        "id": "py_weak_hash",
        "pattern": r"hashlib\.(md5|sha1)\(",
        "description": "Weak hashing algorithm (MD5/SHA1). Use SHA256+.",
        "extensions": [".py"],
        "severity": "Medium"
    },
    {
        "id": "py_exec_eval",
        "pattern": r"(exec|eval)\(",
        "description": "Dangerous dynamic code execution.",
        "extensions": [".py"],
        "severity": "Critical"
    },
    {
        "id": "py_hardcoded_bind_all",
        "pattern": r"0\.0\.0\.0",
        "description": "Binding to 0.0.0.0 may expose service to public network.",
        "extensions": [".py"],
        "severity": "Low"
    },
    # Flutter/Dart Specific
    {
        "id": "dart_print",
        "pattern": r"print\(",
        "description": "Usage of 'print' in production code (use logging).",
        "extensions": [".dart"],
        "severity": "Low"
    },
    {
        "id": "dart_hardcoded_color",
        "pattern": r"Colors\.[a-z]+",
        "description": "Hardcoded Color found. Ignoring Theme.",
        "extensions": [".dart"],
        "severity": "Low"
    },
]

def analyze_file(file_path):
    findings = []
    try:
        with open(file_path, 'r', encoding='utf-8', errors='ignore') as f:
            lines = f.readlines()
            
        ext = os.path.splitext(file_path)[1]
        
        for i, line in enumerate(lines):
            for rule in RULES:
                # Check extension filter
                if "extensions" in rule and ext not in rule["extensions"]:
                    continue
                
                match = re.search(rule["pattern"], line)
                if match:
                    # simplistic check: ignore if it looks like a comment?
                    # basic heuristic: if # or // is before the match
                    comment_idx = -1
                    if ext == ".py":
                        comment_idx = line.find("#")
                    elif ext == ".dart":
                        comment_idx = line.find("//")
                        
                    if comment_idx != -1 and match.start() > comment_idx:
                        continue
                        
                    findings.append({
                        "rule_id": rule["id"],
                        "description": rule["description"],
                        "severity": rule["severity"],
                        "line": i + 1,
                        "line_content": line.strip()
                    })
    except Exception as e:
        # print(f"Error analyzing {file_path}: {e}")
        pass
        
    return findings

def main():
    if len(sys.argv) < 2:
        print("Usage: python audit_security.py <directory>")
        sys.exit(1)

    scan_dir = sys.argv[1]
    
    if not os.path.isdir(scan_dir):
        print(f"Error: Directory '{scan_dir}' does not exist.")
        sys.exit(1)

    all_findings = []
    
    # Exclude common ignore dirs
    excludes = {'.git', '.venv', 'venv', 'node_modules', '.idea', '.vscode', 'build', '.dart_tool'}

    for root, dirs, files in os.walk(scan_dir):
        dirs[:] = [d for d in dirs if d not in excludes]
        
        for file in files:
            if file.endswith(('.py', '.dart', '.env', '.yaml', '.json')):
                full_path = os.path.join(root, file)
                file_findings = analyze_file(full_path)
                if file_findings:
                    all_findings.append((full_path, file_findings))

    if not all_findings:
        print("No obvious security issues found (based on static patterns).")
        return

    # Generate Prompt
    print("I need you to perform a Security Audit on the following files based on potential vulnerabilities I found.\n")
    print("## Detected Issues\n")
    
    # Sort by criticality (Critical > High > Medium > Low)
    severity_rank = {"Critical": 0, "High": 1, "Medium": 2, "Low": 3}
    
    for path, findings in all_findings:
        rel_path = os.path.relpath(path, os.getcwd())
        # Sort findings inside file
        findings.sort(key=lambda x: severity_rank.get(x["severity"], 4))
        
        # Only print if relevant (skip Low if too noisy? no, keep all for now)
        print(f"### [`{os.path.basename(path)}`]({rel_path})")
        for f in findings:
             print(f"- **[{f['severity']}]** Line {f['line']}: {f['description']}")
             # print(f"  > `{f['line_content']}`") 
        print("")

    print("## Instructions")
    print("1. Review the flagged lines in the linked files.")
    print("2. Confirm if they are actual vulnerabilities or false positives.")
    print("3. Suggest fixes for confirmed issues (e.g., use environment variables, standard crypto, etc).")

if __name__ == "__main__":
    main()
