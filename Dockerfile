ARG REGISTRY=swr.cn-north-4.myhuaweicloud.com/ddn-k8s/mcr.microsoft.com

FROM ${REGISTRY}/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY ["AstraTTS.Web/AstraTTS.Web.csproj", "AstraTTS.Web/"]
COPY ["AstraTTS.Core/AstraTTS.Core.csproj", "AstraTTS.Core/"]
COPY ["AstraTTS.CLI/AstraTTS.CLI.csproj", "AstraTTS.CLI/"]
RUN dotnet restore "AstraTTS.Web/AstraTTS.Web.csproj"

COPY . .

WORKDIR /src/AstraTTS.Web
RUN dotnet publish "AstraTTS.Web.csproj" -c Release -o /app/publish /p:UseAppHost=false

WORKDIR /src
RUN cp config.template.yaml /app/publish/config.template.yaml && \
    cp config.template.yaml /app/publish/config.yaml && \
    mkdir -p /app/publish/tools/converter && \
    cp -r tools/converter/v1_converter.py /app/publish/tools/converter/ && \
    cp -r tools/converter/templates /app/publish/tools/converter/

FROM ${REGISTRY}/dotnet/aspnet:10.0 AS final
WORKDIR /home/user/app

RUN sed -i 's/archive.ubuntu.com/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list.d/ubuntu.sources && \
    sed -i 's/security.ubuntu.com/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list.d/ubuntu.sources || true && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

ENV VIRTUAL_ENV=/opt/venv
RUN python3 -m venv $VIRTUAL_ENV
ENV PATH="$VIRTUAL_ENV/bin:$PATH"
RUN pip install --no-cache-dir -i https://pypi.tuna.tsinghua.edu.cn/simple \
    onnx numpy onnxsim onnxruntime && \
    pip install --no-cache-dir torch -f https://mirrors.aliyun.com/pytorch-wheels/cpu

COPY --from=build /app/publish .
COPY resources-minimal /home/user/app/resources
COPY docker-entrypoint.sh /home/user/app/docker-entrypoint.sh
RUN chmod +x /home/user/app/docker-entrypoint.sh

EXPOSE 7860
ENV PORT=7860
ENV ASPNETCORE_URLS=http://0.0.0.0:7860

ENTRYPOINT ["/home/user/app/docker-entrypoint.sh"]
