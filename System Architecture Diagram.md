# BMS 业务管理系统 · 系统架构图

> 依据：用户提供的 BMS 取证分析报告（只读盘点 906 个文件、约 3.9 万行可读源码）。
> 编制日期：2026-12-07
> 脱敏说明：本文为整理版，**不包含任何明文口令、客户姓名/地址/手机号、内网地址或日志中的真实业务数据**。原始报告含敏感信息，请勿外传。
> 渲染说明：本文中的架构图使用 Mermaid，可在支持 Mermaid 的 Markdown 查看器中直接渲染。

---

## 1. 系统定位

这是一套 **1995–2003 年润迅（China Motion）传呼 / GSM 营业支撑系统的完整遗留资产**：

- 主体是**寻呼（Pager）BMS**；GSM / MVNO 是 1999 年以后叠加的一层业务。
- 前台为 Windows 端 **PowerBuilder 6** 营业程序；数据库为 **Oracle 7 / 7.3**；后台为 Unix 端 **Pro*C / C** 守护进程。
- 系统最重要的集成范式是：**用数据库表 `POSTDATA` 充当消息队列**。
- `post` 的含义是 **posting BMS data to Paging system（投递营业指令到寻呼交换机）**，不是“话单后处理 / 邮寄账单”；目录中没有出账、账单或邮寄模块。

三个关键判断：

1. 架构是分层的、可完整还原的：`PB 前台 → POST_TRAN → POSTDATA → Pro*C 后台 → 串口/TCP → Stratus → 回写 RESPCODE → 前台自旋等待`。
2. 另有 ONC RPC 服务、后台批处理、稽核扫描、三套前端版本、库存子系统和全套部署脚本。
3. 最大的问题不是代码本身，而是**版本快照堆叠**：`post_tran` 散落在十余份互相冲突的 SQL 副本，`post*.pc` 有 8 个版本，三套前端并存且无清晰版本标记。

---

## 2. 总体分层架构

```mermaid
flowchart TB
    subgraph FE["Windows 营业厅 / 地市网点（PowerBuilder 6）"]
        direction LR
        A1["sales<br/>寻呼全量 · 1996–2000"]
        A2["gsm/sales<br/>GSM 重构基线 · 2001–2003"]
        A3["mnvo/sales<br/>MVNO 分支 · 2001–2003"]
        DEV["MSCOMM32 串口密码键盘<br/>LPT1 发票套打"]
    end

    subgraph DB["Oracle 7 · BMS schema（数据库即集成总线）"]
        direction LR
        B1["存储过程链<br/>sp_stnid → sp_build_* → post_tran"]
        B2[("POSTDATA 队列<br/>RESPCODE / READFLAG<br/>POSTOUT 超时补投")]
        B3["业务数据域<br/>客户 / 参数 / 交易 / 稽核"]
    end

    subgraph UNIX["Unix 后台 · Pro*C / C（Digital Unix / Alpha）"]
        direction LR
        C1["post 主通道<br/>RS232 async_hook · 8 通道"]
        C2["post_mupp<br/>TCP/MUPP · 群发/长报文"]
        C3["定时 / 稽核作业<br/>back_proc · alarm · scan"]
        C4["ONC RPC 服务<br/>server / bt_svr · portmapper"]
    end

    subgraph EXT["接口边界 / 外部系统"]
        direction LR
        D1["Stratus 寻呼交换机<br/>SZ2 / SZ3 / SZ4 · CDB / CTS / CTC"]
        D2["银行代扣 / GMCC / VMS / 短信中心"]
    end

    A1 -->|"DECLARE sp_post_tran"| B1
    A2 --> B1
    A3 --> B1
    DEV -.-> A1
    B1 --> B2
    B3 -.-> B1
    B2 -->|"轮询待处理 RESPCODE"| C1
    B2 --> C2
    B2 --> C3
    C1 --> D1
    C2 --> D1
    C4 --> D2
    C3 -.-> B2
```

**要点**

- 前台**只调用 Oracle 存储过程**，不直接连接 Unix 后台，也不直接调用 RPC。
- `POSTDATA` 是系统解耦的核心：前台写入指令，后台轮询执行，双方通过 `RESPCODE` 与 `CONTENT` 交换结果。
- `rpc/` 不是第二套前端系统，而更像 `post/` 的工作副本 / 分支；RPC 是 Unix 侧面向外部系统的独立入口。

---

## 3. 核心调用链：POSTDATA 上的“同步 RPC over 表”

