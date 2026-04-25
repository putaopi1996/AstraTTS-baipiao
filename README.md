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

AstraTTS 是一个基于 ONNX Runtime 的文本转语音项目，当前仓库包含：

- `AstraTTS.Web`：Web 管理界面与 HTTP API
- `AstraTTS.Core`：核心推理与资源管理逻辑
- `AstraTTS.CLI`：命令行模式
- `resources-minimal`：最小可运行资源与模型文件

这个仓库现在已经整理为更适合提交到 `ModelScope 创空间` 的 Docker 版本：

- 容器默认监听 `7860`
- 支持通过 `PORT` 环境变量覆盖端口
- 仓库首页优先提供创空间部署说明
- 仍然保留本地 Docker 与源码运行方式

---

## 功能特性

- 高性能 CPU 推理
- 支持并发请求
- 支持流式音频输出
- 自带 WebUI 管理界面
- 提供 REST API
- 支持多音色与参考音频管理
- 支持配置热重载
- 支持 Docker 部署

---

## ModelScope 创空间部署

### 适用方式

这个项目更适合用 `Docker` 方式部署到 ModelScope 创空间，而不是改造成单文件 Gradio Demo。

原因是：

- 这个项目本身已经是完整的 Web 服务
- 仓库自带 `Dockerfile`
- 已经实现了 WebUI 和 API
- 还依赖 .NET、Python 和本地资源目录

所以最稳妥的做法是直接把整个仓库提交到创空间。

### 1. 创建创空间

在 ModelScope 上新建一个创空间，选择支持 `Docker` 的编程式创建方式。

### 2. 克隆创空间仓库

```bash
git lfs install
git clone http://oauth2:<你的_git_token>@www.modelscope.cn/studios/<你的用户名>/<你的创空间名>.git
cd <你的创空间名>
```

### 3. 把当前仓库内容复制进去

把本仓库全部文件复制到创空间目录中，至少确保下面这些文件和目录存在：

- `Dockerfile`
- `docker-entrypoint.sh`
- `AstraTTS.Web/`
- `AstraTTS.Core/`
- `AstraTTS.CLI/`
- `resources-minimal/`
- `tools/`
- `config.template.yaml`

### 4. 提交并推送

```bash
git add .
git commit -m "feat: add AstraTTS for ModelScope Studio"
git push
```

推送后，创空间会自动开始构建。

### 5. 访问服务

当前 Docker 镜像默认监听 `7860`，更适合创空间环境。

服务启动后你通常可以直接通过创空间页面访问 WebUI，也可以访问下面这些接口：

- `/`
- `/scalar`
- `/openapi/v1.json`
- `/api/tts/status`
- `/api/tts/info`
- `/api/tts/avatars`

---

## 创空间部署注意事项

### 默认端口

本仓库当前 Docker 版本默认使用：

```text
PORT=7860
ASPNETCORE_URLS=http://0.0.0.0:7860
```

如果创空间注入了 `PORT` 环境变量，入口脚本会自动跟随。

### Git LFS

仓库里有大量 Git LFS 资源文件，推送前建议先确认：

```bash
git lfs install
git lfs ls-files
```

如果创空间仓库没有完整拉到 LFS 文件，启动时会缺模型或词典资源。

### 冷启动

首次构建和首次启动会比较慢，因为镜像里需要准备：

- .NET 10 运行时
- Python 运行环境
- ONNX Runtime 相关 Python 依赖
- `resources-minimal` 中的模型资源

### 免费资源限制

创空间免费资源更适合演示、测试和轻量调用，不适合高并发长期稳定生产服务。对这类 TTS 项目，冷启动、资源限制和休眠都需要提前考虑。

### 配置文件

容器启动时默认会带一份 `config.yaml`，来源于 `config.template.yaml`。如果你后续要替换模型、调整默认音色或语言配置，优先修改模板文件后再重新构建。

---

## 本地 Docker 运行

如果你只是想先在本机验证：

```bash
git lfs install
git clone https://github.com/putaopi1996/AstraTTS-baipiao.git
cd AstraTTS-baipiao

docker build -t astratts-server:latest .
docker run -d --name astratts -p 5000:7860 astratts-server:latest
```

然后访问：

```text
http://localhost:5000
```

说明：

- 容器内监听 `7860`
- 宿主机对外映射为 `5000`
- 如果你更喜欢直接对齐端口，也可以使用 `-p 7860:7860`

---

## 源码运行

### 环境要求

- .NET 10 SDK
- Python 3
- 可用的 `resources-minimal` 资源目录

### Linux

```bash
./init-env.sh
dotnet run --project AstraTTS.Web/AstraTTS.Web.csproj -- --urls "http://0.0.0.0:5000"
```

### Windows

```powershell
dotnet run --project .\AstraTTS.Web\AstraTTS.Web.csproj -- --urls "http://0.0.0.0:5000"
```

---

## API 调用示例

### 查询状态

```bash
curl "http://localhost:5000/api/tts/status"
```

### 获取音色列表

```bash
curl "http://localhost:5000/api/tts/avatars"
```

### 生成 WAV 音频

```bash
curl -X POST "http://localhost:5000/api/tts/predict" \
  -H "Content-Type: application/json" \
  --data "{\"text\":\"你好，这是 AstraTTS 的测试。\"}" \
  --output output.wav
```

### 查看 OpenAPI

```text
http://localhost:5000/openapi/v1.json
http://localhost:5000/scalar
```

---

## 项目结构

```text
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

## Git 状态异常说明

如果你在 Windows 上看到异常的 `git status`，尤其是整仓 `D + ??` 或和 `git-lfs` 相关的异常，优先检查：

```bash
git lfs install
git lfs env
git lfs ls-files
```

这类现象通常不是文件真的丢了，而是：

- Git LFS 过滤器异常
- 当前运行用户没有正确访问 Git 的子进程资源
- 同步盘、沙箱或权限环境干扰了 `git-lfs filter-process`

如果只是想确认真实工作区状态，可以先临时禁用 LFS 过滤器检查：

```bash
git -c filter.lfs.process= -c filter.lfs.required=false -c filter.lfs.smudge= -c filter.lfs.clean= status --short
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
