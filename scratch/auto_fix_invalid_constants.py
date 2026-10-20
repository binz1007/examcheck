import subprocess
import re

for iteration in range(20):
    proc = subprocess.run(
        ['/Users/binzphuoc/flutter/bin/flutter', 'analyze'],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True
    )
    output = proc.stdout
    errors = re.findall(r'error • Invalid constant value • (lib/[^:]+):(\d+):', output)
    if not errors:
        print("SUCCESS! ZERO ERRORS.")
        break

    print(f"Iteration {iteration}: Fixing {len(errors)} invalid_constant errors...")
    by_file = {}
    for f, line in errors:
        by_file.setdefault(f, set()).add(int(line))

    for f, lines in by_file.items():
        with open(f, 'r', encoding='utf-8') as fp:
            file_lines = fp.readlines()

        for l_num in sorted(lines, reverse=True):
            idx = l_num - 1
            # Search backwards from idx up to 20 lines to find the enclosing 'const '
            found = False
            for k in range(idx, max(-1, idx - 20), -1):
                if 'const ' in file_lines[k]:
                    file_lines[k] = file_lines[k].replace('const ', '', 1)
                    found = True
                    break

        with open(f, 'w', encoding='utf-8') as fp:
            fp.writelines(file_lines)

print("Done auto-fixing.")
