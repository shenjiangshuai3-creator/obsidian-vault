---
tags:
  - VSCode
  - 开发工具
  - 快捷键
aliases:
  - VS Code快捷键
---

# VS Code快捷键与便捷操作

> [!info] 适用环境
> 本文以 Windows 版 VS Code 为准。macOS 通常将 `Ctrl` 换成 `Cmd`，将 `Alt` 换成 `Option`。

## 快捷键的两种写法

- `Ctrl + S`：按住 `Ctrl`，再按 `S`，然后一起松开。
- `Ctrl + K`，然后按 `Ctrl + S`：这是两段式快捷键。先按一次 `Ctrl + K` 并松开，再按 `Ctrl + S`。

> [!warning] 常见错误
> 提示 `The key combination (Ctrl+K, Ctrl+K) is not a command`，表示你先后按了两次 `Ctrl + K`，但 VS Code 没有为这个组合设置命令。例如打开快捷键设置应按 `Ctrl + K`，松开后再按 `Ctrl + S`。

## 最值得先记住的快捷键

| 功能 | 快捷键 |
|---|---|
| 保存文件 | `Ctrl + S` |
| 打开命令面板 | `Ctrl + Shift + P` |
| 快速打开文件 | `Ctrl + P` |
| 打开或关闭终端 | `` Ctrl + ` `` |
| 打开设置 | `Ctrl + ,` |
| 注释或取消注释 | `Ctrl + /` |
| 当前文件查找 | `Ctrl + F` |
| 整个项目查找 | `Ctrl + Shift + F` |
| 选择下一个相同内容 | `Ctrl + D` |
| 重命名变量或函数 | `F2` |
| 格式化文件 | `Shift + Alt + F` |

## 文件与界面

| 功能 | 快捷键 |
|---|---|
| 新建文件 | `Ctrl + N` |
| 打开文件 | `Ctrl + O` |
| 保存 | `Ctrl + S` |
| 关闭当前编辑器 | `Ctrl + W` |
| 重新打开刚关闭的编辑器 | `Ctrl + Shift + T` |
| 快速打开文件 | `Ctrl + P` |
| 打开命令面板 | `Ctrl + Shift + P` |
| 打开设置 | `Ctrl + ,` |
| 打开快捷键设置 | `Ctrl + K`，然后按 `Ctrl + S` |
| 显示或隐藏侧边栏 | `Ctrl + B` |
| 显示资源管理器 | `Ctrl + Shift + E` |
| 显示扩展 | `Ctrl + Shift + X` |
| 全屏 | `F11` |

## 编辑代码

| 功能 | 快捷键 |
|---|---|
| 撤销 | `Ctrl + Z` |
| 重做 | `Ctrl + Y` |
| 删除当前行 | `Ctrl + Shift + K` |
| 向上或向下移动当前行 | `Alt + ↑` / `Alt + ↓` |
| 向上或向下复制当前行 | `Shift + Alt + ↑` / `Shift + Alt + ↓` |
| 在下方插入新行 | `Ctrl + Enter` |
| 在上方插入新行 | `Ctrl + Shift + Enter` |
| 增加缩进 | `Tab` |
| 减少缩进 | `Shift + Tab` |
| 行注释 | `Ctrl + /` |
| 块注释 | `Shift + Alt + A` |
| 格式化整个文件 | `Shift + Alt + F` |
| 显示代码建议 | `Ctrl + Space` |
| 快速修复 | `Ctrl + .` |
| 重命名变量或函数 | `F2` |

光标停在一行中时，不必选中整行，就可以直接复制、剪切、删除或移动这一行。

## 查找与替换

| 功能 | 快捷键 |
|---|---|
| 当前文件查找 | `Ctrl + F` |
| 当前文件替换 | `Ctrl + H` |
| 整个项目查找 | `Ctrl + Shift + F` |
| 整个项目替换 | `Ctrl + Shift + H` |
| 下一个查找结果 | `F3` |
| 上一个查找结果 | `Shift + F3` |
| 选择下一个相同内容 | `Ctrl + D` |
| 选择所有相同内容 | `Ctrl + Shift + L` |

`Ctrl + D` 很适合批量修改相同的变量名：先选中一个变量，再连续按 `Ctrl + D` 选中后续相同内容，然后统一输入新名称。

## 多光标编辑

| 功能 | 快捷键 |
|---|---|
| 鼠标添加多个光标 | `Alt + 鼠标左键` |
| 在上方添加光标 | `Ctrl + Alt + ↑` |
| 在下方添加光标 | `Ctrl + Alt + ↓` |
| 在每个选中行末尾添加光标 | `Shift + Alt + I` |
| 撤销最后一个光标 | `Ctrl + U` |

多光标适合同时给多行添加引号、逗号、前缀或后缀。

## 代码导航

| 功能 | 快捷键 |
|---|---|
| 跳转到定义 | `F12` |
| 在小窗口中查看定义 | `Alt + F12` |
| 查找所有引用 | `Shift + F12` |
| 跳转到文件中的符号 | `Ctrl + Shift + O` |
| 跳转到指定行 | `Ctrl + G` |
| 返回上一个位置 | `Alt + ←` |
| 前进到下一个位置 | `Alt + →` |
| 查看错误和警告 | `Ctrl + Shift + M` |
| 跳转到下一个问题 | `F8` |
| 跳转到上一个问题 | `Shift + F8` |

## 标签页与分屏

| 功能 | 快捷键 |
|---|---|
| 切换编辑器标签 | `Ctrl + Tab` |
| 打开第一、第二或第三编辑器组 | `Ctrl + 1` / `Ctrl + 2` / `Ctrl + 3` |
| 向右拆分编辑器 | `Ctrl + \` |
| 禅模式 | `Ctrl + K`，然后按 `Z` |

也可以直接把文件标签拖到编辑区右侧进行分屏。

## 终端与调试

| 功能 | 快捷键 |
|---|---|
| 打开或关闭终端 | `` Ctrl + ` `` |
| 新建终端 | `` Ctrl + Shift + ` `` |
| 启动调试 | `F5` |
| 不调试直接运行 | `Ctrl + F5` |
| 设置或取消断点 | `F9` |
| 单步跳过 | `F10` |
| 单步进入 | `F11` |
| 停止调试 | `Shift + F5` |

常用 PowerShell 命令：

```powershell
# 查看当前目录内容
dir

