import ast
import sys
import os
from pathlib import Path

def check_file(file_path):
    with open(file_path, "r", encoding="utf-8") as f:
        try:
            tree = ast.parse(f.read(), filename=file_path)
        except SyntaxError:
            print(f"Syntax error in {file_path}")
            return [], [], []

    missing_docs = []
    missing_response_model = []
    legacy_dependency = []

    for node in ast.walk(tree):
        if isinstance(node, ast.FunctionDef):
            # Check for path operation decorators
            is_path_op = False
            has_response_model = False
            
            for decorator in node.decorator_list:
                if isinstance(decorator, ast.Call):
                    # Check for app.get, router.post, etc.
                    func_name = ""
                    if isinstance(decorator.func, ast.Attribute):
                        func_name = decorator.func.attr
                    elif isinstance(decorator.func, ast.Name):
                        func_name = decorator.func.id
                    
                    if func_name in ["get", "post", "put", "delete", "patch", "options", "head"]:
                        is_path_op = True
                        # Check keyword arguments for response_model
                        for keyword in decorator.keywords:
                            if keyword.arg == "response_model":
                                has_response_model = True
            
            if is_path_op:
                # 1. Check Docstring
                if not ast.get_docstring(node):
                    missing_docs.append(f"{node.name} (Line {node.lineno})")
                
                # 2. Check Response Model (loose check)
                if not has_response_model:
                     # Check if there is a return annotation at least
                     if node.returns is None:
                         missing_response_model.append(f"{node.name} (Line {node.lineno})")

            # 3. Check for Legacy Depends (args)
            # Look for defaults that are Call(func=Name(id='Depends')) in args
            for arg in node.args.args:
                if arg.annotation:
                    # Good case: annotation is Annotated
                    # We can't strictly check if it's 'Annotated' easily without resolving imports,
                    # but we can check if the default value is 'Depends(...)' which is the legacy pattern.
                    if node.args.defaults:
                        # defaults match the last n args. This is complex to map in pure AST without index.
                        # Simplified check: if any default value is a Call to 'Depends', it's likely a violation
                        # UNLESS it's being used inside Annotated correctly? 
                        # Actually: val: str = Depends(dep) is the legacy way.
                        # val: Annotated[str, Depends(dep)] has no default value usually (or default is separate).
                        pass

            # Alternative check for legacy Depends:
            # If an argument has a default value that is a Call to 'Depends'
            # diff = len(args) - len(defaults)
            # for i, default in enumerate(node.args.defaults):
            #     if isinstance(default, ast.Call) and getattr(default.func, 'id', '') == 'Depends':
            #          arg_name = node.args.args[diff + i].arg
            #          legacy_dependency.append(f"{arg_name} in {node.name} (Line {node.lineno})")

            # Let's try a text-based grep for the specific pattern " = Depends(" vs "Annotated[..., Depends(" for simplicity/robustness?
            # No, AST is better.
            
            num_args = len(node.args.args)
            num_defaults = len(node.args.defaults)
            offset = num_args - num_defaults
            
            for i, default in enumerate(node.args.defaults):
                if isinstance(default, ast.Call):
                    # Check if function is 'Depends'
                    is_depends = False
                    if isinstance(default.func, ast.Name) and default.func.id == 'Depends':
                        is_depends = True
                    # If it is Depends, and it is a *default value*, it is the Legacy pattern: arg: Type = Depends(...)
                    if is_depends:
                        arg = node.args.args[offset + i]
                        legacy_dependency.append(f"{arg.arg} in {node.name} (Line {node.lineno})")

    return missing_docs, missing_response_model, legacy_dependency

def main():
    if len(sys.argv) < 2:
        print("Usage: python audit_fastapi.py <directory>")
        sys.exit(1)
    
    target_dir = sys.argv[1]
    
    print(f"Auditing FastAPI code in: {target_dir}\n")
    
    for root, dirs, files in os.walk(target_dir):
        for file in files:
            if file.endswith(".py"):
                path = os.path.join(root, file)
                m_docs, m_resp, m_dep = check_file(path)
                
                if m_docs or m_resp or m_dep:
                    print(f"File: {path}")
                    if m_docs:
                        print(f"  [Warn] Missing Docstring in Ops: {', '.join(m_docs)}")
                    if m_resp:
                        print(f"  [Warn] Missing response_model or return type: {', '.join(m_resp)}")
                    if m_dep:
                        print(f"  [Error] Legacy `Depends` usage (use Annotated): {', '.join(m_dep)}")
                    print("-" * 40)

if __name__ == "__main__":
    main()
