# BMS 业务管理系统代码整理分析

> **状态提示（2026-11-14 补记）**：本文写于 2026-11-12，描述的是当时基于原始 `bms/` 生成的 `bms_整理/` 结构。
> 仓库在 11-14 又做过一次重构（去重 397 份、编译产物集中到 `99_`、并入 `05_` 关联系统），
> **文中的目录树（第十二章）与路径已过期**，现行结构见 `README.md` 与 `归档清单.md`。
> 正文的架构、模块语义、版本判断不受影响。

> 分析对象：`C:\Code\china motion\bms\`
> 分析日期：2026-11-12
> 性质：只读分析。**本次未移动、重命名或删除任何原有文件**；配套生成的 `bms_整理/` 为独立副本（527 个文件已分类、去重、脱敏），原件保持只读，详见第十二章。

---

## 一、结论速览

这是一套 **1995–2003 年润迅（China Motion）传呼/GSM 营业支撑系统的完整遗留资产**：Windows 端 PowerBuilder 营业前台 + Oracle 7 数据库 + Unix 端 Pro*C/C 后台进程，通过 **Oracle 表 `POSTDATA` 作为消息队列**、**RS232 `async_hook` 协议**对接 Stratus 寻呼交换机，后期叠加 MUPP/TCP、ONC RPC、GMCC（广东移动）接口与 GSM/MVNO 业务。

三个关键判断：

1. **先纠正一个容易误判的前提**：`post` 不是"话单后处理/邮寄账单"，而是 **"投递指令（posting BMS data to Paging system）"**——把营业受理产生的开户/改资料/停机/寻呼指令投递到寻呼交换机。`setpost.sql` 开头即写明用途；目录里没有话单表、账单表、出账逻辑。系统主体是**寻呼（Pager）BMS**，GSM/移动业务是 1999 年后叠加的一层。
2. **架构是分层的、可完整还原的**：PB 前台 → 存储过程 `POST_TRAN` → `POSTDATA` 队列表 → Pro*C 守护进程 → 串口/TCP → Stratus 交换机 → 回写 `RESPCODE` → 前台自旋等待结果。另有 ONC RPC 服务、后台批处理、稽核扫描、三套前端版本、库存子系统与全套部署脚本。
3. **最大的问题不是代码，而是版本快照堆叠**：906 个文件 / 142 MB 里，`post_tran` 逻辑散落在十余份互相冲突的 SQL 副本里，`post*.pc` 有 8 个版本，三套前端（sales / gsm / mnvo）并存且无版本标记，编译产物 `.o`、core dump、日志、个人临时库混入生产目录。**需要先定基线，再谈维护或迁移。**

一个额外发现：源码多处留有 `Created by: Pony Ma`（`post/alarm.pc`）、`Pony + 96.12.30`（`post/post.h`）、`Pony Ma 98.07.24`（`rpc/bt/btserver.c`、`btrelay.c`）等署名，与润迅时期的时间线吻合，具有技术史料价值（详见第十一章）。

---

## 二、目录现状盘点

### 2.1 规模

| 指标 | 数值 |
|---|---|
| 文件总数 / 总大小 | 906 个 / 142 MB |
| PowerBuilder 库 | `.pbl` 261（**源码，明文库**）、`.pbd` 242（编译动态库） |
| 数据库脚本 | `.sql` 111 |
| C / Pro*C | `.c` 30、`.pc` 22、`.h` 9、`.o` 13、RPC 接口 `.x` 4 |
| 可执行/组件 | `.exe` 38、`.dll` 12、`.ocx` 4、Unix ECOFF 二进制若干 |
| 图片/配置/文档 | `.bmp` 70、`.ini` 15、`.bat` 9、`.txt` 12、`.doc` 2、`.log` 7 |
| 可读源码行数 | 约 39,400 行（`.pc/.c/.h/.x/.sql/.ini/.txt/.bat` 合计） |

| 子目录 | 文件数 | 大小 | 角色 |
|---|---:|---:|---|
| `sales/` | 311 | 69 MB | **最早、最全**的 PB 前台（1996–2000），141 个 PBL、132 个 PBD、28 个 EXE |
| `mnvo/sales/` | 128 | 32 MB | MVNO 虚拟运营商版前台（2001–2003），55 PBL + 55 PBD 配对 |
| `gsm/sales/` | 132 | 31 MB | GSM 版前台（2001–2003），带完整 PB6 运行库 DLL |
| `post/` | 158 | 8.1 MB | **核心后台**：Pro*C 投递进程 + 全部 PL/SQL + 部署配置 + 排障记录 |
| `rpc/` | 76 (+`bt/`16) | 429 KB | ONC RPC 服务、银行交易中继、SQL 副本、接口文档 |
| `gzsto/` | 11 | 837 KB | 广州「营销部货物供销管理系统」PB 源码（10 PBL + ini） |
| `bmp/`、`icn/` | 72 / 2 | 2.1 MB | 界面素材（BMSFACE、CM*、GSM*、WORLD* 等 LOGO/图标） |

文件修改时间分布（实测）：1995(10) / 1996(27) / 1997(59) / 1998(50) / **1999(206) / 2000(292)** / 2001(36) / **2002(214)** / 2003(10) / 2007(2)。明显的两个高峰对应"寻呼核心稳定期"与"GSM 重构期"。

### 2.2 按职责归类

| 类别 | 位置 | 说明 |
|---|---|---|
| 营业前台源码 | `sales/`、`gsm/sales/`、`mnvo/sales/` | PBL 为对象源码库，PowerScript 以明文存放于库内，可用 `strings` 提取窗口/数据窗口/SQL |
| 库存/物流 | `gzsto/` | 独立的货物供销系统，连接 `@gzdbs` |
| 指令投递核心 | `post/post*.pc`、`post_mupp.pc`、`post_ctc.pc`、`post_dg.pc` | 4 代/4 地市实现，编译产物为 Digital Unix/Alpha ECOFF 二进制 |
| 队列契约与业务过程 | `post/*_tran.sql`、`post/sp_*.sql`、`post/bat_*.sql` | 建表、投递事务、开户报文拼装、稽核、批量作业 |
| 后台批作业 | `rpc/back_proc.pc`、`post/alarm.pc`、`rpc/timer.c` | 停机/复机/催缴费/报表/广播等 11 类作业 |
| RPC 服务 | `rpc/data.x`、`rpc/server*.pc`、`rpc/bt_*` | 7 个 string→string 过程 + 银行交易中继原型 |
| 接口规范 | `post/inter.doc`、`rpc/inter.doc`（同一份 Word6 OLE2，Big5 正文） | `async_hook` 协议与 BMS↔Stratus 接口说明 |
| 部署与运维 | `post/*.ini`、`post/plmake`、`post/src`、`rpc/act.ini`、`sales/*.BAT` | 串口/通道配置、编译命令、定时任务、软盘/ftp 升级 |
| 排障记录 | `post/scan*.txt`、`on.lst`、`F_error.txt`、`*.log` | 1996–1999 年真实生产数据快照，**含客户姓名与寻呼机资料** |

### 2.3 重复情况（实测 MD5）

- **32 组、44 个冗余文件**完全同内容。其中 11 个是 0 字节空文件（`post/File`、`post/name`、`post/rem_ana.txt`、`rpc/tmpa*.cud/.cod` 等）。
- `post/` 与 `rpc/` 有 **21 个同名文件**，其中 `proc.sql`、`cre_post.sql`、`cre_post2.sql`、`cre_proc.sql`、`c_post.sql`、`c_post2.sql`、`osetpost.sql`、`inter.doc`、`sever.pc` 逐字节相同 —— `rpc/` 实为 `post/` 的工作副本/分支，不是独立系统。
- `cre_post2.sql` / `cre_proc.sql` 在 post 与 rpc 各存一份，**4 份完全一样**。
- `gsm/sales/` 与 `mnvo/sales/` 共用 7 个 PB6 运行库 DLL（`pbvm60`、`pbdwe60`、`pbo7360`、`pbodb60`、`pbrtc60`、`pbtra60`）、`MSCOMM32.*` 三件套、`gsm_sett.pbl/.pbd`、`gsm_buss.pbl/.pbd`、`sqlnet.log`；三套 `DOSPRMPT.BAT` 完全相同。
- `rpc/server.pc.0908` = `rpc/btserver.pc`；`rpc/bt_server.pc` = `rpc/bt_svr.pc`；`post/post.pc.new` = `post/postbak.pc`。
- `bmp/` 内 4 组图片同内容不同名（TELE1/TELEPHO1、TELE2/TELEPHON、CMCM/CMTEXT、BOOK5/BOOK6）。

---

## 三、系统架构

```
  ┌────────────────────── Windows 营业厅 / 地市网点 ──────────────────────┐
  │ PowerBuilder 6 前台（sales / gsm / mnvo 三套）                        │
  │  开户·过户·停开机·缴费·发票·话费查询·投诉·SIM/号码·库存·报表           │
  │  BMS.INI: dbms=O73 ORACLE 7.3, servername=@szdbs/@szgsm/@stdbs ...   │
  │  MSCOMM32.OCX 串口密码键盘（1200,N,8,1）；发票走 LPT1 端口直打        │
  └──────────────────────────────┬───────────────────────────────────────┘
                                 │ DECLARE sp_post_tran PROCEDURE FOR BMS.POST_TRAN
                                 │ （PB 只调存储过程，不直接连后台）
                                 ▼
  ┌──────────────────────── Oracle 7（BMS schema）────────────────────────┐
  │ sp_stnid → sp_build_async_data → POST_TRAN → 表 POSTDATA（消息队列）   │
  │ 客户域 CUST / PAG_SER_DET / PAGER / GEN_SER / SEC_SER / SMS_CUST      │
  │ 参数域 STN / NET_PLAN / CHANNEL / ROAM_PLAN / REG_PAG_SYS / SYS_PARM   │
  │ 稽核域 SCAN / SCAN_SCHEDULE / SER_TRAN / GMCC_TRAN / GMCC_DATA        │
  │ 另有 sp_scan / sp_check 稽核链、bat_* 批量作业、sp_sms_* 短信         │
  └──────┬──────────────────────────────┬─────────────────────┬──────────┘
         │ 轮询 RESPCODE='  '            │                     │
         ▼                              ▼                     ▼
  ┌───────────────────┐      ┌────────────────────┐   ┌──────────────────┐
  │ post（主通道）     │      │ post_mupp（二代）  │   │ ONC RPC 服务     │
  │ Pro*C + curses     │      │ Pro*C + TCP socket │   │ server / bt_svr  │
  │ RS232 9600,8N1     │      │ sz2/sz3/sz4:5001   │   │ 7 个过程 + 银行  │
  │ async_hook 协议    │      │ MUPP 长报文/群发   │   │ 交易中继 relay   │
  │ /dev/szts255...    │      │ BMS.POSTDATA       │   │ portmapper 注册  │
  └────────┬──────────┘      └─────────┬──────────┘   └────────┬─────────┘
           │                           │                        │
           └──────────────┬────────────┘                        │
                          ▼                                     ▼
        ┌──────────────────────────────────┐        ┌────────────────────┐
        │ Stratus 寻呼交换机（SZ2/SZ3/SZ4）│        │ 银行代扣 / GMCC /  │
        │ CDB 客户数据库、CTS 信道、CTC    │        │ VMS / 短信中心     │
        └──────────────────────────────────┘        └────────────────────┘
```

**关键设计：用数据库表当消息队列。** 前台不连接 Unix 后台，也不直接调 RPC；它调用 `post_tran` 往 `POSTDATA` 插/占一条记录，然后自旋等待 `respcode` 被后台改写；后台守护进程轮询该表、执行物理指令、回写结果。这个"同步 RPC over 数据库表"的模式贯穿整套系统，也是理解所有代码的钥匙。

---

## 四、核心机制：`POSTDATA` 队列与 `async_hook` 协议

### 4.1 队列契约

`POSTDATA` 字段（`post/post_mupp.sql`、`post/setpost.sql`）：

| 字段 | 含义 |
|---|---|
| `SYSID` | 目标交换机/系统标识，A/B/C/D/F 对应 SZ3/SZ2/SZ4 等 |
| `ACTCODE` | 指令码（见 4.3） |
| `PAGERID` | 寻呼机号/台号，主键组成部分 |
| `CONTENT` | 定长报文（不同版本 455/500/540/600 字节） |
| `RESPCODE` | 应答码：`'  '` 待处理、`'00'` 成功、`'-1'` NOWAIT、`'-2'` 需重发、`'-3'/'88'` 超时、`'S'` 扫描、`'10'/'30'/'43'` 交换机侧错误 |
| `READFLAG` | `'Y'` 空闲槽 / `'N'` 占用 |
| `POSTTIME` | 投递时间，用于超时判断与槽位回收 |
| `OPERATOR` | 工号；`-1` 模式时用首位 + `%` 做 LIKE 匹配 |

`post_tran`（`post/post_tran.sql`）的流程：**校验入参 → 按 (actcode,pagerid) 找已有记录 → 否则抢占 `readflag='Y'` 或超时槽 → 写 `respcode='  '`、`readflag='N'` 并 `commit` → 自旋等待后台改写 → 超时按 `0.0002~0.0005` 天返回 `-3`/`88`，把报文转存 `POSTOUT`**。前台 PB 侧的调用见 `sales/POST.PBL`（`DECLARE sp_post_tran PROCEDURE FOR BMS.POST_TRAN(...)`）与 `ADMIN11.PBL`。

> 注意：`POSTOUT` 是超时/补发表，`post/post.pc` 主循环在空闲 15 轮（`NULL_COUNT`）后切到 `POSTOUT` 补投，每批 10 条（`OUT_TOTAL`）。

### 4.2 串口协议报文（`post/post.h`、`post/post.pc`）

物理层：RS232，`B9600 | CS8 | CREAD | CLOCAL`，设备由 `post.ini` 按通道号给出（`/dev/szts255`、`szts257`、`szts309~312`，A/B/C/D 各主 M / 备 S 两路，`post_a/b/c.ini` 另用 `/dev/ttyDB21/56/57`）。

报文：`STX(0x02) + seq(2) + msg_no(2) + actcode(1) + pagerid + payload + XOR校验(1) + ETX(0x03)`；应答 `ACK(0x06)`；同步帧 `STX+SYN(0x16)+校验+ETX`（`sync_hook()` 发完固定 `sleep(30)`）。`send_pack()` 采用两段握手：先写并等 ACK，再等结果帧并回 `ack_hook()`；`MAX_TRY=3`、`TIME_OUT=60` 秒，3 次失败后重新同步并清零序号。`check_sum()` 是从第 0 字节起逐字节异或。

关键结构 `Hook_Acc`（`post/post.h`，约 500 字节定长）：`actname1/2`、`capcode1~3`、`reg_cha[256]`、`roam_ch/start/end`、`in_pag/out_pag`（明文口令字段）、`status`、`ips_pn`、`instr[50]`。`inter.doc` 明确 content 内含 `In pwd / Out pwd / Roam pwd` 明文密码。

### 4.3 指令码（`post/post.pc: process_cs()`）

| ACTCODE | 业务动作 | 后台实际操作 |
|---|---|---|
| `W` | 开户/写 CDB | 先 `D`（删旧）确认不存在 → `A`（增）→ 可选欢迎寻呼 `888` |
| `M` | 改资料 | 先 `R` 读回，`modi_str_acc()` 用 `$` 占位符逐字节合并旧值，再 `C` 改 |
| `D` | 删除/销号 | `D` |
| `R` | 读客户资料 | `R`，回读内容写回 `CONTENT` 交前台 |
| `P` | 寻呼客户 | `P`；**仅 07:00–21:40 允许发送**（`cur_time>420 && <1300`），否则直接判成功 |
| `U` | 放号/解预留 | `U` |
| `O` | 按 capcode 寻呼 | `O` |
| `S` | 扫描台（读全台） | 循环 `R`，把在网用户写文件；避开 06:00–13:20 |
| `N` | BMS 与交换机对账 | 循环 `R` 比对，写 `SCAN` 差异表 |
| `T` | 测试开户 | 用硬编码 `SAM_ACC` 样本建户并发寻呼 |
| `L` | 长短信（`post_tran('C','L',gsmno,…)`） | 见 `post/sms_send.sql` |

`sp_postw / sp_postm / sp_postd / sp_postp / sp_postr` 等过程负责拼装 `CONTENT` 并调用 `post_tran`；`sp_async.sql`（844 行）是报文构造核心，把 `pag_ser_det / cust / pager / pager_model / net_plan / channel / reg_pag_sys / sys_parm` 拼成 546 字节定长 Stratus 账户报文；`sp_check.sql` 反过来按固定偏移 83/171/477/485 用 `SUBSTRB` 解析回读报文做稽核。

### 4.4 主循环（`post/post.pc`）

`main(argv[1])` 的通道号 1–8 → `init_para()` 读 `post.ini` 指定行、打开串口/日志、初始化共享内存 curses 监控屏 → 无限循环：

1. `OPEN postcur`：`SELECT … FROM POSTDATA WHERE RESPCODE IN ('  ','-2','-1') ORDER BY RESPCODE`；
2. 逐条 `FETCH`，过滤 `msysid[0] != sysid`（多进程按系统分区），把 BMS/RTN 报文投到共享内存屏（`scr_mem.h` 的 `SCRKEY_1~4`）；
3. `process_cs()` 执行物理指令 → `UPDATE POSTDATA SET RESPCODE, CONTENT, READFLAG` → 每条 `COMMIT`；
4. 空转累计超过 `NULL_COUNT=15` 轮切 `POSTOUT` 补投；主通道 `sleep(2)`、备通道 `sleep(10)`；
5. 每轮 `proc_act()` 读 `act.ini`（`ACTION_FILE`）到点用 `system()` 拉起后台作业；跨天时 `init_act()` 重载时间表；
6. `SIGALRM` 处理串口超时，`SIGINT` 退出时 `stty sane` + `COMMIT WORK RELEASE`。

`sql_error()` 只做 `ROLLBACK RELEASE` + `exit(1)`，没有自动重启（后期 `bt_svr.pc` 才加了出错后 `system("nohup bt_svr … &")` 自拉起）。

### 4.5 四套投递实现

| 实现 | 协议/通道 | 特点 |
|---|---|---|
| `post.pc` | async_hook / RS232 | 主通道，8 个进程分区，curses 监控，最完整（900 行） |
| `post_mupp.pc` | MUPP / TCP socket | 二代：`post_mupp.ini` 配 `__SET_AT_DEPLOY__` 连 `sz2/sz3/sz4:5001`（F 走 5007），报文 `MAX_CONTENT=599`，`Multi_Tran[MAX_MULTI=100]` 支持群发，`Mupp_Acc` 支持 8 个 capcode、IPS 配置（`post_mupp.ips`），用 `scan_data()` / `recv_mupp_data()` 双游标收发；失败自动 `system("start_mupp &")` 重启 |
| `post_ctc.pc` | 广州 CTC 特化 | 注释 "96.12.xx porting to Guangzhou. special for CTC."，`mcontent[501]→[517]`，`ctc_stat.ini` 配台号 |
| `post_dg.pc` / `gzpost.pc` | 东莞 / 广州移植 | 同名同构的地方分支 |
| `alarm.pc` | 批量告警寻呼 | `Created by: Pony Ma, Last modified: 96.01.04`，用 `SELECT … FOR UPDATE OF RESPCODE, CONTENT` 加锁，是最早一版（比 `post.pc` 的抢占式更严谨） |

另有 `post1/post2/postnew/postbak/oldpost/post.pc.new/post.new` 等 8 个 `post.pc` 变体，以及预编译生成的 `.c`（`post.c` 1403 行、`post_mupp.c` 2172 行等）——**它们由 Pro*C 自动生成，不是独立源码**。

---

## 五、数据库模型与业务流转

### 5.1 主要表（据 `t.sql`、`c_post*.sql`、`setpost.sql`、`sp_*`）

| 域 | 表 | 作用 |
|---|---|---|
| 队列 | `POSTDATA`、`POSTOUT`、`POSTLOG`、`TPAGING` | 指令队列、超时转存、日志 |
| 客户/机 | `CUST`（`CUST_NO/FREQ1-3/CAPCODE1-3/SERIAL_NO/NET_PLAN/STATUS/BALANCE1-3/STOP_DATE`）、`PAG_SER_DET`、`PAG_SER`、`PAGER`、`PAGER_MODEL`、`GEN_SER`（台费 `DUE_DATE`）、`SEC_SER`（秘书台）、`SMS_CUST`（GSM 短号） | 客户主数据与服务 |
| 资源/参数 | `STN`、`REG_PAG_SYS`、`CHANNEL`、`CHANNEL_CONTRAST`、`NET_PLAN`、`ROAM_PLAN`、`SYS_PARM`、`PAGE_NUM/2` | 台号、信道、漫游方案、号码资源 |
| 交易/稽核 | `SER_TRAN` + `SER_TRAN_VALUE`、`OTHER_SER_TRAN_POST`、`SCAN` / `SCAN_SCHEDULE` / `SCAN_LOG` / `SCAN_MON`、`BAT_POST_SAVE/MON/LOG`、`BAT_STNID_*`、`POST_PAGE_LOG`、`GMCC_TRAN` / `GMCC_DATA`、`DEBUG` | 业务流水与对账 |

### 5.2 存储过程调用链

```
PB 受理 → sp_stnid（把 stn_id + page_no 映射成 post_sysid + pagerid，写死 C0/C4/E2-E8/H2/D5-D9 等台号规则）
        → sp_build_async_data / sp_build_bpgsm_data（stn_type='20' BP机+GSM 合一）
        → CONTENT 定长报文
        → post_tran（写队列 + 等待应答）
        → [Unix 后台取走] → RESPCODE / CONTENT 回写
        → 成功则 sp_post_page 发欢迎寻呼；失败按 '10' 强制重写、'30'/'43' goto LAB_RESEND 重发
```

停机链路：`sp_post_modify('S','L')` 写"机主欠费停机"提示；`sp_stock.sql` 发空中停开机码（`1` 催缴 / `0` 取消 / `3` 停 / `2` 开）。计费在库里只体现为 `GEN_SER.DUE_DATE` + `bat_call.sql` 发"台费已经到期,请速交台费"，**没有出账/账单/邮寄模块**。

稽核链：`sp_start_scan`（按 `SCAN_SCHEDULE`）→ `sp_scan`（发 `post_tran(sysid,'R',pagerid,'SCAN',…,'AA')`）→ `sp_check`（按固定偏移解析回读报文，比对 `status / repl_pass / capcode1`，差异写 `SCAN`）。`SCAN.scan_type`：`D` 差异 / `N` 交换机有、BMS 无 / `P` 缺机 / `O` 异常；`sub_type`：`S/P/C`。`post/scan_n.txt`、`scan_dc.txt`、`scan_dp.txt` 是 1996-10 的真实对账输出。

### 5.3 定时与批量作业

- `rpc/action.ini`：`03:00 /usr/bms/handle`、`14:00 /usr/bms/latecall`、`23:59 /usr/bms/scan`。
- `rpc/back_proc.pc` 输出明确的 11 类后台作业：① 申请停机 ② 申请复机 ③ 清号 ④ 催缴费 ⑤ 到期停机 ⑥ 删过期号 ⑦ BMS 与 Stratus 对账 ⑧ 香港台扫描 ⑨ 报表 ⑩ 广播消息 ⑪ 到期停机广播，用 `EXEC SQL EXECUTE BEGIN bms.stop_pager(...) … END` 调 PL/SQL，状态投到共享内存监控屏。
- `bat_post / bat_lt / bat_818 / bat_2044 / bat_post_custsign / bat_post_modify / bat_call`：批量改签名、补投、催费、抽取特定台号等，多为 `BAT_POST_SAVE` + `goto` 循环。
- `sp_sms_post_data / sp_sms_send_info`、`gmcc_proc / gmcc_proc_new`、`sp_scan_gsm`：短信、GMCC 报文翻译与 GSM 数据扫描。

### 5.4 外部系统与地市

深圳 `SZ2/SZ3/SZ4`、广州 `GZ`（`sp_postm.sql` 注释 "merge gz to sz"）、惠州/中山/东莞/佛山/汕头（见 `Bms.ini` 的 8 个 TNS 别名）、香港 `HKP` / `CMHK` 漫游（`hk_gmcc.sql`、`hk_station.txt`）、广东移动 `GMCC`（`gmcc_tran/gmcc_data`，报文译出"新开机/换卡重开机/欠费停机/更改个人资料"，含 SIM 号 `89860…`、IDD/来电显示/来电转移）、`MUPP`、`CTC`，以及润迅台号 95952/95953/94996/9902/95800/5522/5523。

---

## 六、ONC RPC 与银行交易中继

`rpc/data.x` 定义 `DATA_PRG=0x31234567 / DATA_VERS=1`，7 个 `string → string` 过程，`rpcgen` 生成 `data.h / data_svc.c / data_clnt.c / data_xdr.c`，UDP + TCP 双协议注册 portmapper（`data_svc.c`）。`rpc/server.pc` 是最终版实现（`server.pc.0223 / 0807 / 0908` 是日期备份）：

| 过程 | 号 | 入参上限 | 语义 |
|---|---|---|---|
| `READ_CUS` | 1 | 200B | `sp_sms_get_data_from_hx` 读客户（旧版走 `read_cus` 拼定长状态串） |
| `READ_ROAM` | 2 | 26B | `sp_bms_vms_roam` 漫游查询 |
| `ROAM_CUS` | 3 | 143B | `sp_sms_transmit_data` 漫游数据传送 |
| `PAG_CUS` | 4 | 40B | `sp_rpc` 传呼/查询 |
| `BMS_FUNC5` | 5 | 61B | 首字符 `A` 且 8≤时<22 → `sp_vsm_send_gsm_info`，否则取响应码 |
| `BMS_FUNC6` | 6 | 312B | `sp_paging_sub_fee` 代收费 |
| `BMS_FUNC7` | 7 | 118B | `rpc_gmcc_tran` GMCC 移动交易 |

服务端统一 `strcpy(username,"__SET_AT_DEPLOY__")` + `EXEC SQL CONNECT :username`，业务全是 `EXEC SQL EXECUTE BEGIN <sp>(:in_ptr,:out_ptr); END; END-EXEC;`，出错 `ROLLBACK RELEASE` 并 `system("nohup server … &")` 重启。

**`bt` 子系统是银行交易，不是计费**：`rpc/bt/btserver.c` 首行注释 `"Bank Transaction Server, Created: Pony Ma 98.07.24"`，`btrelay.c` 为 `"Bank Transaction Relay as RPC client"`。`bt/bt.x` 定义 `BTPROG=0x45000000`、单过程 `BTPROC(string)` 返回 `struct bt_reply{char message[1024];}`；`m_server` / `m_relay` 是编译脚本（`cc -o btserver btserver.c bt_svc.c bt_xdr.c`），`btserver`/`btrelay` 是 Digital Unix/Alpha ECOFF 二进制（`strings` 可见 `"RPC Server at Digital Unix!"`）。生产侧对应 `bt_svr.pc` / `bt_server.pc`（用 `bt_data.h` 的 `0x41234567` 变体，7 过程版）。

`post/data.x` 与 `post/que.x` 是早期测试接口（分别只有 `RETURN_STR`、`ASYNC_POST`，程序号 `0x31234567` / `0x41234567` 与正式版冲突），`post/server.pc`、`post/sever.pc`（后者是 Oracle `emp_info` 示例）都是 rpcgen 练手代码。

**前端不直接调 RPC**：全库 PBL 未发现 `LIBRARY` / `RPCFUNC` 外部函数声明，PB 只走 Oracle 队列表与文件交换（`admgsm3/9` 的话费/托收文件进出、`admgsm5` 的 HLR 核查、`POST.PBL` 的 `gf_post_*`）。RPC 是 Unix 侧面向外部系统（短信/VMS/GMCC/银行）的独立入口。

---

## 七、PowerBuilder 前端

### 7.1 三套版本与演进（实测）

| | `sales/` | `gsm/sales/` | `mnvo/sales/` |
|---|---|---|---|
| 年代 | 1996-02 ~ 2000-11 | 2001-06 ~ 2003-01 | 2001-12 ~ 2003-01 |
| 文件 | 311（141 PBL / 132 PBD / 28 EXE） | 132（55 PBL + 55 PBD 严格配对） | 128（55 PBL） |
| 主程序 | `ADMIN.EXE`、`BMSUP.EXE`、`BATCALL.EXE` | `admgsm.exe`、`g_report.exe`、`gsm_ser.exe` | `admmvno.exe` |
| 驱动 | `OR7 ORACLE v7.x`，`@szdbs` | `O73 ORACLE 7.3`，`@stdbs`，8 网点 | `O73`，`@szgsm`，7 网点 |
| 内容 | 传呼机、租赁（`RENT_*`）、俱乐部（`CLUB*`）、`POST.PBL`（async_hook）、`CAP/EIS/PRIZE/DMS` | 重构后的 GSM 营业：admgsm1~9、`cs_s`、`cw_rep`、`gsm_6`、`gsm_tel`、`sms_msg` | 与 gsm 同名 55 库，**55 个库全部同名，但仅 2 个（`gsm_sett.pbl` / `gsm_buss.pbl`）MD5 完全相同、53 个有改写**（`gsm_1.pbl` 2.22→0.81MB） |

结论：**`sales` 是最老的寻呼全量版 → `gsm` 是 2001 年重构的移动业务版 → `mnvo` 是从 `gsm` 分出的虚拟运营商分支**（EXE 内嵌 PBD 列表几乎一致，仅把 `mvno_ad/ser/tel` 改名；`Bms.ini` 由 8 网点改 7 网点、主库由 `@stdbs` 改 `@szgsm`）。`gsm` 与 `mnvo` 的 55 个库全部同名（仅 2 个内容相同），与 `sales` 共 47 个同名库但无一内容相同。可按 gsm 为基线、mnvo 只保留 53 个差异库。

### 7.2 功能分组（对象名取自 PBL 明文）

| 组 | 代表库与对象 |
|---|---|
| 营业受理 | `gsm.pbl` (`w_gsm`/`w_gsm_adm`/`w_gsm_hk`)、`gsm_2.pbl` (`w_gsm_tran`)、`bms_s*.pbl` (`w_bms_login`/`w_bms_sales`/`dw_prepayin`)、`bms_acc.pbl` (`w_acc_sales`) |
| 收费/托收 | `admgsm3.pbl` (`w_gsm_settle_service_fee`/`w_read_hkdata`)、`admgsm9.pbl` (`w_gsm_autopay_outport`)、`gsm_4.pbl` (`dw_debit_note_new`)、`AUTOPAY.PBL` (`w_bank_autopay_read`) |
| 发票 | `invoice.pbl` (`w_invoice_in/out`)、`gsm_prn.pbl` (`w_print_inv`/`gf_money_upper`)、`gsm_set.pbl` (`w_print_again`)、`PRNINV.TXT` 套打模板 |
| 报表 | `g_rep1.pbl`、`gsm_rep/rep1.pbl`、`admgsm6.pbl` (`w_gsm_fee_distribution`)、`g_report.pbl` |
| SIM/号码 | `g_sim.pbl` (`w_mcw_simcard_in`)、`admgsm2.pbl` (`w_gsm_num_create`/`w_choose_gsm_no_fee`)、`gsm_3.pbl` |
| 客服/投诉 | `gsm_cs1.pbl` (`w_gsm_input_compl`)、`gsm_cs3/5.pbl`、`gsm_cs7.pbl` (`dw_gsm_inter_roam_price`)、`cs_s.pbl` |
| 库存 | `gsmsto.pbl`、`gsmsto1.pbl`、`sto_prn/rep.pbl`、`STOMGR.PBL` |
| 系统/权限 | `admgsm1.pbl` (`admgsm.apl`/`m_admmain`)、`admgsm7.pbl` (`d_user_level_mgr`)、`bmsfunc.pbl` (`gf_init_sys`/`gf_user_module`)、`dddw.pbl`（132 个下拉 DW）、`SYSADMIN.PBL` |
| 状态与停开机 | `w_gsm_debit_stop_mobile`、`dw_stop_gsm`（报停/欠费半停/欠费全停/被销号）、`w_gsm_modify_cust_info`、`w_cdma_modify_cust_info` |

### 7.3 连接方式与外部设备

- `BMS.INI` 的 `[Item]` 列出各网点 TNS 别名：`@szdbs`(深圳)、`@gzdbs`(广州)、`@hzdbs`(惠州)、`@zsdbs`(中山)、`@dgdbs`(东莞)、`@fsdbs`(佛山)、`@stdbs`(汕头)、`@szgsm`、`@zjdbs`(备份)。`sqlnet.log` 泄露内网 `192.168.105.38:1521/1526`、SID `szgsmbak` 及 ORA-12154/12505 排障记录。
- `MSCOMM32.OCX` 仅 `gsm_2.pbl` 使用：`CommPort=1`、`Settings="1200,N,8,1"`、`Output=chr(27)+"[/ 2"`，上下文是"第二次输入密码" → **串口密码键盘/读卡器**，不是 Modem。
- 发票：`DOSPRMPT.BAT` = `type prninv.txt > prn`，`PRINT_NO.BAT` = `type pagnoprn.txt > lpt1`，`print.ini` 硬编码纸长（1140/1010）；`注册.txt` = `regsvr32 prn1.ocx`。
- 升级/备份：`AUTOEXEC.BAT` 从 A: 软盘覆盖 `bms.ini` 与 `bmsfunc.pbd`；`UPGRADE.BAT` = `ftp -s :test.txt 192.168.105.11`；`BACKUP.BAT` 用 `xcopy` 备份网络盘 PBL/SQL/网站。

### 7.4 `gzsto/` 广州货物供销系统

10 个 PBL + `depot.ini`（`@gzdbs`，`LogId=bms` / `LogPass=__SET_AT_DEPLOY__`）：`basectl/second` 祖先控件、`func`（`gf_get_new_sto_tranid`、`gf_connect_with_bms`「第二次连接数据库」）、`plan`（`GZSTO_PLAN_MAS/DET` 配送计划）、`stock`（`w_in_stock_ancestor`、机身号起止、`STO_MAS/GZSTO_TRAN_DET`）、`query`、`report`、`system`（`GZSTO_CODE/GZSTO_GOODS`）、`ddlb`（品牌机型下拉）、`depot`（主程序）。是独立于 BMS 主库的一套小型进销存。

---

## 八、版本演进与"以哪份为准"

| 层 | 建议基线 | 理由 |
|---|---|---|
| 后台投递 | `post/post.pc`（主通道）+ `post/post_mupp.pc`（二代 MUPP） | 两者是不同物理通道，都需保留；`post1/post2/postnew/postbak/oldpost/post.pc.new` 归档 |
| 队列契约 | `post/post_tran.sql` | 唯一带 `dbms_lock.sleep(1)` 与较完整超时语义的版本；但**必须先仲裁十余份副本的行为差异**（见第十章）再定基线 |
| 报文构造 | `post/sp_async.sql` + `sp_build_*` | 844 行、最完整；`sp_async_bpgsm.sql` 为 BP+GSM 合一分支 |
| RPC 服务 | `rpc/server.pc` + `rpc/data.x` | 7 过程最终版；`.0223/.0807/.0908` 为日期备份 |
| 前端 | `gsm/sales/`（55 PBL+PBD 配对、PB6 运行库齐全） | 时间最新、结构最规整；`mnvo` 仅留 53 个差异库；`sales` 作为寻呼时代全量归档 |
| 库存 | `gzsto/` | 独立系统，单独保留 |

`rpc/` 目录不是第二套系统：`proc.mk` 与 `post/proc.mk` 仅 `SAMPLES` 列表差一个 `scanroam`，21 个同名文件多为逐字节相同的 SQL 副本，`rpc/` 更像开发者的工作区/测试区。

---

## 九、技术栈与运行环境

| 层 | 技术 |
|---|---|
| 前台 | PowerBuilder 6（`pbvm60.dll`、`pbdwe60.dll`、`pbo7360.dll` 等）、Windows 9x/NT、MSCOMM32.OCX、LPT1 套打 |
| 数据库 | Oracle 7.x / 7.3、SQL*Net TNS（`@szdbs` 等）、PL/SQL 存储过程、dblink（`__SET_AT_DEPLOY__@szdbs`、`sz_pro@sz_link`）、`dbms_lock`、`dbms_sql` |
| 后台 | Pro*C 2.0（`proc.mk` 头标注 `94/09/30`）、ANSI C、`curses` 字符屏、System V 共享内存/消息队列（`scr_mem.h`、`sys/msg.h`）、信号 `SIGALRM/SIGINT` |
| 通信 | RS232 `async_hook`（9600,8N1）、MUPP over TCP 5001/5007、ONC RPC / XDR / portmapper、rpcgen |
| 服务器 | Digital Unix / OSF/1 Alpha（可执行文件魔数 `0x0183` ECOFF）、SCO Unix 风格 termio、`/dev/szts*` 串口 |
| 构建 | `post/plmake`（`proc SQLCHECK=FULL USERID=__SET_AT_DEPLOY__ iname=$1.pc` + `make -f …/proc.mk`）、`rpc/bt/m_server`、`m_relay` |
| 编码 | 中文配置/注释为 **GBK/GB18030**，`inter.doc` 正文为 **Big5**，SQL/C 多为 ASCII |

现代环境基本无法直接编译：依赖 Oracle 7 客户端库、32 位 PB6、Alpha 二进制与专用串口硬件。**归档与可检索性优先于可运行性。**

---

## 十、代码质量与技术债

### 10.1 安全（最需要先处理）

- **明文口令遍地**：`post/plmake` 的 `__SET_AT_DEPLOY__`；`post/post.pc`、`rpc/server.pc`、`btserver.pc`、`bt_svr.pc` 的 `__SET_AT_DEPLOY__`；`rpc/back_proc.pc` 的 `__SET_AT_DEPLOY__`；`rpc/run_sql.pc` 的 `__SET_AT_DEPLOY__`；`rpc/sever.pc` 与 `proc.mk` 的 `__SET_AT_DEPLOY__`；`post/c_sp_pbdw.sql` 的 `connect __SET_AT_DEPLOY__;`；`gzsto/depot.ini` 的 `LogPass=__SET_AT_DEPLOY__`；`post/post_mupp.ini` 明文 `__SET_AT_DEPLOY__`。`rpc/run_sql.log` 甚至留下 `sqlplus __SET_AT_DEPLOY__ @hello`，`hello.log` 打印过口令列。
- **零鉴权**：`rpc/data_svc.c`、`bt/bt_svc.c` 只按 `rq_proc` 分派，从不校验 `rq_cred` 或来源 IP；`pmap_unset` + `svc_register` 向网络公开注册，任意主机可调用写库过程。
- **命令注入 / 任意 SQL**：`rpc/run_sql.pc` 把 `argv[1]` 拼进 `nohup sqlplus … @<file>` 后 `system()`；`post/post.pc: proc_act()`、`rpc/timer.c`、`back_proc.pc` 同样 `system()` 执行配置里的命令；`rpc/any.sql` 的 `anysql(s1 varchar2)` 用 `dbms_sql.parse` 执行任意 SQL。
- **缓冲区溢出**：`rpc/server.pc` 声明 `in_ptr[313]` 却按 200/312 字节 `memcpy` 且部分路径不补 `'\0'`；`bt_svr.pc` 的 `[311]`、`btserver.pc` 的 `memcpy(out_ptr,(*in+15),25)` 越界读；`run_sql.pc` 的 `tmp[80]` 接收 500 字节命令、`SqlFileName[40]` 直接 `strcpy(argv[1])`；`fread.c` 的 `char *fname` 未分配即 `strcpy`；`clnt.c` 先解引用 `*result` 再判 NULL。
- **报文明文携带密码**：`inter.doc` 与 `Hook_Acc` 的 `in_pag/out_pag/roam_pwd` 均为明文；`post/scan.txt`、`scan_n.txt`、`PRNINV.TXT` 含真实客户姓名、地址、手机号、金额，归档时需脱敏。

### 10.2 并发与正确性

- `post_tran` 抢占 `POSTDATA` 槽位时只按 `readflag='Y'` 筛选，**无 `FOR UPDATE` / `SELECT … FOR UPDATE NOWAIT`**，多前台并发可能抢到同一 rowid；`proc.sql`、`setpost.sql` 预置 60 个固定槽。
- 十余份 `post_tran` 实现行为冲突：`post/post_tran.sql` 在 W/M 超时后**返回 `'00'` 假成功**，`cre_post.sql` 返回 `'88'`；`cre_post.sql` 的等待循环无 sleep 忙等；`c_post2.sql` 误用 IN 参数 `v_respcode` 判断，可能死循环。
- 事务粒度混乱：循环内逐条 `COMMIT`（`sp_scan.sql`、`bat_post.sql`），全目录 SQL 仅 `sp_async.sql` 有 1 处 `ROLLBACK`；`WHEN OTHERS` 普遍吞异常。
- 定长报文极脆弱：`sp_async.sql` 拼 546 字节，`sp_check.sql` 按硬编码偏移解析；`CONTENT` 列宽在各版本为 455/500/540/600 不等，改一处即整体错位。
- 已发现的语法/拼写错误：`lgpost.sql` 缺 `AND`；`bat_post_custsign.sql` / `bat_post_modify.sql` 把 `net_plan` 写成 `net_pan`；`alter_post.sql` 误用 `alter procedure … compile`；`set_post.sql` 两次 `CREATE TABLE POSTDATA` 且列数不符；`setpost2.sql` 建表缺逗号。
- 大量注释掉的活逻辑与硬编码特例：`sp_postm.sql` 的 `roam_plan` 段、`sp_async.sql` 的广东全省/中港标识段、`sms_post.sql` 的欢迎短信段、`sp_async.sql` 写死的 `('A','229138')` / `('C','886689')` 特例、`sp_postc.sql` 的公共地址码黑名单、`c_roam_plan.sql` 写死的台号、`sms_post.sql` 写死的 `+8613800755500`。

### 10.3 可维护性

- 同一函数十余份副本、同一程序 8 个版本、三套前端并存且无版本号；`post/` 里 `post / post_str / post_q / src / out1 / File / name` 等文件是编译产物、空文件或随手笔记，与源码混放。
- `sales/` 混入个人名/临时库：`ROBERT.PBL`、`DIG_1BAK.PBL`、`TEMP.PBL`、`TEMP_1.PBL`、`TEST.PBL`、`NEW_DATA.PBL`、`PRIZE.PBL`；5 个孤儿 PBD（`BMS_6/17/18`、`S`、`S18`）无对应源码，14 个 PBL 无 PBD，若干 4096 字节空壳库（`ADMIN12`、`SALE_AD2/3/5`、`EIS_1`）。
- PBL 与 PBD 时间戳/大小错配（PBL 1999-11 vs PBD 2000-04），无法确认哪份 PBD 对应哪份源码。
- 全局 `static in_ptr/out_ptr` 非线程安全；`signal` + `system` + `sleep` 混用；错误信息只投到 curses 屏，缺乏持久化告警。
- 文档几乎为零：唯一的 `inter.doc` 是 Big5 的 Word6 OLE2（内嵌 Visio），其余知识全靠源码注释与 `scan*.txt` 这类排障残片。

---

## 十一、史料价值

- **署名与时间线**：`post/alarm.pc`「Created by: Pony Ma / Last modified: 96.01.04」；`post/post.h`、`post_ctc.h`「Pony + 96.12.30 add roam_ch/roam_start/roam_end」；`post/postbak.pc`「pony mask !」；`rpc/back_proc.pc`「web report pony+ 97.05.20」「pony+ 97.06.06」；`rpc/bt/btserver.c`、`btrelay.c`「Pony Ma 98.07.24」；`rpc/run_sql.pc`「Author: Jonson, Created: Jan 15, 1999」。此处仅陈述代码内署名事实，未做外部身份核验。
- **业务史切片**：`PRNINV.TXT` 是一张 2000-01 的真实发票套打样本（￥1,239.92、声讯费/滞纳金/功能费/话费优惠、工号 SZ000222133、"润迅维修中心"广告语）；`Bms.ini` 记录深圳/广州/惠州/中山/东莞/佛山/汕头 8 个网点；`hk_station.txt`、`scan_dc/dp.txt` 是 1996 年真实对账数据；`rpc/inter.doc` 是当年 BMS↔Stratus 接口规范。
- **技术史切片**：完整呈现了"数据库表当消息队列 → 串口前置机 → 寻呼交换机"这一前互联网时代的典型集成范式，以及后来向 TCP/MUPP、ONC RPC、GSM/GMCC 演进的过渡形态。

---

## 十二、整理建议

### 12.1 目标结构（已生成，不动原件）

本次已按下列结构生成同级目录 `bms_整理/`，共复制 527 个文件、跳过 380 个；原始 `bms/` 的 906 个文件保持只读：

```
bms_整理/
├── 00_总览/          分析报告、系统架构、版本时间线、脱敏清单、归档清单、BASELINE.sha256
├── 01_源码_最新/     backend/post（6 份手写 Pro*C + 头文件）、backend/rpc（含 bt/）、
│                     frontend/gsm（55 PBL）、frontend/mnvo_diff（53 PBL）、gzsto（10 PBL）
├── 02_数据库/        ddl(22)、proc_queue(1 基线)、proc_business(31)、batch(7)、queries(28)
├── 03_文档/          inter.doc、post_src 原始注释稿、界面素材(70)
├── 04_配置与部署/    post.ini 系列、Bms.ini、act.ini、BAT、proc.mk、plmake、rebuild_baseline.py
├── 90_历史归档/      queue_variants(16)、post_variants、rpc_backups、sales_legacy_pbl(141)
└── 99_编译产物与噪声/ 仅说明文件；.o/.exe/.pbd/.dll/core/日志/Thumbs.db 不入库
```

重建方式：`python bms_整理/04_配置与部署/rebuild_baseline.py`（可重复执行，只写归档目录）。
（11-14 后该脚本已废弃并移入 `../90_历史归档/构建脚本_已废弃/`，其 SRC/DST 指向已不存在的 `bms/`、`bms_整理/`。）
所有文本源码/配置已做字节级脱敏（保留 GBK 原编码）；含真实客户信息的生产样本
（`scan*.txt`、`PRNINV.TXT`、`sqlnet.log` 等）不纳入副本，仅在 `00_总览/归档清单.md` 登记原路径。

### 12.2 去重与清理清单（建议先备份再执行）

1. 删除 11 个 0 字节空文件与 `rpc/tmpa*.cud/.cod`（Pro*C 临时文件）。
2. `post/` ↔ `rpc/` 的 9 个同名同内容 SQL/文档只留一份，另一份改为说明文件。
3. 队列契约的 16 份 SQL 集中到 `90_历史归档/queue_variants/`，**先人工仲裁超时返回值差异**，再指定 `post_tran.sql` 为基线。
4. `gsm/sales` 与 `mnvo/sales` 的 2 个内容相同 PBL、7 个运行库 DLL 只留一份；`mnvo` 保留 53 个差异库。
5. `.o`、`.exe`、`.pbd`、`.dll`、`core`、`.log`、`Thumbs.db`、`desktop.ini` 不纳入版本库（但 `pbdwe60.dll` 等 PB6 运行库若目标是"可运行"则需单独归档）。
6. 所有含口令/客户资料的文件在归档副本中脱敏；`scan*.txt`、`PRNINV.TXT`、`sqlnet.log`、`hello.log` 需逐项复核。

### 12.3 若目标是"复活/维护"

按优先级：① 先固化数据字典（`t.sql` + `c_post*.sql` + `setpost.sql` 的 30 余张表）与 `CONTENT` 报文布局表；② 用一份可执行的 `post_tran` 规格说明替换十余份副本；③ 把 RS232 `async_hook` 封装成可 mock 的接口层，用 `POSTDATA` 回放 1996–1999 的历史样本做回归；④ 前端 PBL 用 PB6/PB9 或反编译工具导出 PowerScript 到文本再入库；⑤ RPC 层若要保留，必须补鉴权、定长边界检查并用 XDR 显式长度，否则不要暴露在网络上。

---

## 十三、关键文件速查

| 想了解 | 看这些文件 |
|---|---|
| 系统到底做什么 | `post/src`（post.pc 的原始注释稿）、`post/inter.doc`、`rpc/inter.doc` |
| 队列契约 | `post/post_tran.sql`、`post/setpost.sql`、`post/proc.sql`、`post/post_mupp.sql` |
| 串口协议 | `post/post.h`（结构/常量）、`post/post.pc`（`hook_tran` / `send_pack` / `process_cs` / `init_para`） |
| 二代 MUPP | `post/post_mupp.h`、`post/post_mupp.pc`、`post/post_mupp.ini`、`post/post_mupp.ips` |
| 报文拼装与稽核 | `post/sp_async.sql`、`post/sp_check.sql`、`post/sp_scan.sql`、`post/sp_stnid.sql` |
| 开户/改/删/寻呼 | `post/sp_postw.sql`、`sp_postm.sql`、`sp_postd.sql`、`sp_postp.sql`、`sp_postc.sql` |
| 批量作业 | `post/bat_*.sql`、`rpc/back_proc.pc`、`rpc/action.ini`、`post/action.ini` |
| RPC 接口 | `rpc/data.x`、`rpc/server.pc`、`rpc/bt/bt.x`、`rpc/bt/btserver.c` |
| 前台业务 | `gsm/sales/*.pbl`（窗口 `w_*`、数据窗口 `d_*/dw_*`）、`sales/POST.PBL`、`sales/BMS.INI` |
| 部署 | `post/post.ini`、`post/plmake`、`sales/*.BAT`、`gsm/sales/Bms.ini`、`gzsto/depot.ini` |
| 史料 | `post/alarm.pc`、`post/post.h`、`rpc/bt/btserver.c`、`sales/PRNINV.TXT`、`post/scan_n.txt` |

---

*本报告基于对 906 个文件的只读盘点、约 3.9 万行可读源码、全部 SQL 脚本、PBL/PBD 二进制对象名提取、以及 `inter.doc` 正文解析。所有原始文件未做任何修改。*