# 进入目录
cd 目录名

# 返回上一级
cd ..

# 清屏
cls

# 查看 Git 状态
git status

# 运行 Python 文件
python 文件名.py
```

## 推荐设置

按 `Ctrl + ,` 打开设置，搜索并配置：

- `Auto Save`：设为 `afterDelay`，延迟一小段时间后自动保存。
- `Format On Save`：开启后，保存时自动格式化代码。
- `Word Wrap`：开启长行自动换行。
- `Bracket Pair Colorization`：开启括号配对着色。
- `Render Whitespace`：可设为 `boundary`，帮助发现多余空格。
- `Default Formatter`：选择当前编程语言对应的格式化工具。
- `Terminal Default Profile`：选择 PowerShell、Git Bash 或其他默认终端。

## 推荐扩展

| 使用场景 | 扩展 |
|---|---|
| 中文界面 | Chinese (Simplified) Language Pack |
| Python | Python、Pylance |
| JavaScript / TypeScript | ESLint、Prettier |
| Git 辅助 | GitLens |
| Markdown | Markdown All in One |
| 容器开发 | Docker、Dev Containers |
| 远程服务器 | Remote - SSH |
| 拼写检查 | Code Spell Checker |

按 `Ctrl + Shift + X` 打开扩展面板，搜索扩展名称即可安装。扩展不宜一次安装太多，按实际需要选择即可。

## 便捷操作

### 使用“打开文件夹”进入项目

选择“文件 → 打开文件夹”，将项目根目录作为一个整体打开。这样 VS Code 才能正确识别项目文件、Git、依赖和项目配置。

### 使用命令面板

忘记快捷键时，按 `Ctrl + Shift + P`，输入“格式化”“终端”“主题”或“Git”等关键词搜索命令。

### 从终端打开当前目录

在终端运行：

```powershell
code .
```

VS Code 会将终端所在目录作为项目打开。

### 提交前检查 Git 修改

按 `Ctrl + Shift + G` 打开源代码管理，逐个查看改动内容，避免误改或误提交文件。

## 新手学习顺序

1. 先掌握保存、打开文件、查找、注释和终端。
2. 再练习格式化、重命名、快速修复和代码跳转。
3. 熟悉后使用多光标、分屏和项目级替换提高效率。
4. 忘记命令时优先使用 `Ctrl + Shift + P` 搜索。
