# k-async-barrier

K0147 · 多方屏障 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单协调者、1–64 方可复用屏障，每次到达创建一张异步票据。到齐交付正代号，任一有效取消或关闭向本代全体交付负代号，完成后取消无效。等待超时不撤销登记，调用者显式取消和释放。未验证多线程同时改写屏障、异常耗尽通道资源或外部篡改票据。

## 架构与安装

公开接口与实现位于 [`async_barrier.k`](async_barrier.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_barrier;`：

```sh
k add kense-labs/k-async-barrier --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_barrier.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：参与方和到达上限各 1–5、取消对象 0–5，检查取消成功条件、待处理数、最终代号、重复接收和重复释放。端到端另测两个等待者超时后完成、三方异步接收、下一代取消和关闭拒绝。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
