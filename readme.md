# CM BMS 业务管理系统 · 历史代码归档（总览）

> 本文件是 `C:\Code\01.01.CM_BMS\` 的**整体中文说明**。
> 归档对象为 **1995–2003 年 China Motion（润迅）传呼 / GSM 营业支撑系统**的完整遗留资产，以检索、取证与架构还原为目的，**不用于部署**。
> 全部说明、表头与列表均为中文；各子目录内部另附独立中文 `readme.md`。

---

## 1. 项目简介

CM BMS 是一套分层遗留营业支撑系统，主体为**寻呼（Pager）BMS**，1999 年后叠加了 **GSM / MVNO** 业务。其最核心的集成范式是：**用 Oracle 数据库表 `POSTDATA` 充当消息队列**——前台写入营业指令，Unix 后台进程轮询取出，通过 RS232 / TCP 投递到 Stratus 寻呼交换机，再把应答码回写数据库，前台自旋等待结果。

- **前台**：Windows 端 PowerBuilder 6 营业程序（三套并存：寻呼全量版、GSM 重构版、MVNO 分支版）。
- **数据库**：Oracle 7 / 7.3，SQL*Net TNS。
- **后台**：Digital Unix / Alpha 上的 Pro\*C 2.0 / ANSI C 守护进程、批处理与 ONC RPC 服务。
- **安全处理**：文本中的明文口令、内网地址、手机号、银行账号与客户姓名已脱敏替换为占位符，详见 `SECURITY.md`。

主链路（详见 `System Architecture Diagram.md`）：

```text
PB 前台 → POST_TRAN → POSTDATA → Pro*C 后台 → 串口/TCP → Stratus → 回写 RESPCODE → 前台自旋等待
```

---

## 2. 归档统计

| 指标 | 数值 |
|---|---:|
| 顶层子目录 | 8 个 |
| 目录总数（含各级子目录） | 278 个 |
| 文件总数 | 2,285 个 |
| 归档总体积 | 409.6 MB |
| 零字节文件 | 0 个 |
| 空目录 | 0 个 |

各顶层目录概览（文件数 / 体积为当前实际值）：

| 目录 | 涉及系统 | 功能描述 | 文件数 | 体积 | 建立时间 | 建立者 | 主要修改者 |
|---|---|---|---:|---:|---|---|---|
| `Sql Script/` | Oracle 7 BMS、短信平台、计费 | 全量 SQL 脚本归档：存储过程、建表基线、投递事务、计费结算、报表、接口、测试脚本；按注释分 10 类，含编目 `catalog.csv` 与归档清单 | 965 | 16.4 MB | 1995–2003 | China Motion 开发团队 | conychen 等 |
| `PowerBuilder Frontend‍/` | PB6 营业前台 | 三套 PowerBuilder 6 前台（sales / gsm / mnvo）：PBL/PBD 库、可执行文件、图片、配置与运行资源 | 707 | 292.5 MB | 1996–2003 | China Motion 开发团队 | 未逐一记录 |
| `Function Demonstration Image‍/` | 营业前台（演示） | 功能演示截图归档：按业务分 9 类界面图（客户、计费、仓库、寻呼、登录、配置、报表、短信、工具），含编目 | 112 | 59.3 MB | 1996–2003 | China Motion 测试/文档团队 | 未记录 |
| `Backend Unix executable‍/` | Unix 后台 / Stratus | 后台代码与编译产物：C/Pro\*C 源码、`.o` 目标文件、配置、日志、构建脚本；按 8 类编目，其他类另存 | 224 | 22.3 MB | 1995–2003 | China Motion 开发团队 | 未逐一记录 |
| `PowerBuilder Runtime Library/` | PB6 运行库 | PowerBuilder 6 运行支撑：44 个 DLL、INI 配置 | 48 | 15.9 MB | 1996–2001 | Sybase / China Motion | 未记录 |
| `Backend Unix Process C/` | Unix 后台进程 | C / C++ / Pro\*C 后台进程源码：按注释分 9 类（数据库访问、投递、短信平台、银行交易、RPC、队列、批处理、测试、工具），含编目 | 159 | 1.5 MB | 1995–2003 | China Motion 开发团队 | 未逐一记录 |
| `Docs/` | 全系统文档 | 设计与接口文档：BMS 接口规范、培训手册、功能清单、数据库设计说明书及分册、原始注释稿 | 18 | 1.8 MB | 1997–2003 | China Motion 文档/开发团队 | 未记录 |
| `‍Configuration and Deployment‍/` | 部署与运维 | 配置与部署：INI 配置、BAT 批处理、Makefile/编译脚本、部署说明 | 47 | 39.9 KB | 1997–2003 | China Motion 运维团队 | 未记录 |

> 说明：目录名中可能含不可见的零宽字符（源于原始归档），引用路径时请以实际目录名为准；上表已省略该字符显示。

---

## 3. 根目录文件清单

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| `COPYRIGHT` | 全系统 | 版权声明：China Motion IT Ltd. 1992–2004 版权所有。 | 2004 | China Motion IT Ltd. | — | 2026-12-05 |
| `LICENSE` | 全系统 | 归档许可说明：声明本仓库为 BMS 只读历史归档，用于检索与取证，非部署用途。 | 2004 | China Motion IT Ltd. | 归档整理者 | 2026-12-07 |
| `SECURITY.md` | 全系统 | 安全与凭据风险说明：记录脱敏规则（口令、内网地址、手机号、账号、客户姓名占位符）与已知风险。 | 2026-12-08 | 归档整理者 | 归档整理者 | 2026-12-08 |
| `System Architecture Diagram.md` | 全系统 | 系统架构说明：含总体分层架构、POSTDATA 调用链 Mermaid 图、队列契约、指令码、部署视图、技术框架、版本基线与风险技术债。 | 2026-12-07 | 归档整理者 | 归档整理者 | 2026-12-07 |
| `readme.md` | 全系统 | 本文件：全项目整体中文说明，汇总目录、文件功能与元数据。 | 2026-12-08 | 归档整理者 | 归档整理者 | 2026-12-10 |

---

## 4. 子系统详解

### 4.1 Sql Script（SQL 脚本归档）

- **编目**：`catalog.csv`（665 条有效 SQL）、`catalog.md`（分类汇总）、`duplicate_report` 相关清单。
- **分类（英文目录名，共 10 类）**：

| 分类目录 | 文件数 | 业务含义 |
|---|---:|---|
| `sms_messaging/` | 161 | 短信平台：短信发送、模板、群发、回执 |
| `customer_numbers/` | 117 | 客户与号码：开户、资料、选号、放号 |
| `billing_settlement/` | 94 | 计费结算：话单、费用、代扣、对账 |
| `paging_delivery/` | 92 | 寻呼投递：`post_tran` 队列契约、报文拼装、稽核 |
| `testing_temp/` | 66 | 测试与临时脚本 |
| `batch_scheduler/` | 42 | 批处理与定时作业 |
| `interface_rpc/` | 39 | 接口与 RPC：银行、GMCC、VMS |
| `reporting_analytics/` | 33 | 报表与统计分析（含 CDR 查询） |
| `ddl_baseline/` | 15 | DDL 基线：建表、索引、视图 |
| `utilities/` | 6 | 工具与通用脚本 |

- 非 SQL 文件已独立存放；重复副本已归档；文件名全部小写；每个目录附中文 `readme.md`。

### 4.2 Backend Unix Process C（后台 C 进程源码）

- **编目**：`catalog.csv`（115 条）。
- **分类（9 类）**：`database_access/` 37、`paging_delivery/` 27、`message_platform/` 24、`bank_transaction/` 13、`rpc_interfaces/` 8、`queue_processing/` 3、`batch_scheduling/` 1、`test_demo/` 1、`utilities/` 1。
- `other_files/`（非代码文件）已按用户确认删除；重复副本已清理；每目录附中文 `readme.md`。

### 4.3 Backend Unix executable（后台代码与可执行文件）

- **编目**：`catalog.csv`（82 条）。
- **分类（8 类）**：`database_access/` 23、`bank_transaction/` 14、`build_scripts/` 13、`paging_delivery/` 11、`message_platform/` 9、`rpc_interfaces/` 7、`utilities/` 4、`queue_processing/` 1。
- 含 `.o` 目标文件、`.new` / `.cud` / `.0223` 等变体及 `other_files/`；每目录附中文 `readme.md`。

### 4.4 Function Demonstration Image（功能演示截图）

- **编目**：`catalog.csv`（99 条）。
- **分类（9 类）**：`customer_management/` 38、`billing_payment/` 21、`store_inventory/` 15、`paging_delivery/` 13、`system_access/` 5、`system_configuration/` 4、`reports_queries/` 1、`sms_messaging/` 1、`system_utilities/` 1。
- 每目录附中文 `readme.md`。

### 4.5 PowerBuilder Frontend / Runtime Library（前台与运行库）

- 三套前台：`sales/`（寻呼全量，1996–2000）、`gsm/sales/`（GSM 重构基线，2001–2003）、`mnvo/sales/`（MVNO 分支，2001–2003）。
- 主要文件：`.pbl` 279、`.pbd` 262、`.bmp` 69、`.exe` 44；运行库 44 个 DLL + 3 个 INI。
- PowerScript 源码封装在 PBL 中，未导出为文本。每目录附中文 `readme.md`。

### 4.6 Docs（设计与接口文档）

- 含 `BMS Interface Specification.docx`（async_hook 协议与 BMS↔Stratus 接口）、`BMS 培训手册.docx`、`BMS 系统功能清单.xlsx`、`Database Design Specification/` 下的数据库设计说明书及 TA/TB/TC 等分册、`PostSrc_原始注释稿.txt`。
- 每目录附中文 `readme.md`。

### 4.7 Configuration and Deployment（配置与部署）

- 含串口 / 通道 INI 配置、BAT 升级与定时任务脚本、`plmake` / `proc.mk` 编译脚本、部署说明。
- 每目录附中文 `readme.md`。

---

## 5. 技术框架概要

| 层 | 技术 |
|---|---|
| 前台 | PowerBuilder 6、Windows 9x/NT、MSCOMM32.OCX 串口密码键盘、LPT1 发票套打 |
| 数据库 | Oracle 7.x / 7.3、SQL*Net TNS、PL/SQL、dblink、`dbms_lock`、`dbms_sql` |
| 后台 | Pro\*C 2.0、ANSI C、`curses` 字符屏、System V 共享内存 / 消息队列、信号 |
| 通信 | RS232 `async_hook`（9600,8N1）、MUPP over TCP 5001/5007、ONC RPC / XDR / portmapper |
| 服务器 | Digital Unix / OSF/1 Alpha、ECOFF 二进制、专用串口设备 |
| 编码 | 中文配置 / 注释多为 GBK / GB18030，接口文档正文为 Big5 |

主要后台作业：`post.pc` 主循环、`post_mupp.pc`（TCP/MUPP 二代通道）、`back_proc.pc`（11 类定时作业）、`alarm.pc`（批量告警）、稽核链 `sp_start_scan → sp_scan → sp_check`。

---

## 6. 版本基线与整理建议

| 层 | 建议基线 | 理由 |
|---|---|---|
| 后台投递 | `post/post.pc` + `post/post_mupp.pc` | 分别对应 RS232 主通道与 TCP/MUPP 二代通道 |
| 队列契约 | `post/post_tran.sql` | 语义较完整，但需先仲裁十余份副本的超时返回值差异 |
| 报文构造 | `post/sp_async.sql` + `sp_build_*` | 最完整的定长报文拼装逻辑 |
| RPC 服务 | `rpc/server.pc` + `rpc/data.x` | 7 过程最终版 |
| 前端 | `gsm/sales/` | 时间最新、PBL/PBD 配对完整 |
| 库存 | `gzsto/` | 独立系统，单独保留 |

优先事项：① 固化数据字典与 `CONTENT` 报文布局；② 用一份可执行的 `post_tran` 规格替换十余份副本；③ 将 `async_hook` 封装为可 mock 的接口层做回归；④ 将 PBL 中 PowerScript 导出为文本入库；⑤ RPC 层若保留须补鉴权与边界检查。

---

## 7. 风险与技术债

- **安全**：多处历史明文凭据（已脱敏）、RPC 零鉴权、命令注入 / 任意 SQL、缓冲区溢出。
- **并发正确性**：`post_tran` 抢占槽位缺少行锁；多份副本超时返回值冲突；`WHEN OTHERS` 普遍吞异常。
- **报文脆弱性**：定长报文按硬编码偏移解析，列宽在多个版本不一致。
- **可维护性**：同一函数十余份副本、同一程序 8 个版本、三套前端并存且无版本号。
- **文档缺失**：唯一正式接口文档为旧格式 Word，其余知识依赖源码注释与排障残片。

---

## 8. 数据说明

- 表中“建立时间 / 建立者 / 修改者”优先取自源码注释；缺失时以文件系统时间或归档整理时间补充，并标注“未记录 / 归档整理者”。
- 本归档已完成：零字节文件与空目录清理、文件名与扩展名小写化、目录英文化、子目录中文 `readme.md` 编制、重复副本清理（归档保留）。
- 各子目录内部的分类、文件清单与元数据，请以对应目录的中文 `readme.md` 与 `catalog.csv` 为准。
- 架构与业务的完整图示见 `System Architecture Diagram.md`；脱敏规则见 `SECURITY.md`；许可见 `LICENSE`。

*本文件由全项目只读盘点自动生成并人工整理，编制日期 2026-12-10。*
