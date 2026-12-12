# k-kv-batch

K0636 · 批量写入计划 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单写入者 KB01 二进制批次，预期修订匹配后追加严格递增的修订号。支持空值、删除、按字节排序的半开区间读取和原子文件替换。重放时忽略不完整尾部并报告有效前缀，CRC32 损坏则拒绝。上限为 256 项每批、4 MiB 批次载荷、16 MiB 日志和 65536 条记录。调用方持有权威日志，索引依赖原始字节，不提供跨进程锁、fsync 或 etcd 磁盘兼容。

## 使用与验证

在消费项目运行 `k add kense-labs/k-kv-batch` 和 `k lock`，然后在源码中使用 `import kv_batch;`。

[实现](kv_batch.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四种预期修订、六种目标修订和六类操作序列，另查单帧全部截断点与逐位损坏。端到端检查空值、跨键排序、重复键拒绝、截断文件重开、删除、写入失败、最大修订和容量边界。未穷尽任意损坏、并发或真实断电。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
