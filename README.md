# k-digest-sip

K0310 · 键控哈希 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

实现 SipHash-2-4 的 16 字节密钥、64 位结果和增量更新，结束时重置状态。使用小端消息字，拒绝其他变体与错误密钥长度。未验证时序、内存擦除或抗碰撞安全性。

## 架构与安装

公开接口与实现位于 [`digest_sip.k`](digest_sip.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import digest_sip;`：

```sh
k add kense-labs/k-digest-sip --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](digest_sip.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：按 https://github.com/veorq/SipHash/blob/master/vectors.h 的递增字节构造 0–63 字节样本，独立用 siphash 0.0.1 生成预期值，比较整块与逐字节更新，覆盖未知算法、短密钥和长密钥。另测 abc、257 字节长度环绕、失败后继续及重复结束。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
