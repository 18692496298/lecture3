/// Student 类 —— 课程成绩册的学生模型（步骤一：建模）
///
/// 设计要点（对应自主实践第 1 项：类设计合理性）：
/// 1. 字段封装：_name、_score 均为私有字段，外部只能通过 getter/setter 访问；
/// 2. 校验 setter：set name 拒绝空姓名，set score 拒绝 0~100 之外的成绩，
///    非法输入抛 ArgumentError，保证"不合法的对象不可能被创建出来"；
/// 3. 命名构造：fromJson 从 Map 重建对象，absent 表示缺考（成绩记 0 分）。
///
/// 标注：本文件由 TraeCode（AI）辅助生成，本人已通过 dart analyze、
/// dart run 与 dart test（正常+异常用例）验证行为，并对每行逻辑做了核对。
class Student {
  final String id; // 学号，创建后不可变

  String _name; // 姓名，私有字段
  double _score; // 成绩，私有字段（0~100）

  /// 主构造：通过 setter 完成校验，非法参数直接抛异常
  /// 陷阱：这里必须写 this.name = name（带 this 才会调用 setter）；
  /// 直接写 name = name 只是把参数赋给了参数自己，校验根本不会执行。
  Student({required this.id, required String name, required double score})
      : _name = '',
        _score = 0 {
    this.name = name; // 走 set name 校验
    this.score = score; // 走 set score 校验
  }

  /// 命名构造一：从 JSON Map 重建学生对象
  Student.fromJson(Map<String, Object?> json)
      : this(
          id: json['id']! as String,
          name: json['name']! as String,
          score: (json['score']! as num).toDouble(),
        );

  /// 命名构造二：缺考学生，成绩记 0 分
  /// 注意：重定向构造（: this(...)）的参数列表里不能写 this.id，
  /// 否则报 "A redirecting constructor can't have other initializers"。
  Student.absent({required String id, required String name})
      : this(id: id, name: name, score: 0);

  String get name => _name;
  double get score => _score;

  bool get isAbsent => _score == 0; // 是否缺考（辅助属性）

  set name(String value) {
    final v = value.trim();
    if (v.isEmpty) {
      throw ArgumentError('姓名不能为空');
    }
    _name = v;
  }

  set score(double value) {
    if (value.isNaN || value < 0 || value > 100) {
      throw ArgumentError('成绩必须在 0~100 之间，收到: $value');
    }
    _score = value;
  }

  /// 等级：优秀/良好/中等/及格/不及格（步骤二 groupByGrade 会用到）
  String get grade {
    if (_score >= 90) return '优秀';
    if (_score >= 80) return '良好';
    if (_score >= 70) return '中等';
    if (_score >= 60) return '及格';
    return '不及格';
  }

  @override
  String toString() => 'Student($id, $_name, $_score)';
}
