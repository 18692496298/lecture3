/// Logger mixin —— 步骤三：用混入替代继承注入日志能力
///
/// 为什么用 mixin 而不用继承（对应自主实践第 2 项）：
/// 1. Dart 是单继承语言。如果 GradeBook extends LoggerBase，就占用了唯一的
///    继承位，以后想再继承别的基类（比如 PersistableBase）就不可能了；
/// 2. mixin 是"能力组合"：任何类只要 with Logger 就获得日志能力，
///    还能叠加多个混入（with Logger, Timer），按需自由组合；
/// 3. 日志与"成绩册"在业务上没有"是一种"的关系，不该用 is-a 继承，
///    用 mixin 表达"具有某种能力"（can-do）语义更准确。
///
/// 同名方法规则（教师验收常问）：
/// with 子句从左到右做线性叠加，**写在最右边的混入优先级最高**。
/// 如果类本身、左侧混入、右侧混入都有 log()，生效顺序是：
/// 本类覆盖右侧混入 > 右侧混入覆盖左侧混入 > 左侧混入覆盖父类。
/// 即"越靠右越优先，本类永远优先于所有混入"。
mixin Logger {
  void log(String message) {
    print('[LOG ${DateTime.now().toIso8601String()}] $message');
  }
}
