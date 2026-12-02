/// GradeBook 类 —— 课程成绩册（步骤一：建模，仅基础管理功能）
///
/// 职责：管理一组 Student，提供增删查；统计功能在步骤二追加。
///
/// 标注：本文件由 TraeCode（AI）辅助生成，本人已通过 dart analyze、
/// dart run 与 dart test 验证行为，并对每行逻辑做了核对。
library;

import 'logger.dart';
import 'student.dart';

/// 步骤三改造：class GradeBook with Logger
/// 改造前：日志要用工具函数或继承 LoggerBase（占用唯一继承位）；
/// 改造后：with Logger 混入，add/remove 统计调用 log() 输出日志。
class GradeBook with Logger {
  final String courseName; // 课程名
  final List<Student> _students = []; // 内部列表，私有，防止外部绕过校验直接改

  GradeBook({required this.courseName});

  int get count => _students.length;

  /// 只读视图：外部可遍历，不能 add/clear 破坏内部状态
  List<Student> get all => List.unmodifiable(_students);

  /// 添加学生；学号重复视为错误
  void add(Student s) {
    if (_students.any((e) => e.id == s.id)) {
      throw ArgumentError('学号已存在: ${s.id}');
    }
    _students.add(s);
    log('添加学生 ${s.name}(${s.id})，当前 ${_students.length} 人'); // mixin 提供的日志
  }

  /// 按学号删除，返回是否删除成功
  bool removeById(String id) {
    final before = _students.length;
    _students.removeWhere((e) => e.id == id);
    final removed = _students.length < before;
    if (removed) log('删除学号 $id，剩余 ${_students.length} 人');
    return removed;
  }

  /// 按学号查找，找不到返回 null
  Student? findById(String id) {
    for (final s in _students) {
      if (s.id == id) return s;
    }
    return null;
  }

  /* ================= 步骤二：统计功能 =================
     全部用集合方法（fold / where / reduce / sort / map）组合实现，
     不写手写 for 循环统计 —— 对应自主实践第 3 项"集合统计课"。
     =================================================== */

  /// 1. 平均分：fold 累加后除以人数；空册子直接抛 StateError
  double average() {
    if (_students.isEmpty) {
      throw StateError('成绩册为空，无法计算平均分');
    }
    final total = _students.fold<double>(0, (sum, s) => sum + s.score);
    return total / _students.length;
  }

  /// 2. 按 selector 取最大者：reduce 两两比较；空册子抛 StateError
  Student maxBy(double Function(Student) selector) {
    if (_students.isEmpty) {
      throw StateError('成绩册为空，无法取最大值');
    }
    return _students.reduce((a, b) => selector(a) >= selector(b) ? a : b);
  }

  /// 3. 及格人数：where 过滤后取长度
  int countPassed({double passLine = 60}) =>
      _students.where((s) => s.score >= passLine).length;

  /// 4. 及格率：countPassed 组合 count
  double passRate({double passLine = 60}) {
    if (_students.isEmpty) return 0;
    return countPassed(passLine: passLine) / _students.length;
  }

  /// 5. 按等级分组：fold 把每个学生挂到对应等级的列表上
  Map<String, List<Student>> groupByGrade() {
    final map = <String, List<Student>>{};
    for (final s in _students) {
      map.putIfAbsent(s.grade, () => []).add(s);
    }
    return map;
  }

  /// 6. 中位数：sort 排序后取中间（偶数个取中间两数平均）
  double median() {
    if (_students.isEmpty) {
      throw StateError('成绩册为空，无法计算中位数');
    }
    final scores = _students.map((s) => s.score).toList()..sort();
    final mid = scores.length ~/ 2;
    return scores.length.isOdd
        ? scores[mid]
        : (scores[mid - 1] + scores[mid]) / 2;
  }

  /// 7. 前 N 名：按分数降序后 take
  List<Student> topN(int n) {
    final sorted = [..._students]..sort((a, b) => b.score.compareTo(a.score));
    return sorted.take(n).toList();
  }

  /// 8. 高于某分数线的名单：where + map 链式组合
  List<String> namesAbove(double threshold) => _students
      .where((s) => s.score > threshold)
      .map((s) => '${s.name}(${s.score})')
      .toList();
}
