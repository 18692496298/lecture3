# 进度报告3（第5周·Dart语言基础二：面向对象与集合）

> 作者：姚文婷 · 课程：移动应用软件开发实践 · 2026 秋
> 仓库：https://github.com/18692496298/lecture3 （本报告位于 `lecture3/progress.md`，代码位于仓库根目录）

## 一、任务理解

本次作业要用 Dart 类建模一个"课程成绩册"，核心是**面向对象 + 集合统计**两件事：

1. **案例复现（三步三次提交）**：`dart create dart_oo` 创建项目；lib 下建模 `Student`（学生）与 `GradeBook`（成绩册）两个类（首次提交）；给 GradeBook 添加 average / maxBy / countPassed / groupByGrade 等统计方法，全部用集合方法组合实现（第二次提交）；再写一个 `Logger` mixin 混入 GradeBook，并在 test/ 下写至少 2 个用例让 `dart test` 全绿（第三次提交）。
2. **自主实践 5 项**：类设计合理性（封装/命名构造/校验 setter）、用 mixin 替代一层继承并说明理由、至少 5 个集合方法组合统计、至少 2 个测试用例覆盖正常与异常路径、AI 使用标注。
3. **验收标准**：`dart run` 统计输出正确（我会手算核对每个数字）；`dart test` 全绿；能口头解释 `with` 混入对同名方法的影响（线性叠加、越靠右越优先）；每一步对应一次 git 提交，说明清晰。

## 二、环境与工具

| 项目 | 版本/说明 |
|------|-----------|
| 操作系统 | Windows（华为笔记本） |
| Dart SDK | 3.9.2 (stable)，随 Flutter SDK 自带（`D:\flutter\bin\dart.bat`），`dart --version` 已验证 |
| 编辑器 | TraeCode（AI 辅助编程） |
| 运行目标 | 命令行（dart run），本作业不涉及 Web/模拟器/真机 |
| 包镜像 | PUB_HOSTED_URL=https://pub.flutter-io.cn（国内镜像加速） |
| AI 工具 | TraeCode 内置 AI（详见第七节使用记录） |

## 三、过程记录（时间线）

1. `dart create dart_oo --template console` 创建项目，`git init` 初始化仓库；
2. **步骤一（建模）**：编写 `lib/student.dart`（封装字段、校验 setter、fromJson/absent 命名构造）与 `lib/gradebook.dart`（增删查），改写 `bin/dart_oo.dart` 演示，`dart analyze` 零问题、`dart run` 输出正确、冒烟测试 2 个通过 → 提交 `c06becc feat: 建模：Student 类（封装、命名构造、校验 setter）`；
3. **步骤二（统计功能）**：GradeBook 追加 8 个集合统计方法，手算核对每个输出 → 提交 `584e994 feat: 统计功能：average/maxBy/countPassed/groupByGrade 等集合链方法`；
4. **步骤三（mixin 与测试）**：新建 `lib/logger.dart` mixin，GradeBook 改为 `class GradeBook with Logger`，add/remove 内调用 `log()`；重写 `test/dart_oo_test.dart` 为 3 组共 6 个用例 → `dart test` 全绿 → 提交 `6f993cf feat: mixin 与测试：Logger 混入 GradeBook，test 覆盖正常与异常路径`；
5. 撰写本进度报告并存入 `lecture3/progress.md`。

## 四、关键代码（逐行解释）

### 4.1 校验 setter 与 `this.` 陷阱（Student，AI 生成 + 本人调试修正）

```dart
Student({required this.id, required String name, required double score})
    : _name = '',        // 先给私有字段一个占位值，才能通过 analyzer 的可空检查
      _score = 0 {
  this.name = name;     // 必须写 this.name 才会调用 set name 校验
  this.score = score;   // 写成 name = name 只是参数自我赋值，校验被绕过！
}

set score(double value) {
  if (value.isNaN || value < 0 || value > 100) {
    throw ArgumentError('成绩必须在 0~100 之间，收到: $value'); // 非法输入直接抛异常
  }
  _score = value;       // 校验通过才写入字段
}
```

