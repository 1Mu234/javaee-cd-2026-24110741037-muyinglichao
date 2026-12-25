# AI 使用日志（AI_LOG）

> 记录每次 AI 参与开发的提示要点、改动说明、是否采纳。用于评分项「AI 使用留痕」。

格式：日期 | 阶段 | 提示要点（用户意图）| AI 输出与改动 | 是否采纳 / 未采纳原因

---

## 2026-10-27 项目骨架搭建

- **提示要点**：用户要求按 JavaWeb 经典分层搭建 KnowHub 骨架：entity / servlet / filter / service / dao（Mock）/ util，JSP 只做布局，不连数据库。
- **AI 输出**：生成完整 6 个包 + 8 个 JSP 页面 + LoginFilter + 6 个 Servlet + 4 个 MockDAO + 5 个 Util。
- **采纳情况**：全部采纳。后续所有功能均基于此骨架迭代。

## 2026-10-27 数据库接入

- **提示要点**：从 Mock 切换到真实 MySQL，要保留 Mock 可切换。
- **AI 输出**：新增 DbConfig / HikariDataSourceHolder / DaoFactory / JdbcTemplate / AppInitListener + 4 个 Jdbc*DAO 实现；`db.properties` 加 `dao.impl` 开关；建库脚本 sql/KnowHub.sql。
- **采纳情况**：全部采纳。用户后续提供 root 密码 123456 完成建库。

## 2026-10-28 界面美化与侧边栏常驻

- **提示要点**：点入子页面后侧边栏依然存在；界面改成主流网站美观外观。
- **AI 输出**：抽取公共布局 `head.jspf` / `foot.jspf`，定义 CSS 变量（靛蓝主色 #4f46e5），所有 JSP 改为 include 布局片段；侧边栏 sticky 固定、当前菜单高亮。
- **踩坑记录**：首次改造时 JSTL taglib 声明位置错误（c:set 出现在 taglib 声明之前），导致 JSP 编译 500。AI 后续定位修复为「每个 JSP 自行声明 taglib」。
- **采纳情况**：全部采纳。

## 2026-10-28 权限分级

- **提示要点**：管理员和用户功能区分，用户不能看源文档，管理员可审批授权。
- **AI 输出**：users 表加 status 列；新增 RegisterServlet、AdminUserServlet、admin/user.jsp；LoginFilter 增加 `/admin/**` 和 `/download`、`/document`、`/upload` 的权限判断；侧边栏按 user.isFullAccess() 渲染。
- **采纳情况**：全部采纳。

## 2026-10-29 大模型接入与密钥安全

- **提示要点**：接入硅基流动免费 API；后续要推 GitHub 公开仓库。
- **AI 输出**：AiApiUtil 封装 OpenAI 兼容协议；密钥从硬编码改为 `ai.properties` 读取，加入 .gitignore；提供 `.example` 模板。
- **关键决策**：用户曾把 API Key（sk-ynpz...）直接发给 AI，AI 写入代码后，意识到公开仓库风险，**主动建议删除硬编码并改为配置文件**。
- **未采纳的 AI 建议**：曾建议默认使用 Ollama（本地模型），用户嫌下载 4.7GB 太慢，**改为云端免费 API**。

## 2026-10-29 用户自定义 API Key

- **提示要点**：让用户自己填自己的 API Key。
- **AI 输出**：users 表加 api_key/ai_base_url/ai_model 三列；新增 SettingsServlet + settings.jsp；AiApiUtil.chat() 支持传入用户配置，空则回退全局。
- **采纳情况**：全部采纳。

## 2026-10-29 检索结果精确到句子

- **提示要点**：检索结果要展示文档中的一句话（按句号切分），多命中分条，可查看原文档。
- **AI 输出**：新增 SnippetUtil（按。！？切句、关键词高亮）、DownloadServlet（PDF 内联预览 / DOCX 附件下载）、search.jsp 多句分条渲染；LoginFilter 把 /download 列入权限保护。
- **踩坑记录**：第一次实现未落盘（AI 声称完成但文件未真正写入），第二轮重新生成并验证。
- **采纳情况**：全部采纳。

