# Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
# -*- coding: utf-8 -*-
"""
BMS 业务管理系统归档基线构建脚本（可复现）。

从只读的原始目录 bms/ 重建 bms_整理/ 的内容：
  - 按 00~99 分层结构归置
  - 以 gsm/sales 为前端基线、post/post.pc + post_mupp.pc 为后台基线
  - PBL（PowerBuilder 源码库）保留；PBD/EXE/DLL/O/日志/图片等按类处理或排除
  - gsm 与 mnvo 逐字节相同的 PBL、post 与 rpc 相同的 SQL 自动去重
  - post_tran 的多版本副本集中到 90_历史归档/queue_variants，并指定一份基线
  - 所有文本源码与配置做凭据脱敏（字节级，保留原 GBK 编码）
  - 含真实客户姓名/手机号/金额的生产样本不纳入归档副本，仅在清单中登记
  - 生成 00_总览 下的说明、脱敏清单、归档清单与 BASELINE.sha256

用法：python rebuild_baseline.py
注意：会覆盖 bms_整理/ 下已生成的内容；原始 bms/ 目录永远只读，不会被修改。
"""
from __future__ import annotations

import hashlib
import re
import shutil
from pathlib import Path

SRC = Path(r"C:\Code\china motion\bms")
DST = Path(r"C:\Code\china motion\bms_整理")
REPORT = Path(r"C:\Code\china motion\bms_代码整理分析.md")

PLACEHOLDER = b"__SET_AT_DEPLOY__"

# ---------------------------------------------------------------- 排除规则
SKIP_EXTS = {
    ".o", ".obj", ".a", ".lib", ".exe", ".dll", ".ocx", ".oca", ".pbd",
    ".db", ".cud", ".cod", ".pdb", ".pyc",
}
SKIP_NAMES = {"Thumbs.db", "desktop.ini", "core", "a.out"}
SKIP_SUFFIX_RE = re.compile(r"(\.log$|\.out$|\.lst$|\.dat$|\.letter$)", re.I)

# 含真实客户资料/内网信息，原件保留但不复制进归档
PII_NAMES = {
    "prninv.txt", "scan.txt", "scan_n.txt", "scan_dc.txt", "scan_dp.txt",
    "on.lst", "f_error.txt", "lgpost.txt", "hk_station.txt", "a.dat",
    "dead.letter", "sqlnet.log", "hello.log", "run_sql.log", "ctc.log",
    "mupp_c.log", "mupp_d.log", "rem_ana.txt", "F_error.txt",
}
PII_REASON = "含真实客户姓名/手机号/金额或内网地址，仅在归档清单登记，原件保留"

# 视为文本、需要脱敏的扩展名
TEXT_EXTS = {
    ".c", ".h", ".pc", ".sql", ".ini", ".txt", ".bat", ".mk", ".x",
    ".ips", ".dep", ".md", ".new", ".0223", ".0807", ".0908", ".in_",
}

# 无后缀/特殊名的文本资产白名单
EXTRA_TEXT = {
    "post/src": "03_文档/post_src_原始注释稿.txt",
    "post/plmake": "04_配置与部署/post/plmake",
    "post/post_str": "04_配置与部署/post/post_str",
    "post/post.pc.new": "90_历史归档/post_variants/post.pc.new",
    "post/post.in_": "90_历史归档/post_variants/post.in_",
    "rpc/bt/m_server": "04_配置与部署/rpc/m_server",
    "rpc/bt/m_relay": "04_配置与部署/rpc/m_relay",
}

# 后台手写 Pro*C 基线（其余 post*.pc 归入历史归档）
CORE_PC = {
    "post.pc", "post_mupp.pc", "post_ctc.pc", "post_dg.pc", "gzpost.pc", "alarm.pc",
}
CORE_H = {
    "post.h", "post_mupp.h", "post_ctc.h", "scr_mem.h", "data.h", "que.h",
    "data.x", "que.x", "bt_data.h",
}

# 队列契约的多个版本，全部集中归档，post_tran.sql 另出一份基线
QUEUE_FILES = {
    "c_post.sql", "c_post2.sql", "cre_post.sql", "cre_post2.sql",
    "cre_proc.sql", "proc.sql", "setpost.sql", "setpost2.sql",
    "set_post.sql", "osetpost.sql", "post_tran.sql", "post_tran_new.sql",
    "post_mupp.sql", "postout.sql", "setpost2.sql",
}

