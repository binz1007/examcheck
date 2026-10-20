import glob
import re

files = glob.glob('lib/**/*.dart', recursive=True)

# 1. Patterns where 'const ' is immediately before a constructor that might contain AppColors
# We can do multiple passes
patterns = [
    r'const\s+(TextStyle\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(Icon\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(BoxShadow\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(BorderSide\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(Border\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(Divider\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(Text\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(OutlineInputBorder\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(LinearGradient\s*\([^;]*?AppColors\.[^;]*?\))',
    r'const\s+(\[\s*BoxShadow\s*\([^;]*?AppColors\.[^;]*?\)\s*\])',
]

for f in files:
    with open(f, 'r', encoding='utf-8') as fp:
        content = fp.read()
    
    orig = content
    # Remove const before list containing AppColors
    content = re.sub(r'const\s*(\[\s*(?:[^[\]]*?AppColors\.[^[\]]*?)\s*\])', r'\1', content, flags=re.DOTALL)
    
    # Remove const before constructors containing AppColors
    # We match balanced parentheses up to 3 levels
    # Or simply: const (Constructor(...) containing AppColors.)
    # In Dart, removing 'const' is ALWAYS safe.
    for p in patterns:
        content = re.sub(p, r'\1', content, flags=re.DOTALL)
    
    if content != orig:
        with open(f, 'w', encoding='utf-8') as fp:
            fp.write(content)
        print(f"Updated {f}")
