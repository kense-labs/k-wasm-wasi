# k-wasm-wasi

K1041 · 系统接口适配 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

纯 K 读取仅含 WASI Preview 1 path_open 函数导入的最小模块，校验签名、类型索引和节边界。访问指定根目录的相对目录并返回列表，按成功调用扣预算。拒绝父路径和符号链接，要求挂载树稳定。无字节码执行、外部 WASI 运行时或跨平台保证。

## 架构与安装

公开接口与实现位于 [`wasm_wasi.k`](wasm_wasi.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import wasm_wasi;`：

```sh
k add kense-labs/k-wasm-wasi --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](wasm_wasi.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：14 个相对或非法路径乘两个导入状态和四个预算，另对合法模块枚举所有截断前缀并检查错误位置。真实临时目录测试覆盖缺少导入、预算耗尽和输出保留。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