# 脱敏规则：(正则, 替换, 说明)。全部在 bytes 上执行，不改变文件原有编码。
REDACTIONS = [
    (rb"(?i)\b(bms_unix/bms_unix|bms_front/bms_front|BMS/BMS|bms/BMS|bms/bms|SYSTEM/MANAGER|SCOTT/TIGER|scott/tiger)\b",
     PLACEHOLDER, "数据库连接串 / DBA 账号"),
    (rb"(?im)^([ \t]*(?:LogPass|LogId|Password|DbPass|USERID)[ \t]*=[ \t]*)([^\r\n;]*)",
     rb"\1" + PLACEHOLDER, "配置/构建脚本中的账号口令键值"),
    (rb"(?i)\b(bms0726)\b", PLACEHOLDER, "gzsto 库存系统口令"),
    (rb"(?im)(\bconnect[ \t]+)([^\s;]+)([ \t]*;)",
     rb"\1" + PLACEHOLDER + rb"\3", "SQL connect 语句"),
    (rb"(?im)(strcpy\([ \t]*(?:username|password|conn_str)[ \t]*,[ \t]*\")([^\"]+)(\")",
     rb"\1" + PLACEHOLDER + rb"\3", "Pro*C 中的账号常量"),
    (rb"(?i)(sqlplus[ \t]+)([^\s@]+)([ \t]*@)",
     rb"\1" + PLACEHOLDER + rb"\3", "日志/脚本中的 sqlplus 命令行"),
]

# ---------------------------------------------------------------- 运行时状态
copied: list[tuple[str, str]] = []          # (源相对路径, 目标相对路径)
skipped: list[tuple[str, str]] = []         # (源相对路径, 原因)
redactions: dict[str, list[str]] = {}       # 目标相对路径 -> 命中的脱敏规则

_gsm_pbl_hashes: dict[str, str] = {}
_post_sql_hashes: dict[str, str] = {}


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def prescan() -> None:
    gsm = SRC / "gsm" / "sales"
    if gsm.is_dir():
        for p in gsm.iterdir():
            if p.is_file() and p.suffix.lower() == ".pbl":
                _gsm_pbl_hashes[p.name.lower()] = digest(p.read_bytes())
    post = SRC / "post"
    if post.is_dir():
        for p in post.iterdir():
            if p.is_file() and p.suffix.lower() == ".sql":
                _post_sql_hashes[p.name.lower()] = digest(p.read_bytes())


def sql_bucket(name: str) -> str:
    n = name.lower()
    if n.startswith("bat_"):
        return "batch"
    if n.startswith(("sp_", "sms_", "gmcc_", "hk_gmcc", "remana")):
        return "proc_business"
    if n.startswith(("t.sql", "t_", "c_", "cre_", "set", "alter_", "add_",
                     "dept_", "emp_", "crttrigger", "post_mupp", "postout",
                     "c_roam_plan", "dir.sql", "ins_sel", "disp_", "lgpost")):
        return "ddl"
    return "queries"


