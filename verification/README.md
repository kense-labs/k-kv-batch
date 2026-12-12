# 有限域契约验证

- 实现提交 `989275eeda82ded7bbacd0890f015f75a3dabe6d`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为单写入者 KB01 二进制批次，预期修订匹配后追加严格递增的修订号。支持空值、删除、按字节排序的半开区间读取和原子文件替换。重放时忽略不完整尾部并报告有效前缀，CRC32 损坏则拒绝。上限为 256 项每批、4 MiB 批次载荷、16 MiB 日志和 65536 条记录。调用方持有权威日志，索引依赖原始字节，不提供跨进程锁、fsync 或 etcd 磁盘兼容。
- [独立判据及枚举](model.k) 生成 460 个观察值，期望为真的有 10 个，为假的有 450 个。
- 输入边界为四种预期修订、六种目标修订和六类操作序列，另查单帧全部截断点与逐位损坏。端到端检查空值、跨键排序、重复键拒绝、截断文件重开、删除、写入失败、最大修订和容量边界。未穷尽任意损坏、并发或真实断电。
- 契约文件 SHA-256 为 `aa5c925af2c6c96068507eb6b912fb66a7d1517e7b3dbb12c69a76d71f5509aa`。

## 结果

```text
states: 919 generated, 460 distinct, 0 left on queue, depth 2
actions (times enabled): Done=459 Evaluate=459
VERDICT: PASS
states: 921 generated, 461 distinct, 0 left on queue, depth 2
actions (times enabled): Done=460 Evaluate=460
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `state.latest != expected` 改为 `state.latest < expected` 后，第 7 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
