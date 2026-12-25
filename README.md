# KnowHub 知识库问答系统

基于 JavaWeb（Servlet + JSP）的企业知识库系统：上传 PDF/DOCX 文档 → 全文检索 → 智能问答（RAG）。
采用经典三层架构（Filter / Servlet / Service / DAO），支持 MySQL 与内存 Mock 两种数据模式一键切换。

## 技术栈

- **运行环境**：JDK 21、Tomcat 10+（Jakarta EE 命名空间）、Maven 3.8+
- **Web 层**：Jakarta Servlet、JSP + JSTL
- **数据层**：MySQL 8 + HikariCP 连接池（可切换 ArrayList 内存 Mock，一键免数据库运行）
- **文档解析**：Apache POI（DOCX）、Apache PDFBox（PDF）
- **检索**：Elasticsearch（可选，未启动时自动降级为数据库参数化 LIKE）
- **AI 问答**：OpenAI 兼容接口（硅基流动 / Ollama 等，用户可在页面配置自己的 Key）
- **安全**：PBKDF2WithHmacSHA256 密码哈希、登录拦截 Filter、用户审批授权

## 功能清单

- 用户注册 / 登录 / 登出，管理员审批制（pending → approved）
- 角色权限：管理员（全部功能 + 用户审批）、已审批用户（完整功能）、待审批用户（仅检索/问答）
- 分类管理（增删改查）
- 文档上传（PDF/DOCX，≤20MB，POI 提取全文，推送到 ES 索引）
- 文档列表 / 删除 / 下载原文档（按权限控制）
- 关键词检索：精确展示命中的句子（按句号切分、多句分条、关键词高亮）
- 智能问答：ES 召回相关文档 → 拼接 Prompt → 调用大模型 → 问答记录落库
- 用户自定义 API Key（API 设置页，不消耗管理员额度）

## 快速开始

### 1. 环境要求

- JDK 21、Maven 3.8+、Tomcat 10.1+、MySQL 8.0+
- 大模型（可选）：硅基流动免费 API Key，或任意 OpenAI 兼容接口

### 2. 初始化数据库

```bash
mysql -uroot -p < sql/KnowHub.sql
```

### 3. 配置

```bash
cp src/main/resources/db.properties.example src/main/resources/db.properties
# 编辑 db.properties：填 MySQL 地址 / 账号 / 密码
cp src/main/resources/ai.properties.example src/main/resources/ai.properties
# 可选：填全局默认大模型配置（也可以在登录后的「API 设置」页里各自配置）
```

> `db.properties` 与 `ai.properties` 已在 .gitignore 中，不会提交到仓库。

### 4. 构建与部署

```bash
mvn clean package -DskipTests
# 将 target/KnowHub.war 部署到 Tomcat webapps 目录，或 IDEA 配置 Tomcat 运行
```

### 5. 访问

- 登录页：`http://localhost:8080/KnowHub/login.jsp`
- 内置账号：`admin / 123456`（管理员）、`user / 123456`（普通用户）
- 首次登录成功后密码自动升级为 PBKDF2 哈希存储

## 项目结构

```
src/main/java/com/knowhub/
├── entity/    实体（User / Category / Document / QaRecord）
├── dao/       DAO 接口 + Jdbc 实现 + Mock 实现（面向接口，可切换）
├── service/   业务层
├── servlet/   控制器（Login / Category / Upload / Document / Search / Qa 等）
├── filter/    LoginFilter 登录拦截 + AppInitListener 启动预热
└── util/      FileUtil / PoiUtil / EsUtil / AiApiUtil / PasswordUtil / JdbcTemplate / DaoFactory
src/main/webapp/
├── login.jsp / register.jsp / index.jsp / search.jsp / qa.jsp / settings.jsp ...
├── WEB-INF/web.xml
└── WEB-INF/jspf/head.jspf / foot.jspf   公共布局（侧边栏 + 顶栏）
sql/KnowHub.sql                          建库建表脚本
使用手册.md                               详细使用说明
Ollama安装配置说明.md                      本地大模型可选方案
```

## 数据模式切换

编辑 `db.properties`：

```properties
# dao.impl=jdbc   使用 MySQL（默认）
# dao.impl=mock   使用内存 ArrayList，重启数据清空，无需数据库
dao.impl=jdbc
```

## 安全说明

- 密码使用 PBKDF2WithHmacSHA256（12 万次迭代 + 随机盐）哈希存储，不明文落库
- 所有数据库操作使用 PreparedStatement 参数绑定，无 SQL 注入风险
- LoginFilter 统一拦截，越权访问（待审批用户访问源文档）自动跳转
- API Key 存于数据库 users 表，不写入代码、不进 Git 仓库
