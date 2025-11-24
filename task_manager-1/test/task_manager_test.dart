import 'package:test/test.dart';
import 'package:task_manager/task_manager.dart';

void main() {
  group('Task Manager Tests', () {
    test('Create a task', () {
      final task = Task(id: 1, title: 'Test Task', description: 'This is a test task.');
      expect(task.id, equals(1));
      expect(task.title, equals('Test Task'));
      expect(task.description, equals('This is a test task.'));
    });

    test('Update a task', () {
      final task = Task(id: 1, title: 'Test Task', description: 'This is a test task.');
      task.title = 'Updated Task';
      expect(task.title, equals('Updated Task'));
    });

    test('Delete a task', () {
      final taskManager = TaskManager();
      final task = Task(id: 1, title: 'Test Task', description: 'This is a test task.');
      taskManager.addTask(task);
      taskManager.deleteTask(task.id);
      expect(taskManager.getTask(task.id), isNull);
    });
  });
}