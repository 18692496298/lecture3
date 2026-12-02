import 'package:dart_oo/gradebook.dart';
import 'package:dart_oo/student.dart';

/// 步骤二：统计功能演示 —— 展示 8 个集合统计方法的结果
void main() {
  final book = GradeBook(courseName: '移动应用软件开发实践');

  book.add(Student(id: '2026001', name: '姚文婷', score: 92));
  book.add(Student.fromJson({'id': '2026002', 'name': '张三', 'score': 75.5}));
  book.add(Student(id: '2026003', name: '李四', score: 58));
  book.add(Student(id: '2026004', name: '王五', score: 88));
  book.add(Student.absent(id: '2026005', name: '赵六')); // 缺考，0 分

  print('==== ${book.courseName} 统计（共 ${book.count} 人）====');
  print('平均分   average()      -> ${book.average().toStringAsFixed(2)}');
  print('最高分   maxBy()        -> ${book.maxBy((s) => s.score)}');
  print('及格人数 countPassed()  -> ${book.countPassed()} 人');
  print('及格率   passRate()     -> ${(book.passRate() * 100).toStringAsFixed(1)}%');
  print('中位数   median()       -> ${book.median()}');
  print('前 3 名  topN(3)        -> ${book.topN(3).map((s) => s.name).join('、')}');
  print('85 分以上 namesAbove(85) -> ${book.namesAbove(85).join('、')}');
  print('---- 按等级分组 groupByGrade() ----');
  book.groupByGrade().forEach((grade, list) {
    print('$grade(${list.length}人): ${list.map((s) => s.name).join('、')}');
  });

  // 校验 setter 演示：非法成绩会被拒绝
  try {
    book.add(Student(id: '2026006', name: '孙七', score: 105));
  } on ArgumentError catch (e) {
    print('拦截非法输入: ${e.message}');
  }
}
