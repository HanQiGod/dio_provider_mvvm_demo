# dio_provider_mvvm_demo

基于文章《Flutter Dio完整封装+Provider MVVM实战：从网络层到状态管理的全链路指南！》整理的可运行 Flutter demo。

## 文章地址

https://mp.weixin.qq.com/s/67eVF6HuM15wHhoAFZXJOQ

## 这个 demo 演示了什么

- `Dio` 单例封装，统一响应解析和错误映射
- `AuthInterceptor` 自动注入 `Bearer Token`
- `RefreshInterceptor` 处理 `401`，并通过共享 `Future` 避免并发重复刷新
- `Provider + MVVM` 分层：`repositories`、`viewmodels`、`views`
- 使用本地 mock adapter 模拟接口，无需真实后端即可跑通完整链路

## 关键演示路径

1. 登录页默认填好 `demo / 123456`
2. 登录接口故意返回一个“已过期 access token”
3. 首页并发请求 `/me` 与 `/dashboard`
4. 两个请求都会先拿到 `401`
5. `RefreshInterceptor` 只触发一次 refresh
6. 原请求自动重试，页面最终成功展示数据

## 项目结构

```text
lib/
├── core/network/
│   ├── api_response.dart
│   ├── app_exception.dart
│   ├── http_manager.dart
│   ├── interceptors/
│   └── mock/
├── models/
├── repositories/
├── services/
├── viewmodels/
└── views/
```