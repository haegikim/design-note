import os
import sys
import glob

def main():
    if len(sys.argv) < 3:
        print("Usage: python prompt_gen_design_review.py <frontend_directory> <guideline_file>")
        sys.exit(1)

    frontend_dir = sys.argv[1]
    guideline_path = sys.argv[2]
    
    if not os.path.isdir(frontend_dir):
        print(f"Error: Directory '{frontend_dir}' does not exist.")
        sys.exit(1)
        
    if not os.path.exists(guideline_path):
        print(f"Error: Guideline file '{guideline_path}' does not exist.")
        sys.exit(1)

    # Find relevant Dart UI files (simple heuristic: files in 'lib' containing 'Screen', 'Page', 'Widget', or under 'presentation')
    # We want to keep the prompt focused, so we will pick up to 5 most recently modified UI files 
    # or just list specific folders. Let's do a wide scan for now but limit output count.
    
    ui_files = []
    for root, _, files in os.walk(os.path.join(frontend_dir, 'lib')):
        for file in files:
            if not file.endswith('.dart'):
                continue
            
            # Simple heuristic for UI files: inside a 'presentation' folder or 'widgets' folder
            # or file name ends with Screen.dart, Page.dart, View.dart
            if 'presentation' in root or 'widgets' in root or \
               file.endswith('Screen.dart') or file.endswith('Page.dart') or file.endswith('View.dart'):
                full_path = os.path.join(root, file)
                ui_files.append(full_path)

    if not ui_files:
        print("No UI files found (looked for 'presentation', 'widgets', or *Screen.dart/*Page.dart).")
        return

    # Sort by modification time to review work in progress first? Or just take all?
    # Let's just list all found files, but provide contents for a few key ones or just links.
    # The prompt should ask the AI to read the linked files.
    
    print("I need you to perform a UI/UX Design Review on my Flutter application code based on specific guidelines.\n")
    
    print(f"## Guidelines: Please read the rules in [`{os.path.basename(guideline_path)}`]({guideline_path})\n")

    print("## Files to Review")
    print("Please analyze the following UI files against the guidelines above:\n")
    
    for path in sorted(ui_files)[:10]: # Limit to top 10 to avoid overloading context if repo is huge
        rel_path = os.path.relpath(path, start=os.getcwd())
        print(f"- [`{os.path.basename(path)}`]({rel_path})")

    print("\n## Instructions")
    print("1. strictly follow the **Output Format** defined in the guidelines.")
    print("2. Focus on violations of the rules (Accessibility, Performance, Platform Adaptation, etc).")
    print("3. Be terse and direct.")

if __name__ == "__main__":
    main()
