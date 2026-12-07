FROM python:3.13-slim

WORKDIR /app

# 源码打包在 source.zip 里：GitHub 网页上传无法可靠保留子目录结构，
# 用单个 zip 绕过该限制，容器内解压即可还原 music_mcp/sources/ 层级
COPY source.zip .
RUN python3 -c "import zipfile; zipfile.ZipFile('source.zip').extractall('.')" \
 && rm source.zip \
 && pip install --no-cache-dir -r requirements.txt \
 && printf '{\n  "mcpServers": {\n    "xiaozhi-music": {\n      "type": "stdio",\n      "command": "python3",\n      "args": ["-m", "music_mcp"]\n    }\n  }\n}\n' > /app/mcp_config.json

# MCP_ENDPOINT 在 Railway 后台以环境变量注入（不写进镜像，保护 token）
# MUSIC_SOURCES / LOG_LEVEL 等由 stdio 子进程继承环境变量生效

CMD ["python3", "-u", "bridge.py"]
