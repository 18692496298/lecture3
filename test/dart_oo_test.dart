import 'package:dart_oo/gradebook.dart';
import 'package:dart_oo/logger.dart';
import 'package:dart_oo/student.dart';
import 'package:test/test.dart';

/// 步骤三：GradeBook 完整测试套件
/// 覆盖：正常路径（统计结果正确性）+ 异常路径（非法输入与空册子）
/// 标注：AI 辅助生成，本人逐条核对了期望值（手算）后确认。
void main() {
  // 每个用例独立的测试夹具
  GradeBook makeBook() {
    final book = GradeBook(courseName: '测试课程');
    book.add(Student(id: '1', name: '甲', score: 92));
    book.add(Student(id: '2', name: '乙', score: 75.5));
    book.add(Student(id: '3', name: '丙', score: 58));
    book.add(Student(id: '4', name: '丁', score: 88));
    return book;
  }

  group('正常路径：集合统计', () {
    test('average/maxBy/countPassed/passRate/median 计算正确', () {
      final book = makeBook();
      // 手算核对：总分 92+75.5+58+88=313.5，平均 78.375
      expect(book.average(), closeTo(78.375, 0.0001));
      expect(book.maxBy((s) => s.score).name, '甲');
      expect(book.countPassed(), 3); // 92、75.5、88 及格
      expect(book.passRate(), closeTo(0.75, 0.0001));
      expect(book.median(), closeTo(81.75, 0.0001)); // (75.5+88)/2
    });

    test('topN/namesAbove/groupByGrade 分组与排序正确', () {
      final book = makeBook();
      expect(book.topN(2).map((s) => s.name), ['甲', '丁']);
      expect(book.namesAbove(80).length, 2);
      final grouped = book.groupByGrade();
      expect(grouped['优秀']!.length, 1); // 92
      expect(grouped['良好']!.length, 1); // 88
      expect(grouped['中等']!.length, 1); // 75.5
      expect(grouped['不及格']!.length, 1); // 58
      expect(grouped.containsKey('及格'), isFalse); // 没有 60~69 的学生
    });
  });

  group('异常路径：非法输入与边界', () {
    test('成绩超出 0~100 应抛 ArgumentError', () {
      expect(() => Student(id: '9', name: '错', score: 105),
          throwsArgumentError);
      expect(() => Student(id: '9', name: '错', score: -1),
          throwsArgumentError);
      expect(() => Student(id: '9', name: '错', score: double.nan),
          throwsArgumentError);
    });

    test('空姓名与重复学号应抛 ArgumentError', () {
      expect(() => Student(id: '9', name: '   ', score: 80),
          throwsArgumentError);
      final book = makeBook();
      expect(() => book.add(Student(id: '1', name: '重复', score: 60)),
          throwsArgumentError);
    });

    test('空成绩册统计应抛 StateError', () {
      final empty = GradeBook(courseName: '空');
      expect(() => empty.average(), throwsStateError);
      expect(() => empty.maxBy((s) => s.score), throwsStateError);
      expect(() => empty.median(), throwsStateError);
    });
  });

  group('mixin 验证', () {
    test('GradeBook 应是 Logger（with 混入的类型检查）', () {
      final book = makeBook();
      expect(book, isA<Logger>());
    });
  });
}
