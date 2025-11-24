import 'task.dart';
import 'storage.dart';
import 'exceptions.dart';

class TaskManager {
  final Map<String, Task> _tasks = {};

  // Read-only view of tasks
  List<Task> get allTasks => _tasks.values.toList();

  // Add a task; throws on duplicate or invalid data
  void addTaskOrThrow(Task task) {
    if (_tasks.containsKey(task.id)) {
      throw DuplicateTaskException(task.id);
    }

    if (task.title.trim().isEmpty) {
      throw InvalidTaskDataException('title', 'Title cannot be empty');
    }

    _tasks[task.id] = task;
  }

  // Add without throwing (returns false if duplicate)
  bool addTask(Task task) {
    if (_tasks.containsKey(task.id)) return false;
    if (task.title.trim().isEmpty) return false;
    _tasks[task.id] = task;
    return true;
  }

  // Update a task's mutable fields; throws if not found or invalid
  void updateTaskOrThrow(
    String id, {
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    final task = _tasks[id];
    if (task == null) throw TaskNotFoundException(id);

    if (title != null && title.trim().isEmpty) {
      throw InvalidTaskDataException('title', 'Title cannot be empty');
    }

    if (title != null) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;
  }

  // Update without throwing (returns false if not found)
  bool updateTask(
    String id, {
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    final task = _tasks[id];
    if (task == null) return false;
    if (title != null) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;
    return true;
  }

  // Search tasks by title (case-insensitive substring match)
  List<Task> searchByTitle(String query) {
    final q = query.toLowerCase();
    return _tasks.values
        .where((t) => t.title.toLowerCase().contains(q))
        .toList();
  }

  // Remove task; throws if not found
  void removeTaskOrThrow(String id) {
    if (!_tasks.containsKey(id)) throw TaskNotFoundException(id);
    _tasks.remove(id);
  }

  // Remove task without throwing
  bool removeTask(String id) => _tasks.remove(id) != null;

  // Get task or throw if not found
  Task getTaskOrThrow(String id) {
    final task = _tasks[id];
    if (task == null) throw TaskNotFoundException(id);
    return task;
  }

  // Persistence helpers using TaskStorage
  Future<bool> saveToStorage(TaskStorage storage) async {
    return await storage.saveTasks(_tasks.values.toList());
  }

  Future<List<Task>> loadFromStorage(TaskStorage storage) async {
    final loaded = await storage.loadTasks();
    _tasks.clear();
    for (final t in loaded) {
      _tasks[t.id] = t;
    }
    return loaded;
  }
}
