# k-wasm-wasi

K1041 · 系统接口适配 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

纯 K 读取仅含 WASI Preview 1 path_open 函数导入的最小模块，校验签名、类型索引和节边界。访问指定根目录的相对目录并返回列表，按成功调用扣预算。拒绝父路径和符号链接，要求挂载树稳定。无字节码执行、外部 WASI 运行时或跨平台保证。

## 使用与验证

在消费项目运行 `k add kense-labs/k-wasm-wasi` 和 `k lock`，然后在源码中使用 `import wasm_wasi;`。

[实现](wasm_wasi.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

14 个相对或非法路径乘两个导入状态和四个预算，另对合法模块枚举所有截断前缀并检查错误位置。真实临时目录测试覆盖缺少导入、预算耗尽和输出保留。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