- 第 1~4 行：主构造用初始化列表把私有字段置空，字段校验统一走 setter，保证"非法对象不可能被创建"；
- 第 5~6 行：**这是我实际踩过的坑**（见第六节问题2）——不带 `this.` 的赋值命中的是构造参数这个局部变量，而不是 setter；
- 第 8~13 行：setter 是校验的唯一入口，NaN 也被拦截。

### 4.2 集合统计（GradeBook，AI 生成 + 手算验证）

```dart
double average() {
  if (_students.isEmpty) {
    throw StateError('成绩册为空，无法计算平均分');   // 空册子除零没有意义，直接抛异常
  }
  final total = _students.fold<double>(0, (sum, s) => sum + s.score); // fold 累加
  return total / _students.length;
}

Student maxBy(double Function(Student) selector) =>
    _students.reduce((a, b) => selector(a) >= selector(b) ? a : b); // reduce 两两比较留大者

Map<String, List<Student>> groupByGrade() {
  final map = <String, List<Student>>{};
  for (final s in _students) {
    map.putIfAbsent(s.grade, () => []).add(s); // 等级作 key，首次出现时建空列表
  }
  return map;
}
```

- average：`fold<double>(0, ...)` 从 0 累加每人分数；先判空抛 StateError，避免无意义的除零；
- maxBy：接收一个函数参数 selector，reduce 保留较大者，统计逻辑不写死（可按任意数值字段取最大）；
- groupByGrade：`putIfAbsent` 惰性建组，一行完成分组。

### 4.3 mixin 混入（步骤三核心，AI 生成 + 测试验证）

```dart
class GradeBook with Logger {          // with 混入，不占用继承位
  void add(Student s) {
    ...
    log('添加学生 ${s.name}(${s.id})，当前 ${_students.length} 人'); // 调用混入提供的方法
  }
}
```

- `with Logger` 让 GradeBook 直接获得 log() 方法，业务代码一行即可打日志；
- 同名方法规则：with 从左到右线性叠加，**越靠右的混入优先级越高，本类方法永远覆盖所有混入**。如果 GradeBook 自己也定义了 log()，就会覆盖 Logger 的版本；两个混入同名时右边的胜出。

## 五、检查点结果

| 检查点 | 结果 | 证据 |
|--------|------|------|
| `dart analyze` | No issues found! | 控制台输出 |
| `dart run` 统计输出正确 | 通过（手算核对：总分 313.5÷5=62.70，中位数 75.5，及格 3/5=60%，分组 优秀1/良好1/中等1/不及格2） | 运行输出见第八节 |
| `dart test` 全绿 | 00:00 +6: All tests passed!（6 个用例：正常 2 + 异常 3 组 + mixin 1） | 测试输出见第八节 |
| 三次提交说明清晰 | c06becc 建模 → 584e994 统计功能 → 6f993cf mixin与测试 | git log 见第八节 |

## 六、问题与调试（真实记录）

**问题1：重定向构造编译报错 `A redirecting constructor can't have other initializers`**

- 现象：`Student.absent({required this.id, required String name}) : this(name: name, score: 0);` 编译失败，报错指向参数里的 `this.id`；
- 定位：逐字读报错——"重定向构造不能有其他初始化器"，而参数列表里的 `this.id` 就是一个初始化器；
- 解决：参数改成普通形参 `required String id`，并在重定向调用里显式传 `this(id: id, name: name, score: 0)`，编译通过。

**问题2：`dart run` 输出全是空名字和 0 分（最隐蔽）**

- 现象：`dart run` 打印 `Student(2026001, , 0.0)`，三个学生姓名成绩全丢；且非法成绩 105 竟然没被拦截；
- 定位：名字和分数都是空 → 怀疑构造函数没给字段赋值。检查发现我写的是 `name = name;`——Dart 中构造参数是**局部变量**，这句只是"参数赋给参数自己"，setter 根本没被调用，字段停留在初始化列表给的空值上；校验失效、字段为空两个现象由同一个根因解释；
- 解决：改成 `this.name = name; this.score = score;`，`dart run` 立即输出正确数据，非法输入也开始抛 ArgumentError。教训：**Dart 里想调用 setter 必须带 `this.`**，这是与 Java 习惯差异最大的一处。

