# k-async-barrier

K0147 · 多方屏障 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单协调者、1–64 方可复用屏障，每次到达创建一张异步票据。到齐交付正代号，任一有效取消或关闭向本代全体交付负代号，完成后取消无效。等待超时不撤销登记，调用者显式取消和释放。未验证多线程同时改写屏障、异常耗尽通道资源或外部篡改票据。

## 使用与验证

在消费项目运行 `k add kense-labs/k-async-barrier` 和 `k lock`，然后在源码中使用 `import async_barrier;`。

[实现](async_barrier.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

参与方和到达上限各 1–5、取消对象 0–5，检查取消成功条件、待处理数、最终代号、重复接收和重复释放。端到端另测两个等待者超时后完成、三方异步接收、下一代取消和关闭拒绝。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
