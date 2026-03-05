# MCP 学习与实践笔记

更新时间：2026-03-05

## 0. 目标问题

问题：是否可以通过 Fetch MCP 定时抓取文档，构建本地知识库，再让 AI 自动生成低代码平台组件配置项（含可选值、类型、约束）？

结论：可以做，而且是高价值方向，但需要把“抓取 -> 结构化 -> 校验 -> 生成”拆成明确流水线，不能只依赖一次性提示词。

## 1. MCP 是什么

MCP（Model Context Protocol）是“模型如何发现并调用外部能力”的协议层。  
它重点定义两件事：

1. 服务公开了哪些工具和资源（能力声明）。
2. 这些能力如何被调用（参数、返回、错误、边界）。

它本质上是一个工具调用协议，不依赖某个特定模型；模型只是其中一个消费者。

![mcp-user-server-cline-model-sequence](assets/MCP 学习与实践笔记/用户-MCPServer-Cline-模型-时序图.jpg)

## 2. 角色拆解

### 2.1 MCP Host 是什么

`mcp host` 可以理解为“运行时编排器”，负责把用户问题、模型、MCP Server 串起来。核心职责：

1. 启动并维护 MCP Server 连接。
2. 汇总可用工具列表，注入模型上下文。
3. 执行模型发起的工具调用，拿回结果。
4. 控制任务生命周期（继续推理 / 调用工具 / 结束任务）。

### 2.2 Cline 在这个链路里的角色

Cline 可以看作一个 Agent 形态的 Host：  
它把工具能力包装给模型，并在多轮中持续执行“思考 -> 调用 -> 观察 -> 继续”的循环。

![agent-continuous-thinking-and-tool-use](assets/MCP 学习与实践笔记/Agent-持续思考与外部工具.jpg)

## 3. 工具调用闭环

在工具可用场景下，最小闭环通常是：

1. 用户提问。
2. 模型输出思考 + 工具调用意图。
3. Host 调用工具并返回结果。
4. 模型基于结果继续思考。
5. 模型输出最终完成信号。

![cline-model-use-tool-and-complete-flow](assets/MCP 学习与实践笔记/Cline-模型-工具调用与完成流程.jpg)
![cline-model-roundtrip-with-attempt-completion](assets/MCP 学习与实践笔记/Cline-模型往返与任务收口.jpg)

如果中间还有文件读写等动作，会变成多工具链路：

![multi-tool-flow-with-write-to-file](assets/MCP 学习与实践笔记/多工具链路-write_to_file-示例.jpg)
![react-thought-action-observation-mapping](assets/MCP 学习与实践笔记/ReAct-思考行动观察-映射图.jpg)

## 4. 关键报文观察

### 4.1 可用服务与工具列表会先进入上下文

Host 会把“已连接服务器 + 可用工具”传给模型，模型才知道可以调用什么。

![connected-mcp-servers-and-available-tools](assets/MCP 学习与实践笔记/已连接MCP服务器与可用工具.jpg)

### 4.2 模型请求消息结构

实际请求中通常包含：系统提示词、用户消息、环境信息、工具能力等。

![mcp-api-request-message-structure](assets/MCP 学习与实践笔记/MCP-模型请求消息结构.jpg)

### 4.3 工具调用与结束信号

`use_mcp_tool` 用于执行工具，`attempt_completion` 用于任务完成收口。

```xml
<use_mcp_tool>
  <server_name>weather</server_name>
  <tool_name>get_forecast</tool_name>
  <arguments>
    {
      "latitude": 40.7128,
      "longitude": -74.0060
    }
  </arguments>
</use_mcp_tool>
```

```xml
<attempt_completion>
  <result>纽约明天（周三）的天气预报：......</result>
</attempt_completion>
```

![cline-thinking-panel-and-tool-call-xml](assets/MCP 学习与实践笔记/Cline-思考面板与工具调用XML.jpg)
![use-mcp-tool-xml-weather-example](assets/MCP 学习与实践笔记/use_mcp_tool-天气查询示例.jpg)
![model-thinking-and-use-mcp-tool-response](assets/MCP 学习与实践笔记/模型返回-use_mcp_tool-响应示例.jpg)
![tool-result-back-to-model-thinking](assets/MCP 学习与实践笔记/工具结果返回与二次思考.jpg)
![attempt-completion-final-result-example](assets/MCP 学习与实践笔记/attempt_completion-最终结果示例.jpg)

结论：什么时候结束，确实主要由 Host + 提示词约束共同决定；模型本身只是在当前协议下生成“继续还是结束”的结构化输出。

## 5. ReAct 与 MCP 的关系

ReAct 是思维方式（Thought / Action / Observation），MCP 是工具调用协议。  
两者不冲突：ReAct 决定推理行为框架，MCP 承担实际调用落地。

![react-thought-action-observation-title](assets/MCP 学习与实践笔记/ReAct-TAO-标题图.jpg)
![react-paper-and-pattern-origin](assets/MCP 学习与实践笔记/ReAct-论文与模式来源.jpg)
![react-pattern-and-cline-connection](assets/MCP 学习与实践笔记/ReAct-模式与Cline关联.jpg)

## 6. 系统提示词要点

要让链路稳定，系统提示词至少要显式规定：

1. 返回格式（XML / JSON / ReAct 段落结构）。
2. 可调用工具集合及调用约束。
3. 何时允许 `attempt_completion`（例如“必须在关键工具成功后”）。

![system-prompt-tool-list-and-react-requirements](assets/MCP 学习与实践笔记/SystemPrompt-工具列表与ReAct要求.jpg)

## 7. 你的思路如何落地（低代码配置自动生成）

建议拆成 4 层：

1. 文档抓取层（Fetch MCP）
   - 定时抓取目标库文档与变更记录。
2. 知识结构化层
   - 抽取字段：配置项名、类型、默认值、可选值、约束、版本。
   - 统一存成 JSON Schema / 表结构。
3. 生成与校验层
   - 模型根据结构化数据生成配置草案。
   - 用规则引擎做类型校验和枚举校验。
4. 发布与回归层
   - 生成结果进入低代码平台配置中心。
   - 每次文档变化触发差异对比和回归检查。

最关键原则：模型负责“生成与解释”，规则系统负责“确定性校验”。

## 8. 下一步执行清单

- [ ] 选 1 个目标库做最小闭环（例如先做组件 Props 配置）。
- [ ] 定义结构化字段 schema（name/type/enum/default/required/version）。
- [ ] 用 20 条真实配置样本评估自动生成准确率。
- [ ] 设计变更监控：文档更新后自动触发重生成和差异报告。


