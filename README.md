# 仓库说明

这是一个基于 PARA 方法的个人知识库仓库。

## 目录结构

- Projects（项目）
  - 正在进行的短期任务。
  - 有明确开始与结束时间；完成后归档到 `Archives`。
- Areas（领域）
  - 需要长期维护的责任范围（工作、健康、学习等）。
- Resources（资源）
  - 参考资料、素材、可复用知识。
- Archives（归档）
  - 已完成或超过 3 个月未维护的内容。

## 命名约定

- 项目：`YYYY-项目名`，例如 `2026-MCP-知识库构建`
- 领域：`领域名`，例如 `工作`、`编程`
- 资源：`主题名`，例如 `MCP`、`Vue`
- 文档：`主题-动作.md`，例如 `MCP-协议拆解.md`

## 工作流

1. 新建内容时先从 `Resources/Templates` 选择模板。
2. 在 `_Index.md` 维护“近期重点/等待阅读/随手记”入口。
3. 每周使用 `Weekly-Review.md` 做复盘。
4. 项目结束后迁移到 `Archives`，并在索引中移除活跃状态。

## 图片规范

- 原图统一放在：`./assets/raw/[文档名称]/`
- 提交产物放在：`./assets/[文档名称]/`
- 压缩格式：JPG（脚本默认质量 65，最长边 1600）
- 目标：尽量控制单张图片在 500 KB 左右（按可读性调整）

### 提交前压缩流程（强制）

1. 先把原图放到任意 `assets/raw/[文档名称]/` 目录下。
2. 执行提交，`pre-commit` 会自动：
   - 扫描全仓 `assets/raw` 下的图片
   - 压缩并移动到同级 `assets/[文档名称]/`
   - 删除原图
   - 自动替换 Markdown 中的图片引用路径
3. 若 `assets/raw` 仍有图片残留，提交会被拦截。

### pre-commit 自动化（推荐）

首次启用：

```bash
git config core.hooksPath .githooks
```

启用后每次提交会自动执行图片压缩脚本。

### 手工执行压缩（可选）

```bash
./scripts/compress-images.sh
```

### macOS 手工压缩示例

```bash
# 将 PNG 批量转 JPG（质量 65，最长边 1600）
find . -type f -name "*.png" -path "*/assets/*" -print0 | while IFS= read -r -d '' f; do
  sips -s format jpeg -s formatOptions 65 -Z 1600 "$f" --out "${f%.*}.jpg"
done
```