```mermaid
sequenceDiagram
    participant PB as PowerBuilder 前台
    participant SP as Oracle 存储过程 post_tran
    participant Q as POSTDATA 队列表
    participant BG as Unix Pro*C 守护进程
    participant SW as Stratus 寻呼交换机

    PB->>SP: 调用 post_tran(actcode, pagerid, content)
    SP->>Q: 抢占空闲槽 READFLAG=Y
    SP->>Q: 写 RESPCODE=空 / READFLAG=N / COMMIT

    loop 前台自旋等待结果
        SP->>Q: 查询 RESPCODE
    end

    BG->>Q: 轮询待处理 RESPCODE
    BG->>SW: 执行 async_hook / MUPP 指令
    SW-->>BG: ACK 与结果帧
    BG->>Q: 回写 RESPCODE / CONTENT / READFLAG
    SP-->>PB: 返回成功或超时

    Note over SP,Q: 超时报文转存 POSTOUT；后台空闲 15 轮后每批 10 条补投
```

**设计含义**

- 这是一种**“同步 RPC over 数据库表”**的模式：调用方在数据库里占槽并自旋等待，服务方轮询表并回写。
- 它让 1990 年代的 PB 前台无需理解串口协议、Socket 或 RPC，所有物理动作都收敛到 Unix 后台。

---

## 4. 队列契约：POSTDATA 字段

| 字段 | 含义 |
|---|---|
| `SYSID` | 目标交换机 / 系统标识；A/B/C/D/F 对应 SZ3/SZ2/SZ4 等 |
| `ACTCODE` | 指令码，见第 5 节 |
| `PAGERID` | 寻呼机号 / 台号，主键组成部分 |
| `CONTENT` | 定长报文；不同版本为 455 / 500 / 540 / 600 字节 |
| `RESPCODE` | 应答码：空串=待处理，`00`=成功，`-1`=NOWAIT，`-2`=需重发，`-3`/`88`=超时，`S`=扫描，`10`/`30`/`43`=交换机侧错误 |
| `READFLAG` | `Y`=空闲槽，`N`=占用 |
| `POSTTIME` | 投递时间，用于超时判断与槽位回收 |
| `OPERATOR` | 工号；`-1` 模式时用首位 + `%` 做 LIKE 匹配 |

**相关表**

| 表 | 作用 |
|---|---|
| `POSTDATA` | 指令队列主表 |
| `POSTOUT` | 超时 / 补发表 |
| `POSTLOG` | 投递日志 |
| `TPAGING` | 寻呼相关辅助表 |

---

## 5. 指令码与业务动作

| ACTCODE | 业务动作 | 后台实际操作 |
|---|---|---|
| `W` | 开户 / 写 CDB | 先删旧确认不存在，再增，可选欢迎寻呼 |
| `M` | 改资料 | 先读回，按 `$` 占位符合并旧值，再改 |
| `D` | 删除 / 销号 | 删除 |
| `R` | 读客户资料 | 读回内容写回 `CONTENT` 交前台 |
| `P` | 寻呼客户 | 仅在允许时段发送；否则直接判成功 |
| `U` | 放号 / 解预留 | 放号 |
| `O` | 按 capcode 寻呼 | 按 capcode 寻呼 |
| `S` | 扫描台 | 循环读全台，将在网用户写文件 |
| `N` | BMS 与交换机对账 | 循环读回比对，差异写 `SCAN` |
| `T` | 测试开户 | 用样本建户并发寻呼 |
| `L` | 长短信 | 走短信发送链路 |

---

## 6. 组件与目录映射

| 层次 | 位置 | 角色 | 建议基线 |
|---|---|---|---|
| 营业前台 | `sales/` | 最早、最全的 PB 前台，寻呼全量版 | 归档保存 |
| 营业前台 | `gsm/sales/` | 2001 年重构的 GSM 营业版，PB6 运行库齐全 | 作为前端基线 |
| 营业前台 | `mnvo/sales/` | 从 GSM 分出的虚拟运营商分支 | 仅保留差异库 |
| 投递核心 | `post/post*.pc`、`post_mupp.pc` 等 | 4 代 / 4 地市 Pro*C 投递实现 | `post.pc` + `post_mupp.pc` |
| 队列契约 | `post/*_tran.sql`、`sp_*.sql` | 建表、投递事务、报文拼装、稽核、批量作业 | `post_tran.sql`，但需先仲裁副本差异 |
| RPC 服务 | `rpc/data.x`、`server*.pc`、`bt/` | 7 个过程 + 银行交易中继原型 | `server.pc` + `data.x` |
| 库存 / 物流 | `gzsto/` | 广州货物供销系统，独立小系统 | 单独保留 |
| 接口规范 | `inter.doc` | `async_hook` 协议与 BMS↔Stratus 接口说明 | 归档为文档 |
| 运维配置 | `*.ini`、`plmake`、`proc.mk`、`*.BAT` | 串口 / 通道配置、编译、定时任务、升级 | 纳入配置管理 |

---

## 7. 部署与物理视图