## 七、AI 使用记录（TraeCode）

| 用途 | 指令摘要 | AI 输出 | 本人验证方式 |
|------|----------|---------|--------------|
| 脚手架与类设计 | "创建 dart_oo 项目，Student 封装+校验 setter+命名构造，GradeBook 增删查" | student.dart / gradebook.dart 全部代码 | `dart analyze` 零问题；`dart run` 演示；发现并修正 `name = name` 陷阱（问题2） |
| 集合统计实现 | "用 fold/where/reduce/putIfAbsent 实现 8 个统计方法，空册子抛 StateError" | 统计方法代码 | 用测试数据手算每个结果（62.70 / 75.5 / 60%）逐一核对 |
| mixin 与测试 | "Logger mixin 替代继承并说明理由；写正常+异常测试用例" | logger.dart + 6 个测试用例 | `dart test` 6/6 全绿；期望值（78.375、81.75 等）均手工验算 |
| 调试辅助 | "重定向构造报错是什么意思" | 解释 + 修改建议 | 按 suggestion 修改后编译通过（问题1） |

声明：以上代码均为 AI 辅助生成、本人逐行核对并运行验证；两处真实 bug（问题1、问题2）由运行与测试暴露后修复。本人对提交内容负责。

## 八、证据截图

> 以下为控制台输出（提交雨课堂时可截图替换）：

**`dart run` 统计输出（含 Logger 日志）：**

```
[LOG 2026-10-14T23:05:12.756] 添加学生 姚文婷(2026001)，当前 1 人
==== 移动应用软件开发实践 统计（共 5 人）====
平均分   average()      -> 62.70
最高分   maxBy()        -> Student(2026001, 姚文婷, 92.0)
及格人数 countPassed()  -> 3 人
及格率   passRate()     -> 60.0%
中位数   median()       -> 75.5
前 3 名  topN(3)        -> 姚文婷、王五、张三
优秀(1人): 姚文婷  良好(1人): 王五  中等(1人): 张三  不及格(2人): 李四、赵六
拦截非法输入: 成绩必须在 0~100 之间，收到: 105.0
```

**`dart test` 全绿：**

```
00:00 +6: All tests passed!
```

**Git 三次提交记录：**

```
6f993cf feat: mixin 与测试：Logger 混入 GradeBook，test 覆盖正常与异常路径
584e994 feat: 统计功能：average/maxBy/countPassed/groupByGrade 等集合链方法
c06becc feat: 建模：Student 类（封装、命名构造、校验 setter）
```

## 九、自评（对照 5 项自主实践）

| 序 | 要求 | 完成情况 |
|----|------|----------|
| 1 | 类设计合理性 | ✅ Student 私有字段封装、set name/score 校验、fromJson 与 absent 两个命名构造 |
| 2 | mixin 改造 | ✅ Logger 混入替代继承方案，理由（单继承位、能力组合、can-do 语义）写在 logger.dart 注释与本报告 4.3 |
| 3 | 集合统计课 | ✅ 8 个方法（average/maxBy/countPassed/passRate/groupByGrade/median/topN/namesAbove）全部 fold/where/reduce/map/sort 组合实现，超出"至少 5 个" |
| 4 | 单元调试 | ✅ 6 个用例：正常路径 2 个 + 异常路径 3 组（非法成绩/空姓名/重复学号/空册子）+ mixin 类型检查 1 个，`dart test` 全绿 |
| 5 | AI 使用标注 | ✅ 见第七节清单；代码文件头均有 AI 标注；两次真实调试记录见第六节 |

## 十、一句话收获与下一步计划

**一句话收获**：Dart 的 setter 校验必须用 `this.xxx = xxx` 才会触发、重定向构造不能带初始化器——这两处和 Java 的差异让我真正理解了 Dart 构造函数的执行顺序。

**遗留问题**：`with` 多个混入且类本身也有同名方法时，super 调用链（`super.log()`）的具体走向还想动手验证一次。

**下次课预习要点**：Flutter 侧将进入界面开发，计划预习 Dart 异步（Future/async-await）与空安全运算符（?. ??!）在 UI 事件回调里的用法。