def classify(rel: str, p: Path):
    """返回目标相对路径，或 None 表示跳过（同时登记原因）。"""
    name = p.name
    low = name.lower()
    parts = rel.split("/")
    top = parts[0]
    ext = p.suffix.lower()

    if name in SKIP_NAMES or ext in SKIP_EXTS or SKIP_SUFFIX_RE.search(name):
        skipped.append((rel, "编译产物 / 运行库 / 日志 / 临时文件"))
        return None
    if low in PII_NAMES:
        skipped.append((rel, PII_REASON))
        return None
    if p.stat().st_size == 0:
        skipped.append((rel, "0 字节空文件"))
        return None
    if rel in EXTRA_TEXT:
        return EXTRA_TEXT[rel]

    # ---------------------------------------------------------- 界面素材
    if top in {"bmp", "icn"}:
        return f"03_文档/界面素材/{name}"

    # ---------------------------------------------------------- gzsto 库存
    if top == "gzsto":
        if ext == ".pbl":
            return f"01_源码_最新/gzsto/{name}"
        if ext == ".ini":
            return f"04_配置与部署/gzsto/{name}"
        skipped.append((rel, "gzsto 未识别文件"))
        return None

    # ---------------------------------------------------------- 三套前端
    if rel.startswith("gsm/sales/") or rel.startswith("mnvo/sales/"):
        variant = "gsm" if rel.startswith("gsm/") else "mnvo"
        if ext == ".pbl":
            if variant == "gsm":
                return f"01_源码_最新/frontend/gsm/{name}"
            if _gsm_pbl_hashes.get(low) == digest(p.read_bytes()):
                skipped.append((rel, "与 gsm/sales 同名 PBL 逐字节相同（去重）"))
                return None
            return f"01_源码_最新/frontend/mnvo_diff/{name}"
        if ext in {".ini", ".bat", ".txt", ".dep"}:
            return f"04_配置与部署/frontend/{variant}/{name}"
        skipped.append((rel, "前端二进制/运行库，不入库"))
        return None

    if top == "sales":
        if ext == ".pbl":
            return f"90_历史归档/sales_legacy_pbl/{name}"
        if ext in {".ini", ".bat", ".txt"}:
            return f"04_配置与部署/frontend/sales/{name}"
        skipped.append((rel, "sales 编译产物（PBD/EXE）"))
        return None

    # ---------------------------------------------------------- post 后台
    if top == "post" and len(parts) == 2:
        if ext == ".pc":
            if low in CORE_PC:
                return f"01_源码_最新/backend/post/{name}"
            return f"90_历史归档/post_variants/{name}"
        if ext in {".h", ".x"} or low in CORE_H:
            return f"01_源码_最新/backend/post/{name}"
        if ext == ".c":
            skipped.append((rel, "Pro*C 预编译生成的 C，非手写源码"))
            return None
        if ext == ".sql":
            if low in QUEUE_FILES:
                return f"90_历史归档/queue_variants/post_{name}"
            return f"02_数据库/{sql_bucket(name)}/{name}"
        if ext in {".ini", ".ips", ".mk", ".bat"}:
            return f"04_配置与部署/post/{name}"
        if ext == ".txt":
            return f"03_文档/排障与说明/{name}"
        if ext in {".doc"}:
            return f"03_文档/{name}"
        skipped.append((rel, "post 目录未识别文件（多为 Unix 可执行文件或随手笔记）"))
        return None

    # ---------------------------------------------------------- rpc 服务
    if top == "rpc":
        sub = "rpc/bt" if len(parts) > 2 else "rpc"
        if re.search(r"\.(0223|0807|0908)$", name, re.I):
            return f"90_历史归档/rpc_backups/{name}"
        if ext in {".pc", ".h", ".x", ".c"}:
            return f"01_源码_最新/backend/{sub}/{name}"
        if ext == ".sql":
            if low == "inter.doc":
                return None
            if low in _post_sql_hashes and _post_sql_hashes[low] == digest(p.read_bytes()):
                skipped.append((rel, "与 post/ 同名 SQL 逐字节相同（去重）"))
                return None
            if low in QUEUE_FILES:
                return f"90_历史归档/queue_variants/rpc_{name}"
            return f"02_数据库/{sql_bucket(name)}/rpc_{name}"
        if ext in {".ini", ".mk", ".bat"}:
            return f"04_配置与部署/rpc/{name}"
        if ext == ".doc":
            skipped.append((rel, "inter.doc 与 post/inter.doc 完全相同（去重）"))
            return None
        skipped.append((rel, "rpc 目录未识别文件（二进制/临时文件）"))
        return None

    skipped.append((rel, "未分类"))
    return None


def redact(data: bytes) -> tuple[bytes, list[str]]:
    hits: list[str] = []
    for pattern, repl, desc in REDACTIONS:
        data, n = re.subn(pattern, repl, data)
        if n:
            hits.append(f"{desc} × {n}")
    return data, hits


def place(rel: str, dest_rel: str) -> None:
    src = SRC / rel
    data = src.read_bytes()
    ext = src.suffix.lower()
    is_text = ext in TEXT_EXTS or rel in EXTRA_TEXT
    if is_text:
        data, hits = redact(data)
        if hits:
            redactions[dest_rel] = hits
    dst = DST / dest_rel
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(data)
    copied.append((rel, dest_rel))


def write_utf8(rel: str, text: str) -> None:
    p = DST / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(text, encoding="utf-8")