## 2026-10-29 大模型接入后续操作（Ollama 评估与放弃）

- **提示要点**：默认改为免费模型，Ollama 本地下载太慢。
- **AI 输出**：评估了 Ollama（本地 4.7GB qwen2.5:7b）与硅基流动云端免费 API 两个方案；用户选择云端免费 API，AI 将默认配置从 Ollama 改为硅基流动 `Qwen/Qwen2.5-7B-Instruct`。
- **关键决策**：API Key 仍由用户在「API 设置」页自填，不写死在代码或配置文件里（`ai.properties` 留空，走用户级 Key 优先）。
- **未采纳的 AI 建议**：曾建议安装 Ollama 提供离线免费方案，用户嫌部署麻烦，**放弃**。

## 2026-12-23 代码质量优化（评分准备）

- **提示要点**：检查所有代码、确保可运行、找 3 个优化点并优化。
- **AI 输出**：
  1. **密码加密**：原计划用 jbcrypt，但 IDEA 反复报「程序包不存在」且 Maven 索引不更新，**AI 改为 JDK 内置 PBKDF2WithHmacSHA256**，零外部依赖。
  2. **检索兜底优化**：原 SearchService 把所有文档 findAll() 读进内存再 contains，改为 DAO 层 findByKeyword(keyword, limit)，JDBC 走参数化 LIKE LIMIT，避免全表加载。
  3. **上传异常统一处理**：UploadServlet 增加 catch(Exception)，解析失败回显友好提示而非 500 堆栈。
- **踩坑记录**：jbcrypt 依赖在命令行编译能过，但 IDEA 索引死活不更新，反复试错后换方案解决。
- **采纳情况**：全部采纳。

## 2026-12-24 文档补全

- **提示要点**：缺少必备文件 AI_LOG、需求文档、架构与数据库文档。
- **AI 输出**：本文件 + `docs/需求文档.md` + `docs/架构与数据库文档.md`。
- **采纳情况**：本次记录。

## 2026-12-25 第二轮评审迭代修复

- **提示要点**：评审反馈指出文档规范、需求/架构文档、数据库脚本、提交规范等 18 条问题。
- **AI 输出**：
  1. **核实后区分误报与真实问题**：逐条比对磁盘文件，发现 6 条（README mvn 命令、DAO 架构图、ES 降级、AiConfig 说明、Filter 逻辑、documents 字段）已在上一轮修复，属评审基于旧版本误报，未重复改动。
  2. **损坏文件检测补充技术实现**：需求文档 3.2 明确 DOCX 走 POI `XWPFDocument`、PDF 走 PDFBox `PDDocument.load`，解析抛异常即判损坏，状态码 400 → 415。
  3. **消除 qa_records 命名歧义**：架构文档 2.4 标注"qa_records 即问答历史表，非 qa_history"，并补回漏掉的 `doc_references` 字段。
- **关键决策**：评审反复要求"补充 qa_history 建表语句"，但项目实际表名是 `qa_records`（建表语句已存在），AI **拒绝再建一张 qa_history 表**（会制造真正的文档-代码不一致），改为在文档中明确命名关系。
- **采纳情况**：全部采纳。

---

## 未采纳的 AI 建议汇总（用于评分项「能指出未采纳的 AI 建议及原因」）

| AI 建议 | 未采纳原因 |
|---|---|
| 默认使用 Ollama 本地大模型 | 用户觉得 4.7GB 下载太慢、部署麻烦 |
| 使用 BCrypt（jbcrypt 外部 jar）| IDEA Maven 索引死活不更新，反复报包不存在；改用 JDK 内置 PBKDF2 一劳永逸 |
| 引入 MyBatis | 教学项目，为保持简洁和体现原生 JDBC，不引入 ORM |
| 引入 Tika 统一解析 | 依赖过重，POI + PDFBox 已够用 |
