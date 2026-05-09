
import sys

with open('lib/main.dart', 'r') as f:
    content = f.read()

# Identify the problematic block and replace it entirely
start_marker = '                                  SizedBox(height: isCompact ? 8 : 14),'
end_marker = '  Widget _profileCard'

# This is the whole end of the build method
new_block = """                                  SizedBox(height: isCompact ? 8 : 14),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

Widget _profileCard"""

import re
pattern = re.escape(start_marker) + r'.*?' + re.escape(end_marker)
content = re.sub(pattern, new_block, content, flags=re.DOTALL)

with open('lib/main.dart', 'w') as f:
    f.write(content)
