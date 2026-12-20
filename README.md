# k-kv-batch

K0636 · 批量写入计划 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单写入者 KB01 二进制批次，预期修订匹配后追加严格递增的修订号。支持空值、删除、按字节排序的半开区间读取和原子文件替换。重放时忽略不完整尾部并报告有效前缀，CRC32 损坏则拒绝。上限为 256 项每批、4 MiB 批次载荷、16 MiB 日志和 65536 条记录。调用方持有权威日志，索引依赖原始字节，不提供跨进程锁、fsync 或 etcd 磁盘兼容。

## 架构与安装

根门面 [`kv_batch.k`](kv_batch.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import kv_batch;`：

```sh
k add kense-labs/k-kv-batch --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](kv_batch.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四种预期修订、六种目标修订和六类操作序列，另查单帧全部截断点与逐位损坏。端到端检查空值、跨键排序、重复键拒绝、截断文件重开、删除、写入失败、最大修订和容量边界。未穷尽任意损坏、并发或真实断电。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
