# 量子计算博客

一个专注于量子计算研究的技术博客，基于Hugo静态网站生成器构建。

## 特性

- 🚀 **快速加载**：基于Hugo的静态网站，加载速度快
- 📝 **Markdown支持**：使用Markdown编写文章，支持LaTeX数学公式
- 🎨 **科研风格**：简洁大气的设计，适合学术内容
- 📱 **响应式设计**：完美适配桌面和移动设备
- 🔍 **搜索功能**：内置全文搜索
- 💬 **评论系统**：支持用户互动
- 📊 **代码高亮**：支持多种编程语言的语法高亮
- 🧮 **数学公式**：完美支持LaTeX数学公式渲染

## 技术栈

- **静态生成器**：Hugo
- **前端框架**：Bootstrap 5
- **数学公式**：KaTeX
- **代码高亮**：Prism.js
- **搜索功能**：Fuse.js
- **图标库**：Font Awesome

## 快速开始

### 环境要求

- Go 1.16+
- Hugo Extended 0.80+

### 安装Hugo

```bash
# 使用Go安装
go install github.com/gohugoio/hugo@latest

# 或使用包管理器
# Windows (Chocolatey)
choco install hugo -confirm

# macOS (Homebrew)
brew install hugo
```

### 本地开发

1. 克隆项目
```bash
git clone https://github.com/your-username/quantum-blog.git
cd quantum-blog
```

2. 启动开发服务器
```bash
hugo server -D
```

3. 访问网站
打开浏览器访问 http://localhost:1313

## 项目结构

```
quantum-blog/
├── content/           # 文章内容
│   ├── posts/        # 博客文章
│   └── about.md      # 静态页面
├── themes/
│   └── quantum-theme/ # 自定义主题
├── static/           # 静态资源
├── layouts/          # 布局模板
├── config.toml       # 配置文件
└── README.md
```

## 添加新文章

### 创建文章

```bash
hugo new posts/your-article-title.md
```

### 文章格式

```markdown
---
title: "文章标题"
date: 2024-01-01
description: "文章描述"
categories: ["分类"]
tags: ["标签1", "标签2"]
draft: false
---

# 文章内容

## 数学公式示例

行内公式：$E = mc^2$

块级公式：
$$
|\psi\rangle = \alpha|0\rangle + \beta|1\rangle
$$

## 代码示例

```python
import qiskit
from qiskit import QuantumCircuit

qc = QuantumCircuit(2, 2)
qc.h(0)
qc.cx(0, 1)
qc.measure_all()
```
```

## 自定义主题

### 修改样式

编辑 `themes/quantum-theme/static/css/style.css` 文件。

### 修改布局

编辑 `themes/quantum-theme/layouts/` 目录下的模板文件。

### 添加功能

在 `themes/quantum-theme/static/js/main.js` 中添加JavaScript功能。

## 部署

### Netlify部署

1. 将代码推送到GitHub
2. 在Netlify中连接GitHub仓库
3. 设置构建命令：`hugo`
4. 设置发布目录：`public`

### GitHub Pages部署

1. 创建GitHub Actions工作流
2. 配置自动构建和部署

### 其他平台

Hugo生成的静态文件可以部署到任何支持静态网站的平台上。

## 配置说明

### 基本配置

编辑 `config.toml` 文件：

```toml
baseURL = 'https://your-domain.com/'
languageCode = 'zh-cn'
title = '量子计算博客'
theme = 'quantum-theme'

[params]
  description = "专注于量子计算研究的技术博客"
  author = "量子计算研究者"
  
  # 数学公式支持
  math = true
  katex = true
  
  # 代码高亮
  highlight = true
  highlightStyle = "github"
  
  # 搜索功能
  search = true
  
  # 评论系统
  comments = true
```

### 社交链接

```toml
[params.social]
  github = "https://github.com/your-username"
  twitter = "https://twitter.com/your-username"
  linkedin = "https://linkedin.com/in/your-username"
  email = "your-email@example.com"
```

## 贡献指南

我们欢迎各种形式的贡献：

1. **内容贡献**：撰写量子计算相关的技术文章
2. **代码贡献**：改进网站功能和用户体验
3. **设计贡献**：优化网站设计和视觉效果
4. **文档贡献**：完善项目文档和使用说明

### 贡献流程

1. Fork 项目
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

## 许可证

本项目采用 [MIT License](LICENSE) 许可证。

## 联系我们

- 邮箱：contact@quantum-blog.com
- GitHub：[量子计算博客](https://github.com/quantum-blog)
- Twitter：[@quantum_blog](https://twitter.com/quantum_blog)

## 致谢

感谢以下开源项目的支持：

- [Hugo](https://gohugo.io/) - 静态网站生成器
- [Bootstrap](https://getbootstrap.com/) - CSS框架
- [KaTeX](https://katex.org/) - 数学公式渲染
- [Prism.js](https://prismjs.com/) - 代码高亮
- [Font Awesome](https://fontawesome.com/) - 图标库

---

*让我们一起探索量子计算的无限可能！* 