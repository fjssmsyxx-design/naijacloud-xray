# Naijacloud 部署镜像（未实测）：Node.js 前置层 + Xray，VLESS+WS+TLS。
# Naijacloud 从 GitHub 仓库构建：典型 Node 服务是 npm run build + npm start；
# 若控制台提供 Dockerfile 构建选项，也可用此 Dockerfile（两者等价）。
# 构建时用 download-xray.js（纯 Node 内置 https）从 Release 附件下载
# xray 二进制并打进镜像（仓库里不放二进制，避开 GitHub 网页上传 25MB 上限）；
# 运行期只读环境变量 UUID / WSPATH / PORT。
# 平台在边缘终结 TLS（Cloudflare 在前），容器内只需明文 HTTP/WS：
# server.js 监听 $PORT（平台注入，默认 3000），/ 回 200（覆盖健康检查），
# $WSPATH 的 WS Upgrade 透传给本机 Xray。
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json download-xray.js ./
RUN node download-xray.js
COPY server.js config.json.template ./
EXPOSE 3000
CMD ["node", "server.js"]
