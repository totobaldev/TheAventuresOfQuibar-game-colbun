#!/bin/bash

FILE="lib/presentation/screens/welcome_screen.dart"

# 1. Remover 'const' de la línea 167
sed -i '' '167s/const BoxDecoration(/BoxDecoration(/' "$FILE"

# 2. Corregir la línea del Slider (línea ~350) - agregar onChanged
sed -i '' '/value: _musicVolume,/,/activeColor: AppTheme.primaryYellow,/ {
  /activeColor: AppTheme.primaryYellow,/a\
                            onChanged: (value) { setState(() { _musicVolume = value; }); },
}' "$FILE"

# 3. Agregar paréntesis de cierre faltante en línea 369
sed -i '' '356a\
                  ),' "$FILE"

echo "✅ Correcciones aplicadas"
