# 在 NAS 上安装「发给自己」

「发给自己」把消息和附件保存在你的 NAS 上。**一台 NAS 安装一次，手机和电脑共用一个收件箱**。先在家里的网络上试通，再按需设置外网访问。

| 你现在的情况 | 从这里开始 |
| --- | --- |
| 已经有服务地址和口令，想多连一台设备 | [打开收件箱](#打开收件箱) |
| 第一次安装，NAS 有 Docker 项目或 Compose 功能 | [用图形界面安装](#用图形界面安装) |
| 绿联 NAS 的应用中心里已有「发给自己」 | [使用绿联应用](#使用绿联应用) |
| 使用 Linux 终端，或已下载 NAS 运维包 | [用命令行安装](#用命令行安装) |
| 已有消息，想升级、换 NAS 或重新安装 | 先[备份与恢复](#备份与恢复)，再看[升级与迁移](#升级与迁移) |

## 用图形界面安装

准备一台能从 GitHub 容器仓库拉取镜像的 NAS，打开 Docker 套件。下面以绿联的「Docker → 项目 → 创建」为例，其他 NAS 选择新建 Compose 项目即可。全程可以在浏览器里完成。

1. **建一个文件夹。** 在 NAS 文件管理器里新建专用的空文件夹，例如 `sendtomyself/data`。在 Docker 的目录选择器中选中它，记下完整路径，例如 `/volume1/docker/sendtomyself/data`。以你的 NAS 实际显示为准，确认容器可以读写。
2. **新建项目。** 项目名可填 `sendtomyself`。打开 [Compose 模板](../deploy/docker-compose.yml)，点击代码框右上角的复制按钮，把全文粘贴到项目编辑器。首次安装只需改下面两项。

   | 在模板里找 | 填什么 |
   | --- | --- |
   | `AUTH_PASSWORD` | 自己设置的强口令，保留引号。口令里的每个 `$` 在模板中写成 `$$`，登录时仍输入一个 `$`。 |
   | `source` | 第一步记下的绝对路径。保留下一行的 `target: /data`，这是应用在容器里看到的位置。 |

3. **点击部署。** 首次拉取镜像可能需要几分钟。等项目里的 `app` 显示运行中，就可以[打开收件箱](#打开收件箱)了。若提示端口被占用，把 `"8787:8787"` 改为 `"18787:8787"` 等可用端口组合，只改冒号左边的数字。

## 打开收件箱

1. 手机连上与 NAS 相同的局域网。假设 NAS 的地址是 `192.168.1.20`，在浏览器打开 `http://192.168.1.20:8787`。把示例 IP 换成你打开 NAS 管理页时使用的局域网 IP，端口用模板左边的数字。**绿联应用中心安装的版本使用 `18787`。**
2. 输入安装时设置的应用口令，刷新一次，确认仍能看到收件箱。发一句「你好」，再发一张图片或一个 PDF。
3. 在电脑浏览器打开同一个完整地址，输入同一口令。能看到消息并打开或下载原件，就已经装好了。手机和电脑都可以直接用浏览器，也可以在[桌面客户端](../apps/desktop/README.md)或[鸿蒙客户端](HARMONY_SHELL.md)填入这个地址。

局域网 HTTP 不加密，适合在可信的家庭网络中试用。出门也要用，请看[远程访问](#远程访问)。遇到问题先看[常见问题](#常见问题)。

## 使用绿联应用

如果应用中心提供「发给自己」，安装时选择独立、已存在且可读写的空数据目录，设置 12–128 位登录口令。安装后点击应用图标，或在局域网打开 `http://NAS_IP:18787`，按[打开收件箱](#打开收件箱)验证。端口冲突时先释放该端口，应用图标依赖它。

用 Docker 项目安装的用户继续管理原项目即可。已有数据想换安装方式，请看[从 Compose 迁移与回退](UGREEN.md#从通用-compose-迁移与回退)。卸载前先停服并备份，外部目录是否保留尚未在真机确认。

## 用命令行安装

已下载 [NAS 运维包](https://github.com/Starfie1d1272/send-to-myself/releases/latest)？按[包内说明](../deploy/README-NAS.md)先核验压缩包、文件清单和版本，使用包里锁定版本的模板。直接使用[基础模板](../deploy/docker-compose.yml)时，将它保存为项目目录下的 `docker-compose.yml`。两种方式都先按[上面的说明](#用图形界面安装)创建目录并填写口令和绝对路径。

在文件所在目录运行以下命令。第一条检查配置，成功后再执行第二条。

```bash
docker compose -p sendtomyself -f docker-compose.yml config --quiet
docker compose -p sendtomyself -f docker-compose.yml up -d
```

接着[打开收件箱](#打开收件箱)。记下项目名、文件位置和数据路径，升级和备份时要用到。

## 常见问题

| 遇到什么 | 可以怎么做 |
| --- | --- |
| 部署时提示路径不存在 | 用 NAS 的目录选择器核对 `source`。模板要求目录事先存在，避免路径写错后自动建出空目录。 |
| 浏览器打不开 | 看 `app` 是否运行，检查启动日志、NAS 地址和端口。手机先连家里的 Wi-Fi。 |
| 输入正确口令后刷新又要登录 | 核对访问地址和[对应安装方式的 Cookie 设置](#切换地址后怎么确认)。 |
| 多次输错后暂时无法登录 | 等待限制解除，再检查口令中的 `$`。失败次数按实际连接地址计算，反向代理后的设备可能共享限制。 |
| 换设备后消息要刷新才出现 | 刷新确认内容已保存，使用反向代理时检查[实时连接设置](#nginx-与-sse)。 |
| 更改配置后收件箱空了 | 暂停写入并停止错误项目，保留两个目录。按[升级与迁移](#升级与迁移)找回原来的 `/data` 映射。 |
| 离开家里就打不开 | 局域网地址只在相应网络可达。先配置[远程访问](#远程访问)，再用手机流量测试。 |

## 备份与恢复

### 在 NAS 界面备份

以下以项目 `sendtomyself` 为例；在 NAS 实际的 Docker 项目、容器和文件管理界面操作，界面名称因设备而异。此流程尚待 NAS 真机核对。

1. 在 app 容器详情确认 `/data` 对应的宿主绝对目录，记录原项目名、实际运行的核心镜像版本及 digest、数据路径和访问地址。若使用 `latest`，另记对应的具体版本，不能仅记录可变标签。
2. 导出或保存 Compose 配置及使用的环境文件；Caddy 用户另存叠加配置、Caddyfile 和证书配置。配置可能包含登录口令，与数据同样妥善保管，不要公开。
3. 停止 **app** 并确认已停止；Caddy 可以继续运行。在文件管理中复制**完整 data 目录**到另一备份目录，等待复制完成。保留存在的 `app.db`、`app.db-wal`、`app.db-shm`、`uploads` 和其他内容，不挑选文件或删除 WAL。
4. 重新启动 app，打开页面查看已有内容；将版本、路径记录和配置与备份一起保存。同一磁盘上的副本有助于误操作恢复，但不能替代磁盘损坏后的异机备份。

### 恢复和回退

1. 使用备份记录的相同核心固定版本准备目标项目，保持 app 停止。新 NAS 可先创建项目、容器和 data 目录，但不要开始写入。
2. 保存当前配置，将当前 data 重命名为 `data.before-restore-日期时间`。将备份的完整 data 复制到原路径，不要与旧目录合并。
3. 确认 `/data` 映射仍指向原绝对路径，在项目里重新部署或重建 app，不删除宿主目录。登录后查看旧文字、图片和 PDF，发送新内容并在第二台设备确认。
4. 失败时停止 app，另存本次恢复目录，将 `data.before-restore-...` 放回原路径，恢复原配置和镜像并重新部署。两个候选目录都保留至确认完成。

文件管理器复制的目录和[脚本生成的快照包](#用脚本备份与恢复)格式不同，不能把图形界面副本当脚本包，也不能将只有 `app.db` 的目录当完整备份。完整数据库必须保留，`export.json` 不是完整恢复格式。新核心源码中，已进入永久删除的内容不可恢复；恢复后即使保留期设为 0，程序仍继续已开始的清理。普通回收站条目按备份内起点和当前配置计算，数据库包含防止旧离线重试复活的删除回执。1.0.2 不具有这些后续清理行为；无论版本均须保留完整数据库。

## 升级与迁移

本指南的基础模板使用正式核心镜像 `ghcr.io/starfie1d1272/send-to-myself:latest`。正式版本发布时该标签会自动移动；实际版本和升级说明请查看[最新正式版](https://github.com/Starfie1d1272/send-to-myself/releases/latest)。固定版本时使用具体的正式版标签。回退时请同时恢复升级前的完整备份，旧版本可能无法读取升级后的数据库。候选版本请使用对应预发布页中的固定镜像和 NAS 运维包。

保留原项目和数据路径，不移动或删除用户数据：

1. 在 Docker 界面查看现有 app 的 `/data` 映射，记录真实宿主路径、原项目名及镜像版本。停止服务后保存整个数据目录的副本，并导出原 Compose 配置；备份说明见[备份与恢复](#备份与恢复)。
2. 在**原项目**使用[基础模板](../deploy/docker-compose.yml)，将原相对 source 改成指向原目录的绝对 source；保留现有口令、端口与自定义限制。修改镜像版本前先确认目标版本及备份可恢复。
3. 在 NAS 的原项目界面选择拉取目标镜像，再重新创建 app 容器；各 NAS 的按钮名称可能不同。`latest` 标签本身不会自动更新已运行容器；仅重启也不保证拉取新镜像。也可选用命令行：若按本文命令行方式安装，在原项目目录执行 `docker compose -p sendtomyself -f docker-compose.yml pull app`，再执行 `docker compose -p sendtomyself -f docker-compose.yml up -d --force-recreate app`。如使用自定义项目名或多个 Compose 文件，两个命令均须带上原项目名及相同配置文件。只移除旧容器对象，不删除数据，也不要执行 `down -v`。
4. 重启后检查已有消息和附件，再从另一设备发送新内容。若失败，停止并检查原配置和目录，保留备份。
5. 若已经误建第二个空目录，停止错误项目，依据原容器卷映射找回原目录；保留所有候选目录，不自动合并两个数据库。

## 远程访问

先在家里确认能登录并收发图片。出门用哪种地址，取决于你用什么设备、能否安装组网软件。

| 想怎么用 | 推荐路线 | 在外面打开什么 |
| --- | --- | --- |
| 只给自己的设备用，能安装组网软件 | [私有组网](#私有组网) | 组网内的 HTTPS 地址 |
| 已经能远程登录 NAS，偶尔用浏览器查看 | [NAS 自带入口](#nas-自带入口) | NAS 桌面里的应用图标（如有） |
| 希望直接填一个网址，不安装组网软件 | [独立域名和反向代理](#独立域名和反向代理) | 例如 `https://inbox.example.com` |

**桌面和鸿蒙客户端**都接受 HTTP 和 HTTPS 根地址。远程连接推荐明确写上 `https://`，有自定义端口也一起填。地址应直接打开「发给自己」，HTTPS 证书须受设备信任。去掉 `/guide`、`/api` 等路径。若先跳到 NAS 或第三方登录页，请用浏览器，或为客户端准备直达服务的地址。

### 私有组网

优先推荐个人使用。以 [Tailscale Serve](https://tailscale.com/docs/reference/examples/serve) 为例，家里无需公网 IP。先确认 NAS 和随身设备都有适用的组网客户端，尤其要核对具体 HarmonyOS 版本。

1. 在 NAS 和随身设备上[安装 Tailscale](https://tailscale.com/download)，加入同一私有网络（tailnet），确认访问规则允许两台设备通信。
2. 在 NAS 上确认 `http://127.0.0.1:8787` 可以访问应用。以下示例假设 Tailscale 直接运行在 NAS 主机上，且 Serve 尚未占用该 HTTPS 入口。若用容器运行 Tailscale，容器内的本机地址通常指向容器自己，请参考[容器组网示例](https://tailscale.com/docs/solutions/host-private-server-docker)。
3. 在 NAS 终端先运行第一条命令查看现有配置，确认没有冲突再运行第二条。把 `8787` 换成实际宿主端口，绿联应用中心版用 `18787`。如果首次运行只显示授权链接，请按提示启用 HTTPS 和 Serve，再运行第二条命令。复制输出的完整 `https://…ts.net` 地址。

   ```bash
   tailscale serve status
   tailscale serve --bg 8787
   ```

4. 在随身设备保持 Tailscale 连接，打开刚才的地址。Serve 只向组内获准设备提供访问。Funnel 会向公网开放，自用无需开启。检查 NAS 原有的端口转发和访问权限，Serve 不会替你关闭其他入口。

也可以按 [EasyTier 快速组网](https://www.easytier.cn/guide/network/quick-networking.html)连接设备。用浏览器访问 `http://组网IP:宿主端口` 前，确认组网链路已加密且仅可信设备可访问。隧道只保护它覆盖的那段连接，HTTP 本身仍是明文，浏览器也不会通过普通 HTTP 发送标记为 Secure 的会话 Cookie。

### NAS 自带入口

以绿联为例，按[官方说明](https://ai.ugreen.com/blogs/how-to/ugreen-nas-remote-access)在「控制面板 → 设备连接 → 远程访问」启用 UGREENlink（UGLink），用浏览器远程登录 NAS 桌面。如果能看到「发给自己」图标，打开后试一次登录、刷新、实时收消息和附件下载。不同系统版本和安装方式的应用代理能力有差异，此入口尚未完成真机验证。若只有 NAS 管理页、跳回内网 IP 或需要反复登录，改用私有组网或独立域名。

### 独立域名和反向代理

1. 准备一个专用域名，例如 `inbox.example.com`。有公网入口时把域名解析到入口，在 NAS 反向代理中为它配置有效的 HTTPS 证书，外部请求只转给代理。保留应用强口令，避免把应用的 HTTP 端口或 NAS 管理页面直接暴露到公网。
2. 在代理里新建规则。来源填 `https://inbox.example.com`（443），目标填 `http://127.0.0.1:8787`（代理与应用同一主机时）。分开运行时改用代理可达的 NAS 私网地址和实际端口。转发整个站点，包括 `/api`。没有内置代理时，按下方 [Caddy](#caddy-叠加配置) 或 [Nginx](#nginx-与-sse) 示例配置。
3. **家里没有公网 IP**，可以用[命名 Cloudflare Tunnel](https://developers.cloudflare.com/tunnel/)把域名指向上述目标，或让 NAS 与云服务器（VPS）私有组网，在 VPS 上配置 HTTPS 反代，目标填 NAS 的组网地址和端口。发布公网域名后，外部访客也能到达登录入口。

使用 Cloudflare 代理时，Free 和 Pro 的[单次请求上限](https://developers.cloudflare.com/support/troubleshooting/http-status-codes/4xx-client-error/error-413/)通常为 100 MB，站点还可调低。应用默认一批附件最多 100 MiB，另有表单开销，遇到 413 请分批发送。实时更新依赖 `/api/realtime` 的 SSE 长连接，代理应保留 [`text/event-stream` 响应头](https://developers.cloudflare.com/cloudflare-one/troubleshooting/tunnel/)并关闭缓冲与缓存。[临时 Quick Tunnel](https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/) 不支持 SSE。

### 切换地址后怎么确认

- **自己建的 Compose 项目**：先确认 HTTPS 可达，统一改用 HTTPS 时将原项目的 `app.environment.SECURE_COOKIE` 设为 `"true"` 并重新部署。继续用可信私网 HTTP 的项目保持 `"false"`。该开关只控制会话 Cookie，证书和加密由 HTTPS 入口提供。
- **绿联应用中心版**：当前安装包固定为 `"false"`，安装界面只提供数据目录和口令。外层 HTTPS 仍可加密连接，但应用不会因此自动设置 Secure 标记。请保留安装包原配置，优先限制私网访问。
- **用手机流量验证**：关闭 Wi-Fi，组网用户保持组网连接。登录后刷新一次，电脑发一条消息，看手机能否自动收到，再上传、下载一份常用大小的文件。只有刷新才看到消息时，检查每一层代理的 SSE 缓冲与超时。

### Caddy 叠加配置

需要域名解析到主机且外部 80/443 端口可达；Caddy 的证书服务不提供内网穿透。保留原项目名、基础文件和数据目录，将 [Caddyfile](../deploy/Caddyfile) 保存为**基础 Compose 文件所在项目目录**的 `Caddyfile` 并替换域名，再把 [叠加文件](../deploy/docker-compose.caddy.yml) 保存为同目录 `compose.caddy.yml`。其中 `./Caddyfile`、`./caddy-data` 和 `./caddy-config` 均相对于基础文件所在项目目录解析；保留证书和配置目录。

叠加文件不能单独运行。假设原项目名为 `sendtomyself`，基础文件为 `/实际项目目录/compose.yml`：

```bash
docker compose -p sendtomyself -f /实际项目目录/compose.yml -f /实际项目目录/compose.caddy.yml up -d
```

已有项目请将 `-p` 的名称替换为原项目名。仅支持一份 YAML 的图形界面，在原项目的 `services` 下合入叠加文件中的 **`caddy` service 整段**，并将原 `app.environment.SECURE_COOKIE` 改为 `"true"`；不要新建项目或复制第二个 app。Caddy 经同一 Compose 网络访问 `app:8787`。

确认 HTTPS 地址及原有记录、附件可用后，可在基础文件的 `app.ports` 把 `"8787:8787"` 改为 `"127.0.0.1:8787:8787"`（已改宿主端口则保留该端口），再重新部署同一项目。Caddy 仍访问 `app:8787`。

### Nginx 与 SSE

已有 Nginx 时，配置证书并代理到 app 的实际宿主端口。当前模板的 `MAX_UPLOAD_BYTES` 为 `52428800`，单文件 50 MiB、整批 100 MiB，旧版本以发布说明为准；应用允许请求体在附件预算之外最多 1 MiB 的 multipart 开销。示例的 101 MiB 代理请求体上限与该默认设置匹配，不改变应用的附件预算；调整 `MAX_UPLOAD_BYTES` 时，相应调整代理上限至至少两倍单文件上限再加 1 MiB。其他代理层也需匹配。保留实时路径的关闭缓冲设置：

```nginx
server {
    listen 443 ssl;
    server_name 你的域名;
    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;
    client_max_body_size 101m;
    location / {
        proxy_pass http://127.0.0.1:8787;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
    location /api/realtime {
        proxy_pass http://127.0.0.1:8787;
        proxy_buffering off;
        proxy_cache off;
        proxy_read_timeout 1h;
    }
}
```

如 NAS 反代界面不能关闭 SSE 缓冲，请查阅其配置方式或使用 Caddy；刷新可用于确认内容是否已保存。

## 用脚本备份与恢复

需要 Bash、Docker Compose 和 tar，以及包含备份工具的现有 app 镜像；主机无需 Node、pnpm、SQLite 或 jq。取得本仓库的 `scripts/backup.sh`、`scripts/restore.sh` 和 `scripts/lib/deployment.sh`。必须传入实际原项目名、按部署顺序传入所有 Compose 文件；配置使用变量插值时显式传 `--env-file`。不传时脚本使用空环境文件，不读取当前目录 `.env`。路径可含空格。仅支持一个 app 和单一宿主 bind `/data`，不支持命名卷或拆分数据库及附件路径。

基础部署（将示例项目名替换为实际原项目名）：

```bash
scripts/backup.sh --file /实际项目目录/compose.yml --project-name sendtomyself --output /备份目录
scripts/restore.sh --file /实际项目目录/compose.yml --project-name sendtomyself --backup /备份目录/快照目录 --dry-run
scripts/restore.sh --file /实际项目目录/compose.yml --project-name sendtomyself --backup /备份目录/快照目录
```

Caddy 部署使用相同项目名和文件顺序：

```bash
scripts/backup.sh --file /实际项目目录/compose.yml --file /实际项目目录/compose.caddy.yml --project-name sendtomyself --output /备份目录
scripts/restore.sh --file /实际项目目录/compose.yml --file /实际项目目录/compose.caddy.yml --project-name sendtomyself --backup /备份目录/快照目录 --dry-run
```

备份短暂停止原运行的 app，快照数据库并校验附件，然后归档；停止状态保持停止。快照包含数据库、附件归档、manifest、JSON 和 `deployment/` 配置副本及 `deployment.json`。另行保存 Caddyfile 和其他外部配置。配置副本是调用时版本，可能已经改为尚未部署的新版本；元数据中的实际容器镜像才是备份时版本。恢复时先按该版本调整目标配置，完成验证后再升级。历史无 manifest 的快照仍可校验数据库和附件存在及大小，但无法证明文件哈希。

恢复先在实际 data 的父目录解包并校验，`--dry-run` 不停服务或更改 data。正式恢复保留 `data.before-restore-*`，运行中的 app 重建并检查健康；原先停止时仍停止，下次启动前须按原项目重建 app。若启动失败，保留新旧两个目录，按[恢复和回退](#恢复和回退)步骤恢复原目录、配置与镜像。成功后仍需登录、查看和下载旧附件，并从另一设备发送新内容。异常中断留下维护锁时，确认没有维护任务后再手动删除提示的锁目录。

## 回收站保留期（视核心版本而定）

以下行为属于 1.0.2 之后的核心版本；1.0.2 虽读取 `TRASH_RETENTION_DAYS`，但没有该自动清理流程。具体请以运行版本及其发布说明为准。

`TRASH_RETENTION_DAYS` 默认 30 天，按 24 小时计算；0 关闭新的自动到期选取，非法值也关闭并记录警告。更改后重启生效。首次启用及从 0 重新启用时，尚未开始清理的旧回收站内容获得完整保留期；正数变更按已保存起点和新天数重新计算。服务启动后及此后每小时扫描，单条失败保留标记以供重试。已开始清理的内容不可恢复，即使设置为 0 也会继续。


## 预发布与升级核对

如需试用预发布（RC）版本，请从对应 [GitHub Releases](https://github.com/Starfie1d1272/send-to-myself/releases) 页面下载 NAS 运维 ZIP，核验 `SHA256SUMS` 与 `VERSION.json` 后使用独立数据目录试运行，勿直接替换生产 `latest` 模板；升级已有实例前先按上文步骤备份并在隔离路径验证恢复。

## 源码开发

根目录 `docker-compose.yml` 用于源码本机构建，默认仅监听 `127.0.0.1:8787`，要求前置 HTTPS 反向代理。复制 `.env.example` 为 `.env` 并设置口令；本机 HTTP 直连时设 `SECURE_COOKIE=false`。它不是普通 NAS 镜像安装入口。
