
import sys

with open('lib/main.dart', 'r') as f:
    lines = f.readlines()

# Line 685 (0-indexed 684) should have children: [
if 'children: [' not in lines[684]:
    lines[684] = lines[684].replace('Row(', 'children: [Row(')

# Fix the ending (lines 920-924, 0-indexed 919-923)
lines[919] = '                      ],\n'
lines[920] = '                    ),\n'
lines[921] = '                  ),\n'
lines[922] = '                ),\n'
lines[923] = '              );\n'

with open('lib/main.dart', 'w') as f:
    f.writelines(lines)
