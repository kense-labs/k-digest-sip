# k-digest-sip

K0310 · 键控哈希 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

实现 SipHash-2-4 的 16 字节密钥、64 位结果和增量更新，结束时重置状态。使用小端消息字，拒绝其他变体与错误密钥长度。未验证时序、内存擦除或抗碰撞安全性。

## 使用与验证

在消费项目运行 `k add kense-labs/k-digest-sip` 和 `k lock`，然后在源码中使用 `import digest_sip;`。

[实现](digest_sip.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

按 https://github.com/veorq/SipHash/blob/master/vectors.h 的递增字节构造 0–63 字节样本，独立用 siphash 0.0.1 生成预期值，比较整块与逐字节更新，覆盖未知算法、短密钥和长密钥。另测 abc、257 字节长度环绕、失败后继续及重复结束。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
