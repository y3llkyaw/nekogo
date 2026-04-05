import re
import os

filepath = 'lib/views/bill_detail_view.dart'

with open(filepath, 'r') as f:
    text = f.read()

# Define color mappings
colors = {
    'kPrimaryColor': 'Theme.of(context).colorScheme.primary',
    'kSurfaceColor': 'Theme.of(context).colorScheme.surface',
    'kSurfaceContainerLow': 'Theme.of(context).colorScheme.surfaceContainerLow',
    'kSurfaceContainerLowest': 'Theme.of(context).colorScheme.surfaceContainerLowest',
    'kOnSurfaceColor': 'Theme.of(context).colorScheme.onSurface',
    'kOnSurfaceVariant': 'Theme.of(context).colorScheme.onSurfaceVariant',
    'kErrorColor': 'Theme.of(context).colorScheme.error',
    'kOutlineVariant': 'Theme.of(context).colorScheme.outlineVariant',
    'kSecondaryContainer': 'Theme.of(context).colorScheme.secondaryContainer',
    'kOnSecondaryContainer': 'Theme.of(context).colorScheme.onSecondaryContainer'
}

# 1. Remove the constants block
text = re.sub(r'const Color k.*?Color.*?;(?:\\n|\\r\\n)?', '', text)
text = re.sub(r'const Color k.*?Variant.*?;(?:\\n|\\r\\n)?', '', text)
text = re.sub(r'const Color k.*?Container.*?;(?:\\n|\\r\\n)?', '', text)

# 2. Find and replace `const` keyword when it wraps a block that will contain `Theme.of(context)`
# Instead of doing it blindly, let's remove 'const ' from specific known patterns that contain our colors
# Wait, replacing `const TextStyle` -> `TextStyle`
text = re.sub(r'const\s+TextStyle', 'TextStyle', text)
text = re.sub(r'const\s+Text\(', 'Text(', text)
text = re.sub(r'const\s+Icon\(', 'Icon(', text)
text = re.sub(r'const\s+BoxDecoration\(', 'BoxDecoration(', text)

# Also fix `children: const [` to `children: [` for the header row
text = re.sub(r'children:\s*const\s*\[', 'children: [', text)

# Now it is safe to replace colors!
for k, v in colors.items():
    text = text.replace(k, v)

# Wait, `Icon` may have `const` on `Icons.expand_less`, but `Icon(Icons.expand_less, color: ...)` is fine without `const`. However, there might be legitimate `const` inside `build` that we accidentally removed if they didn't have colors inside. But removing `const` doesn't break the build! It just throws a lint warning if a widget COULD be const but isn't. Running `dart fix --apply` afterwards will automatically put back `const` wherever it's safe! This is brilliant! 

with open(filepath, 'w') as f:
    f.write(text)

print("Refactored successfully.")
