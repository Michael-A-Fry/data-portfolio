# CI runs `just check` (Michael-A-Fry/ci check.yml). Finished coursework: no test suite (tier script, see
# .github/ci-standard.yaml). This proves every tracked notebook is valid JSON and every Python file parses
# (empty files skipped).
check:
    #!/usr/bin/env python3
    import ast, json, subprocess, sys
    files = subprocess.run(["git", "ls-files", "-z"], capture_output=True, check=True).stdout.decode().split("\0")
    bad = []
    for f in files:
        if not f.endswith((".ipynb", ".py")):
            continue
        try:
            text = open(f, encoding="utf-8").read()
            if text.strip() and f.endswith(".ipynb"):
                json.loads(text)
            elif text.strip():
                ast.parse(text, f)
        except (ValueError, SyntaxError) as e:
            bad.append(f"{f}: {e}")
    print("\n".join(bad) or f"ok: {len(files)} files")
    sys.exit(1 if bad else 0)
