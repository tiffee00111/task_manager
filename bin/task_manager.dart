// Make main async to use await
import 'dart:io';

import 'package:task_manager/exceptions.dart';
import 'package:task_manager/storage.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';

import 'dart:async';

Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runCli();
}

String? _prompt(String message) {
  stdout.write(message);
  return stdin.readLineSync();
}

DateTime? _parseDate(String? input) {
  if (input == null || input.trim().isEmpty) return null;
  try {
    return DateTime.parse(input.trim());
  } catch (_) {
    return null;
  }
}

Future<void> runCli() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  // Try load existing tasks (non-destructive)
  try {
    final loaded = await manager.loadFromStorage(storage);
    if (loaded.isNotEmpty) {
      print('Loaded ${loaded.length} tasks from tasks.json');
    }
  } catch (e) {
    print('Warning: failed to load tasks: $e');
  }

  while (true) {
    print('\nTask Manager - choose an action:');
    print(' 1) Add task');
    print(' 2) Update task');
    print(' 3) List tasks');
    print(' 4) Search by title');
    print(' 5) Remove task');
    print(' 6) Save tasks');
    print(' 7) Load tasks');
    print(' q) Quit');

    final choice = (_prompt('> ') ?? '').trim().toLowerCase();
    if (choice == 'q' || choice == 'quit' || choice == 'exit') {
      final save = (_prompt('Save before exit? (y/N): ') ?? '')
          .trim()
          .toLowerCase();
      if (save == 'y' || save == 'yes') {
        final ok = await manager.saveToStorage(storage);
        print(ok ? 'Saved.' : 'Save failed.');
      }
      print('Goodbye.');
      break;
    }

    try {
      switch (choice) {
        case '1':
        case 'add':
          final idInput = _prompt('ID (leave blank to auto-generate): ');
          final id = (idInput == null || idInput.trim().isEmpty)
              ? DateTime.now().millisecondsSinceEpoch.toString()
              : idInput.trim();
          final title = _prompt('Title: ')?.trim() ?? '';
          final desc = _prompt('Description (optional): ')?.trim() ?? '';
          final due = _parseDate(
            _prompt('Due date (YYYY-MM-DD or ISO, optional): '),
          );
          final completedInput = (_prompt('Completed? (y/N): ') ?? '')
              .trim()
              .toLowerCase();
          final isCompleted = completedInput == 'y' || completedInput == 'yes';
          final task = Task(
            id: id,
            title: title,
            description: desc,
            dueDate: due,
            isCompleted: isCompleted,
          );
          manager.addTaskOrThrow(task);
          print('Added task: ${task.id}');
          break;

        case '2':
        case 'update':
          final id = _prompt('Task ID to update: ')?.trim() ?? '';
          final existing = manager.allTasks.firstWhere(
            (t) => t.id == id,
            orElse: () => throw TaskNotFoundException(id),
          );
          final title = _prompt('Title [${existing.title}]: ');
          final desc = _prompt('Description [${existing.description}]: ');
          final due = _parseDate(_prompt('Due date (leave blank to keep): '));
          final completed = _prompt('Completed? (y/N, leave blank to keep): ');
          manager.updateTask(
            id,
            title: (title != null && title.isNotEmpty) ? title : null,
            description: (desc != null && desc.isNotEmpty) ? desc : null,
            dueDate: due,
            isCompleted: (completed != null && completed.trim().isNotEmpty)
                ? (completed.trim().toLowerCase() == 'y')
                : null,
          );
          print('Updated task: $id');
          break;

        case '3':
        case 'list':
          final tasks = manager.allTasks;
          if (tasks.isEmpty) {
            print('No tasks');
          } else {
            for (final t in tasks) {
              print(
                '- ${t.id}: ${t.title} (${t.isCompleted ? 'Completed' : 'Pending'})',
              );
            }
          }
          break;

        case '4':
        case 'search':
          final q = _prompt('Search query: ') ?? '';
          final results = manager.searchByTitle(q);
          if (results.isEmpty) print('No matches');
          for (final t in results) print('- ${t.id}: ${t.title}');
          break;

        case '5':
        case 'remove':
          final id = _prompt('Task ID to remove: ')?.trim() ?? '';
          manager.removeTaskOrThrow(id);
          print('Removed $id');
          break;

        case '6':
        case 'save':
          final ok = await manager.saveToStorage(storage);
          print(ok ? 'Saved to tasks.json' : 'Failed to save');
          break;

        case '7':
        case 'load':
          final loaded = await manager.loadFromStorage(storage);
          print('Loaded ${loaded.length} tasks');
          break;

        default:
          print('Unknown choice: $choice');
      }
    } on TaskException catch (e) {
      print('Error: ${e.toString()}');
    } catch (e) {
      print('Unexpected error: $e');
    }
  }
}
