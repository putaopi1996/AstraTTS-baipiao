# AstraTTS

<p align="center">
  <img src="images/banner.png" alt="AstraTTS Banner" width="800">
</p>

<p align="center">
  <strong>高性能跨平台 TTS 引擎，支持 WebUI、HTTP API、流式合成与多音色管理。</strong>
</p>

<p align="center">
  <a href="./README_EN.md">English</a> | 简体中文
</p>

---

## 项目简介

AstraTTS 是一个基于 ONNX Runtime 的文本转语音项目，支持中、英、日三种语言的文本转语音合成。

### 核心模块

| 模块 | 说明 |
|------|------|
| `AstraTTS.Web` | Web 管理界面与 HTTP API |
| `AstraTTS.Core` | 核心推理与资源管理逻辑 |
| `AstraTTS.CLI` | 命令行模式 |
| `resources-minimal` | 最小可运行资源与模型文件 |

### 功能特性

- 高性能 CPU 推理 (ONNX Runtime)
- 多语言支持：中文、英文、日文
- 流式音频输出
- 自带 WebUI 管理界面
- REST API
- 多音色与参考音频管理
- Docker 部署支持

---

## ModelScope 创空间部署

本仓库为适配 ModelScope 创空间 Docker 部署的版本。

### 部署步骤

**1. 克隆创空间仓库**

```bash
git lfs install
git clone http://oauth2:<你的_git_token>@www.modelscope.cn/studios/<你的用户名>/<你的创空间名>.git
```

**2. 将本仓库内容复制到创空间目录**

确保以下文件和目录存在：

- `Dockerfile`
- `docker-entrypoint.sh`
- `AstraTTS.Web/`
- `AstraTTS.Core/`
- `AstraTTS.CLI/`
- `resources-minimal/`
- `config.template.yaml`

**3. 提交推送**

```bash
git add .
git commit -m "feat: add AstraTTS for ModelScope Studio"
git push
```

### 配置说明

| 环境变量 | 默认值 | 说明 |
|----------|--------|------|
| `PORT` | `7860` | 服务监听端口 |
| `ASPNETCORE_URLS` | `http://0.0.0.0:7860` | ASP.NET Core 监听地址 |

### 访问接口

- `/` - WebUI 主页
- `/scalar` - API 文档
- `/openapi/v1.json` - OpenAPI 定义
- `/api/tts/status` - 服务状态
- `/api/tts/info` - 模型信息
- `/api/tts/avatars` - 音色列表
- `/api/tts/predict` - 语音合成

### API 调用示例

```bash
# 查询状态
curl "http://localhost:7860/api/tts/status"

# 获取音色列表
curl "http://localhost:7860/api/tts/avatars"

# 合成语音
curl -X POST "http://localhost:7860/api/tts/predict" \
  -H "Content-Type: application/json" \
  --data '{"text":"你好，这是 AstraTTS 的测试。"}' \
  --output output.wav
```

---

## 项目结构

```
AstraTTS/
├─ AstraTTS.CLI/
├─ AstraTTS.Core/
├─ AstraTTS.Tests/
├─ AstraTTS.Web/
├─ resources-minimal/
├─ tools/
├─ Dockerfile
├─ docker-entrypoint.sh
├─ config.template.yaml
└─ README.md
```

---

## 许可证

MIT License

---

## 致谢

- [Genie-TTS](https://github.com/High-Logic/Genie-TTS)
- [GPT-SoVITS](https://github.com/RVC-Boss/GPT-SoVITS)
- [GPT-SoVITS Minimal Inference](https://github.com/GPT-SoVITS-Devel/GPT-SoVITS_minimal_inference)
- [ONNX Runtime](https://onnxruntime.ai/)
- [NAudio](https://github.com/naudio/NAudio)