```mermaid
flowchart LR
    WS["Windows 9x / NT 工作站<br/>PB6 + PBL/PBD + TNS 别名"] -->|SQL*Net| DB["Oracle 7 数据库服务器"]
    DB <-->|"POSTDATA 轮询 / 回写"| UX["Digital Unix / Alpha 前置机<br/>post / post_mupp / back_proc / RPC"]
    UX -->|"RS232 /dev/szts*"| STR["Stratus 寻呼交换机"]
    UX -->|"TCP 5001 / 5007"| STR
    UX -->|"ONC RPC / portmapper"| EXT["银行 / GMCC / VMS / 短信中心"]
    WS -->|LPT1| PRN["发票打印机"]
    WS -->|"COM1 1200,N,8,1"| PIN["串口密码键盘"]
```

**运行环境**

| 层 | 技术 |
|---|---|
| 前台 | PowerBuilder 6、Windows 9x/NT、MSCOMM32.OCX、LPT1 套打 |
| 数据库 | Oracle 7.x / 7.3、SQL*Net TNS、PL/SQL、dblink、`dbms_lock`、`dbms_sql` |
| 后台 | Pro*C 2.0、ANSI C、`curses` 字符屏、System V 共享内存 / 消息队列、信号 |
| 通信 | RS232 `async_hook`（9600,8N1）、MUPP over TCP 5001/5007、ONC RPC / XDR / portmapper |
| 服务器 | Digital Unix / OSF/1 Alpha、ECOFF 二进制、专用串口设备 |
| 编码 | 中文配置 / 注释多为 GBK / GB18030，接口文档正文为 Big5 |

---

## 8. 主要后台作业

- `post/post.pc` 主循环：
  1. 读取 `post.ini`，按通道号初始化串口、日志和共享内存监控屏；
  2. 轮询 `POSTDATA` 中待处理记录；
  3. 调用 `process_cs()` 执行物理指令；
  4. 回写 `RESPCODE`、`CONTENT`、`READFLAG` 并逐条提交；
  5. 空闲 15 轮后切到 `POSTOUT` 补投；
  6. 按 `act.ini` 到点拉起后台作业。
- `post_mupp.pc`：TCP/MUPP 二代通道，支持长报文与群发，失败时自动重启。
- `back_proc.pc`：申请停机、复机、清号、催缴费、到期停机、删过期号、BMS 与 Stratus 对账、香港台扫描、报表、广播消息等 11 类作业。
- `alarm.pc`：批量告警寻呼，使用 `SELECT … FOR UPDATE` 加锁，是较早版本。
- 稽核链：`sp_start_scan → sp_scan → sp_check`，按固定偏移解析回读报文，差异写入 `SCAN`。

---

## 9. 版本基线与整理建议

| 层 | 建议基线 | 理由 |
|---|---|---|
| 后台投递 | `post/post.pc` + `post/post_mupp.pc` | 分别对应 RS232 主通道与 TCP/MUPP 二代通道 |
| 队列契约 | `post/post_tran.sql` | 语义较完整，但必须先仲裁十余份副本的超时返回值差异 |
| 报文构造 | `post/sp_async.sql` + `sp_build_*` | 最完整的定长报文拼装逻辑 |
| RPC 服务 | `rpc/server.pc` + `rpc/data.x` | 7 过程最终版 |
| 前端 | `gsm/sales/` | 时间最新、PBL/PBD 配对完整 |
| 库存 | `gzsto/` | 独立系统，单独保留 |

整理优先级：

1. 固化数据字典与 `CONTENT` 报文布局表；
2. 用一份可执行的 `post_tran` 规格说明替换十余份副本；
3. 将 `async_hook` 封装为可 mock 的接口层，用历史样本做回归；
4. 将 PBL 中的 PowerScript 导出为文本入库；
5. RPC 层若保留，必须补鉴权、定长边界检查，不应直接暴露在网络上。

---

## 10. 风险与技术债（脱敏归纳）

- **安全**：多处明文凭据、RPC 零鉴权、命令注入 / 任意 SQL、缓冲区溢出、报文明文携带密码字段。
- **并发正确性**：`post_tran` 抢占槽位缺少行锁；多份 `post_tran` 超时返回值冲突；事务粒度混乱；`WHEN OTHERS` 普遍吞异常。
- **报文脆弱性**：定长报文按硬编码偏移解析，列宽在多个版本中不一致，改动一处即可能整体错位。
- **可维护性**：同一函数十余份副本、同一程序 8 个版本、三套前端并存且无版本号；编译产物、空文件与个人临时库混入生产目录。
- **文档缺失**：唯一正式接口文档为旧格式 Word 文件，其余知识依赖源码注释与排障残片。

---

## 11. 一句话总结

> BMS 是一套以 **Oracle `POSTDATA` 表为消息队列**、以 **Unix Pro*C 进程为投递引擎**、以 **RS232/TCP 对接 Stratus 寻呼交换机** 的分层遗留营业系统；理解它的钥匙是“前台写表、后台轮询、结果回写、前台自旋等待”。
