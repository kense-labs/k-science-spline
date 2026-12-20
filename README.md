# k-science-spline

K1622 · 样条拟合 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

自然三次样条（Natural Cubic Spline）三对角求解与求值，满足插值节点精确通过与边界二阶导为零。

## 架构与安装

根门面 [`science_spline.k`](science_spline.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import science_spline;`：

```sh
k add kense-labs/k-science-spline --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](science_spline.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：节点数、严格递增检查与端点/内部求值点共 24 组状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
