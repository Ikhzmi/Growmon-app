import 'dart:io';

void main() {
  final file = File('d:/project/Growmon-app/lib/features/onboarding/presentation/screens/edit_child_screen.dart');
  final lines = file.readAsLinesSync();
  final newLines = lines.sublist(0, 826);
  file.writeAsStringSync(newLines.join('\n') + '\n');
}
