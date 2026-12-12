# 有限域契约验证

- 实现提交 `24e3078f3eaf5eebc1b6b5596152c8cbaaeb9402`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为纯 K 读取仅含 WASI Preview 1 path_open 函数导入的最小模块，校验签名、类型索引和节边界。访问指定根目录的相对目录并返回列表，按成功调用扣预算。拒绝父路径和符号链接，要求挂载树稳定。无字节码执行、外部 WASI 运行时或跨平台保证。
- [独立判据及枚举](model.k) 生成 175 个观察值，期望为真的有 7 个，为假的有 168 个。
- 输入边界为14 个相对或非法路径乘两个导入状态和四个预算，另对合法模块枚举所有截断前缀并检查错误位置。真实临时目录测试覆盖缺少导入、预算耗尽和输出保留。
- 契约文件 SHA-256 为 `c49eb79cb1fa2cc47027851bc7f99b0f9733d37df5301421d78e91bfe0bcbfdd`。

## 结果

```text
states: 349 generated, 175 distinct, 0 left on queue, depth 2
actions (times enabled): Done=174 Evaluate=174
VERDICT: PASS
states: 351 generated, 176 distinct, 0 left on queue, depth 2
actions (times enabled): Done=175 Evaluate=175
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if budget <= 0` 改为 `if budget < 0` 后，第 5 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
