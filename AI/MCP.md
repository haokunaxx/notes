MCP

模型上下文协议

![image-20260302181539442](assets/MCP/image-20260302181539442.png)

可以通过Fetch MCP 定时爬某个库的文档下载到本地，然后构建本地知识库，然后让 AI 学习这些库的配置，然后低代码平台某个组件的配置项以及配置项对应的可选值和类型可以根据知识库自动生成？这个思路可以吗？





MCP 协议主要规定了两个方面的内容：一：每个 MCP 服务的函数列表，二：每个函数的调用方法。可以理解为函数的注册和使用。MCP 协议规定的是如何发现和调用函数的，这套协议脱离大模型也是可以使用的。 





- [ ] mcp host 是什么





mcp host 提供的工具：

<use_mcp_tool>

<attempt_completion>



![image-20260304155143793](assets/MCP/image-20260304155143793.png) 

![image-20260304155222608](assets/MCP/image-20260304155222608.png)

![image-20260304155248613](assets/MCP/image-20260304155248613.png)

![image-20260304155501199](assets/MCP/image-20260304155501199.png)

![image-20260304155535565](assets/MCP/image-20260304155535565.png) 

cline 接收到了 attempt_completion 的 xml 信息，就认为此次的任务完成了，所以 cline 就结束了对话。（思考一个问题：其实大模型就是回答问题，至于什么时候结束其实是看 mcp host？）







cline 会将所有的 mcp 服务器的可用 tool 都整理了发给大模型

![image-20260304162911530](assets/MCP/image-20260304162911530.png)





带 mcp 调用的场景下 cline 和大模型之间的消息传递

![image-20260304164308776](assets/MCP/image-20260304164308776.png) 

message 第一个是 System propmt

![image-20260304164445878](assets/MCP/image-20260304164445878.png) 

![image-20260304164915742](assets/MCP/image-20260304164915742.png)

![image-20260304165007624](assets/MCP/image-20260304165007624.png) 

![image-20260304165056621](assets/MCP/image-20260304165056621.png)

![image-20260304165115771](assets/MCP/image-20260304165115771.png)

![image-20260304165157662](assets/MCP/image-20260304165157662.png)

![image-20260304165229297](assets/MCP/image-20260304165229297.png)

ReAct 论文中 Thought Action Observation 格式（不同于 xml 格式）：

![image-20260304165416816](assets/MCP/image-20260304165416816.png)

<span style="color: red">注意：需要在系统提示词中指定格式。</span>



![image-20260304170304105](assets/MCP/image-20260304170304105.png)

