# 有限域契约验证

- 实现提交 `44dd9502b2fd3e386ae375cb0eae74e40cc23a6c`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为单协调者、1–64 方可复用屏障，每次到达创建一张异步票据。到齐交付正代号，任一有效取消或关闭向本代全体交付负代号，完成后取消无效。等待超时不撤销登记，调用者显式取消和释放。未验证多线程同时改写屏障、异常耗尽通道资源或外部篡改票据。
- [独立判据及枚举](model.k) 生成 150 个观察值，期望为真的有 20 个，为假的有 130 个。
- 输入边界为参与方和到达上限各 1–5、取消对象 0–5，检查取消成功条件、待处理数、最终代号、重复接收和重复释放。端到端另测两个等待者超时后完成、三方异步接收、下一代取消和关闭拒绝。
- 契约文件 SHA-256 为 `68e595ff048e00e6ae53d44f0d77e8da257f6c2431b878ad0b04468705d34ac5`。

## 结果

```text
states: 299 generated, 150 distinct, 0 left on queue, depth 2
actions (times enabled): Done=149 Evaluate=149
VERDICT: PASS
states: 301 generated, 151 distinct, 0 left on queue, depth 2
actions (times enabled): Done=150 Evaluate=150
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `b.count == b.parties` 改为 `b.count > b.parties` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
