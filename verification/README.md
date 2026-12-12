# 有限域契约验证

- 实现提交 `b15a06e3026000485ba5a4db4528c8e749971445`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为实现 SipHash-2-4 的 16 字节密钥、64 位结果和增量更新，结束时重置状态。使用小端消息字，拒绝其他变体与错误密钥长度。未验证时序、内存擦除或抗碰撞安全性。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 64 个，为假的有 192 个。
- 输入边界为按 https://github.com/veorq/SipHash/blob/master/vectors.h 的递增字节构造 0–63 字节样本，独立用 siphash 0.0.1 生成预期值，比较整块与逐字节更新，覆盖未知算法、短密钥和长密钥。另测 abc、257 字节长度环绕、失败后继续及重复结束。
- 契约文件 SHA-256 为 `5334e3fcc24d2e66debd1f9138ec96a5a5ccc703d4d68b06c2c080757af4edcd`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `rotl(v[1], 13)` 改为 `rotl(v[1], 12)` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