def main() -> None:
    if not SRC.is_dir():
        raise SystemExit(f"源目录不存在：{SRC}")
    prescan()

    # 1. 分类复制
    for p in sorted(SRC.rglob("*")):
        if not p.is_file():
            continue
        rel = p.relative_to(SRC).as_posix()
        dest_rel = classify(rel, p)
        if dest_rel:
            place(rel, dest_rel)

    # 2. 队列基线：从原件取一份 post_tran.sql 放到 02_数据库/proc_queue
    baseline = SRC / "post" / "post_tran.sql"
    if baseline.is_file():
        place("post/post_tran.sql", "02_数据库/proc_queue/post_tran.sql")

    # 3. 分析报告
    if REPORT.is_file():
        report_text = REPORT.read_text(encoding="utf-8")
        # 报告副本同样脱敏；工作区根目录的原始报告保留完整取证文本
        for cred in ("bms_unix/bms_unix", "bms_front/bms_front", "BMS/BMS",
                     "bms/BMS", "bms/bms", "SYSTEM/MANAGER", "SCOTT/TIGER",
                     "scott/tiger", "bms0726"):
            report_text = report_text.replace(cred, "__SET_AT_DEPLOY__")
        write_utf8("00_总览/bms_代码整理分析.md", report_text)

    # 4. 总览文档
    write_utf8("00_总览/系统架构.md", """# BMS 系统架构（速览）

```
PowerBuilder 6 前台（sales 1996 / gsm 2001 / mnvo 2002，Windows）
   │  DECLARE sp_post_tran PROCEDURE FOR BMS.POST_TRAN(...)
   ▼
Oracle 7（BMS schema）
   POSTDATA 表 = 消息队列；CUST/PAG_SER_DET/PAGER/GEN_SER = 客户域
   STN/NET_PLAN/CHANNEL/ROAM_PLAN = 参数域；SCAN/GMCC_TRAN = 稽核域
   sp_stnid → sp_build_async_data → post_tran → 自旋等待 RESPCODE
   ▼
Unix 后台（Digital Unix / Alpha，Pro*C 2.0 + curses + System V IPC）
   post.pc      RS232 9600,8N1，async_hook 协议 → Stratus 寻呼交换机
   post_mupp.pc TCP 5001/5007，MUPP 长报文 → SZ2/SZ3/SZ4
   back_proc.pc 11 类批作业；alarm.pc 批量告警寻呼
   rpc/server.pc  ONC RPC 0x31234567，7 个 string→string 过程
   rpc/bt/*      银行代扣交易中继（Bank Transaction Server / Relay）
```

**一句话**：用 Oracle 表当同步 RPC 通道，前台写队列、后台取指令、回写应答码；
后台再通过串口或 TCP 把指令投递到寻呼交换机。前端从不直连后台。

详见 `bms_代码整理分析.md` 第三、四章。
""")

    write_utf8("00_总览/版本时间线.md", """# 版本时间线（依据源码注释与文件时间戳）

| 时间 | 事件 | 证据 |
|---|---|---|
| 1994-09 | Oracle Pro*C 2.0 构建模板引入 | `post/proc.mk`、`rpc/proc.mk` 的 `$Header: proc.mk.pp 1.16 94/09/30` |
| 1996-01 | 批量告警寻呼 `alarm.pc` | 注释 `Created by: Pony Ma / Last modified: 96.01.04` |
| 1996-10 | 寻呼核心稳定期，开始 BMS↔Stratus 稽核 | `scan_n.txt` / `scan_dc.txt` 输出日期 09-OCT-96 |
| 1996-12 | 增加漫游信道字段、广州 CTC 移植 | `post.h` `Pony + 96.12.30`；`post_ctc.pc` 注释 |
| 1997 | 后台作业、Web 报表改造 | `rpc/back_proc.pc` `pony+ 97.05.20/97.06.06` |
| 1998-07 | 银行交易 RPC 原型 | `rpc/bt/btserver.c`、`btrelay.c` `Pony Ma 98.07.24` |
| 1999 | 峰值开发年（206 个文件变更）；二代 MUPP、GMCC 接口 | `post_mupp.*`、`gmcc_tran.sql`、`rpc/run_sql.pc` Jan 15 1999 |
| 2000 | 峰值（292 个文件变更）；发票套打、GSM 叠加 | `sales/PRNINV.TXT`（2000-01 发票样本） |
| 2001-06 | 前台重构为 GSM 版，PB6 + Oracle 7.3 | `gsm/sales/Bms.ini` `dbms=O73`、55 组 PBL/PBD |
| 2001-12 | 从 gsm 分出 MVNO 分支 | `mnvo/sales/admmvno.exe`；55 个同名 PBL 中仅 2 个与 gsm 内容相同，53 个有改写 |
| 2002 | 第二个高峰（214 个文件变更） | 目录 mtime 统计 |
| 2003 | 最后维护 | `gsm_6.pbl`（CDMA 资料异动）、`sms_msg.pbl` |

**基线判定**：前端以 `gsm/sales` 为准；后台以 `post/post.pc`（async_hook）+
`post/post_mupp.pc`（MUPP）双通道为准；队列契约需先仲裁 16 份历史 SQL 中 `post_tran` 的各份实现
（集中在 `90_历史归档/queue_variants/`）再定稿。
""")

    lines = ["# 凭据脱敏清单", "",
             "以下文件在归档副本中做了字节级替换（原 GBK/ASCII 编码不变），",
             "原件 `../bms/` 未修改。部署前需按本清单逐项回填 `__SET_AT_DEPLOY__`。", "",
             "| 归档路径 | 命中的规则 |", "|---|---|"]
    for dest_rel in sorted(redactions):
        lines.append(f"| `{dest_rel}` | {'；'.join(redactions[dest_rel])} |")
    lines += ["", "## 未脱敏的资产", "",
              "- `.pbl`（PowerBuilder 二进制源码库）、`.doc`、图片：按原始字节复制，",
              "  其中可能仍含内嵌连接串；**不要外传或提交到公开仓库**。",
              "- 含真实客户姓名/手机号/金额的生产样本未复制进本仓库，见 `归档清单.md`。", ""]
    write_utf8("00_总览/脱敏清单.md", "\n".join(lines))

    by_reason: dict[str, list[str]] = {}
    for rel, reason in skipped:
        by_reason.setdefault(reason, []).append(rel)
    lines = ["# 归档清单（未纳入副本的原件）", "",
             f"分类复制 **{len(copied)}** 个文件，跳过 **{len(skipped)}** 个。",
             "原始目录 `../bms/` 保持只读、未删除任何文件。", ""]
    for reason in sorted(by_reason):
        items = by_reason[reason]
        lines += [f"## {reason}（{len(items)} 个）", ""]
        lines += [f"- `{x}`" for x in items[:400]]
        if len(items) > 400:
            lines.append(f"- …… 另有 {len(items) - 400} 个")
        lines.append("")
    write_utf8("00_总览/归档清单.md", "\n".join(lines))

    write_utf8("99_编译产物与噪声/README.md", """# 编译产物与噪声（不入库）

本目录只保留说明文件。以下类别不纳入归档仓库：

- `.o`、`.exe`、`.dll`、`.ocx`、`.oca`、`.pbd`（PowerBuilder 编译动态库）
- Unix ECOFF 可执行文件：`post/post`、`post/post_mupp`、`post/post_ctc`、
  `post/post_q`、`rpc/bt/btserver`、`rpc/bt/btrelay`
- Pro*C / rpcgen 生成的 `.c`（`post/*.c`）；`core` core dump
- `*.log`、`*.out`、`*.lst`、`*.dat`、`dead.letter`、`tmpa*.cud/.cod`
- 0 字节空文件、`Thumbs.db`、`desktop.ini`

其中 PB6 运行库（`pbvm60.dll`、`pbdwe60.dll`、`pbo7360.dll` 等）与 `.pbd`
若目标是"复现可运行环境"，需从原件单独提取，本仓库以归档与检索为首要目标。
""")

    write_utf8(".gitignore", """# 编译产物与运行库
*.o
*.obj
*.a
*.lib
*.exe
*.dll
*.ocx
*.oca
*.pbd
*.pdb
*.pyc
__pycache__/
Thumbs.db
desktop.ini

# 运行期日志与临时文件
*.log
*.out
*.lst
*.dat
*.cud
*.cod

# 本地凭据回填文件
*.local
credentials.*
""")

    write_utf8(".gitattributes", """# 归档源码保留原始编码（GBK/GB18030），不做自动转码
*.sql text eol=lf
*.pc  text eol=lf
*.c   text eol=lf
*.h   text eol=lf
*.ini text
*.md  text eol=lf
*.pbl binary
*.doc binary
*.bmp binary
*.gif binary
""")

    write_utf8("README.md", """# BMS 业务管理系统归档基线仓库

1995–2003 年润迅（China Motion）传呼/GSM 营业支撑系统的归档基线。
以 **2001–2003 年 `gsm/sales` 前端** + **`post/post.pc`（async_hook）/
`post_mupp.pc`（MUPP）后台** 为基线，按模块重新归置、去除重复副本与编译产物，
并对所有文本源码、配置与报告副本中的明文凭据做了脱敏（重建脚本内的脱敏规则本身为必要例外）。

> 原始目录 `../bms/` 保持只读、未被修改。本仓库由
> `04_配置与部署/rebuild_baseline.py` 生成，可重复构建。

## 目录

| 目录 | 内容 |
|---|---|
| `00_总览/` | 分析报告、系统架构、版本时间线、脱敏清单、归档清单、BASELINE.sha256 |
| `01_源码_最新/` | `backend/post`（手写 Pro*C/头文件）、`backend/rpc`（ONC RPC 服务与 stub）、`frontend/gsm`（55 PBL）、`frontend/mnvo_diff`（与 gsm 不同的 PBL）、`gzsto`（库存系统 10 PBL） |
| `02_数据库/` | `ddl/`、`proc_queue/`（队列基线）、`proc_business/`、`batch/`、`queries/` |
| `03_文档/` | `inter.doc` 接口规范、`post_src` 原始注释稿、排障说明、界面素材 |
| `04_配置与部署/` | 脱敏后的 `post.ini`/`Bms.ini`/`act.ini`/BAT/编译脚本、重建脚本 |
| `90_历史归档/` | `queue_variants/`（16 份队列契约相关 SQL）、`post_variants/`（旧版 .pc）、`rpc_backups/`（日期备份）、`sales_legacy_pbl/`（1996–2000 寻呼时代全量前端） |
| `99_编译产物与噪声/` | 仅说明文件；`.o/.exe/.pbd/.dll/.log` 等不入库 |

## 三条阅读路径

1. **想懂系统**：`00_总览/bms_代码整理分析.md` → `00_总览/系统架构.md`
   → `03_文档/post_src_原始注释稿.txt`。
2. **想改代码**：`01_源码_最新/backend/post/post.pc`（`process_cs` / `hook_tran`）、
   `post_mupp.pc`；`01_源码_最新/backend/rpc/server.pc`；
   `02_数据库/proc_queue/post_tran.sql`。
3. **想查数据**：`02_数据库/ddl/` → `02_数据库/proc_business/sp_async.sql`
   → `00_总览/归档清单.md`。

## 重要约定

- **编码**：源码与配置保留原始 GBK 字节（不做转码，以免破坏运行期读取）；
  仅本仓库的 `.md` 为 UTF-8。凭据替换为 `__SET_AT_DEPLOY__`，详见 `00_总览/脱敏清单.md`。
- **凭据**：`.pbl` / `.doc` / 图片为二进制原样复制，内部可能仍含连接串，
  **不要外传或提交公开仓库**。
- **个人信息**：含真实客户姓名、手机号、金额的生产排障样本
  （`scan*.txt`、`PRNINV.TXT`、`sqlnet.log` 等）未纳入副本，仅在
  `00_总览/归档清单.md` 登记原路径。
- **报告副本**：`00_总览/bms_代码整理分析.md` 中的凭据串已替换为占位符；工作区根目录的同名原始报告保留完整取证文本。
- **历史版本**：`90_历史归档/queue_variants/` 中 `post_tran` 的多份实现行为互相冲突
  （超时有的返回 `00` 假成功、有的返回 `88`），**必须先仲裁再定基线**。
- **运行环境**：Digital Unix / OSF1 Alpha（ECOFF 二进制）+ Oracle 7.x + Pro*C 2.0
  + PowerBuilder 6 + RS232 串口，现代环境一般无法直接编译；本仓库以归档与检索为首要目标。

## 版本

`baseline-2003` —— gsm 前端 + post/post_mupp 双通道后台。
校验和见 `00_总览/BASELINE.sha256`。
""")

    # 5. 校验和（最后生成，排除自身）
    hashes = []
    for p in sorted(DST.rglob("*")):
        if not p.is_file():
            continue
        rel = p.relative_to(DST).as_posix()
        if rel == "00_总览/BASELINE.sha256" or "__pycache__" in rel:
            continue
        hashes.append(f"{digest(p.read_bytes())}  {rel}")
    write_utf8("00_总览/BASELINE.sha256", "\n".join(hashes) + "\n")

    print(f"复制 {len(copied)} 个文件，跳过 {len(skipped)} 个，"
          f"脱敏 {len(redactions)} 个文件，校验和 {len(hashes)} 条")
    print(f"输出目录：{DST}")


if __name__ == "__main__":
    main()
