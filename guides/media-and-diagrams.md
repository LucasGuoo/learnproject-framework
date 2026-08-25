# 图片与图示规范

本规范让图片、截图和图示成为笔记的一部分，而不是散落的附件。它不依赖某个编辑器或笔记软件。

## 资源归属

资源首先属于某篇笔记或某个实验。优先采用文档旁的资源目录：

```text
notes/
├── tcp-handshake.md
└── assets/
    └── tcp-handshake/
        ├── 01-syn.png
        └── 02-syn-ack.png
```

实验过程证据使用实验自己的目录：

```text
labs/lab-001/
├── report.md
└── evidence/
    ├── step-01-environment.png
    └── step-02-result.png
```

不要默认建立全局 `images/` 目录，也不要使用绝对路径或 base64 图片。

## 图片引用

使用相对于当前 Markdown 文件的路径：

```markdown
![客户端发送的 SYN 报文](assets/tcp-handshake/01-syn.png)

*图 1：客户端发起 TCP 连接时发送的 SYN 报文。*
```

有长期价值的图片必须同时满足：

- alt 文本能说明图片展示的事实；
- 图注能说明它在当前笔记中的用途；
- 正文解释图片支持了哪个观察、结论或操作；
- 文件名稳定、可读、使用英文小写和连字符。

推荐命名：

```text
01-terminal-before.png
02-terminal-after.png
tcp-handshake-sequence.svg
```

不推荐使用 `IMG_1234.png`、`截图.png`、`final-final-2.png` 等名字。

## 截图处理流程

Agent 收到截图后应当：

1. 判断它属于哪篇笔记或哪个实验；
2. 复制或移动到对应资源目录；
3. 重命名为稳定、可读的名称；
4. 检查密钥、Token、个人信息和敏感路径；
5. 在 Markdown 中插入相对路径；
6. 补充 alt 文本、图注和正文解释；
7. 删除没有上下文或没有复用价值的重复图片。

截图是证据，不是结论。报告中必须用文字说明截图证明了什么，以及还没有证明什么。

## 图示选择

### Mermaid：默认选择

流程图、时序图、状态图、简单架构图和 ER 图优先使用 Mermaid：

````markdown
```mermaid
sequenceDiagram
    participant Client
    participant Server
    Client->>Server: SYN
    Server-->>Client: SYN + ACK
    Client->>Server: ACK
```
````

短小的图直接内嵌在笔记中。较长或需要复用的图保存为 `.mmd` 文件，并可生成同名 SVG：

```text
assets/diagrams/request-flow.mmd
assets/diagrams/request-flow.svg
```

### 其他格式

- Graphviz：复杂依赖关系和自动布局的有向图。
- PlantUML：较复杂的类图、组件图和时序图。
- Excalidraw：手绘式草图；同时保留可编辑源文件和 SVG 导出。

这些格式只在 Mermaid 表达不足时使用。无论使用哪种格式，都应保留可编辑源文件。

## 资源与版本控制

- 图片应尽量压缩，但不能损失关键证据。
- 原始截图只有在具有取证或复现价值时才保留。
- 生成的 SVG/PNG 可以提交，但源文件必须一并提交。
- 大型视频、原始数据集和构建缓存不应直接进入普通 Git 历史。
- 资源移动后，运行 `scripts/check-markdown-assets.ps1` 检查失效引用。

