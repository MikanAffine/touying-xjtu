# 西安交通大学 Touying 幻灯片主题

## 选择封面

在 [template/main.typ](template/main.typ) 的 `xjtu-theme.with` 中设置配色、建筑和线稿不透明度。默认画幅为 16∶9，两幅全景线稿均等比贴底。

| 配色 | 校门 · `campus: "gate"` | 钱学森图书馆 · `campus: "library"` |
| --- | --- | --- |
| `palette: "red"`（默认） | 默认封面见模板缩略图 | ![红色图书馆](examples/library-red.png) |
| `palette: "blue"` | ![蓝色校门](examples/gate-blue.png) | ![蓝色图书馆](examples/library-blue.png) |

```typ
#show: xjtu-theme.with(
  palette: "red",
  campus: "gate",
  campus-opacity: 15%,
  config-info(title: [报告标题], author: [汇报人], institution: [西安交通大学]),
)
```

红版标题与校标采用 `#B12923`，大面积底色采用深酒红 `#701E2B`。蓝版使用 `#00467F`。要单独改变某一页，可以写 `#title-slide(config: xjtu-style(palette: "blue", campus: "library"))`。该函数省略参数时采用红色和校门。

## 安装到本机

在仓库根目录运行下列命令。只需 Python 3.11 或更高版本，无需发布到 Typst Universe。

```sh
python scripts/stage.py --install-local
```

也可以用 `uv run --no-cache --python 3.13 scripts/stage.py --install-local`。Windows 下默认安装到 `%APPDATA%\typst\packages\local\touying-simpl-xjtu\0.1.0`。已设置 `TYPST_PACKAGE_PATH` 时优先使用该目录。安装的是文件副本，主题修改后在原命令末尾加 `--update` 可覆盖同版本的包文件。

在其他项目中导入主题即可使用。首次使用 Touying 依赖时可能需要联网。

```typ
#import "@preview/touying:0.6.1": *
#import "@local/touying-simpl-xjtu:0.1.0": *

#show: xjtu-theme.with(config-info(title: [我的报告]))
#title-slide()
```

如果装有 Typst CLI，也可运行 `typst init @local/touying-simpl-xjtu:0.1.0 my-talk` 创建新项目。仓库内的模板和完整示例仍直接引用源码，调试时无需重复安装。

## 默认排版和讲义模式

正文默认为 20pt 细体，使用 Fira Sans 和楷体（KaiTi），公式使用 Fira Math。默认以二级标题开始正文页，讲义模式将每页动画合并为最终状态。完整示例单独设置了 `handout: false`，以便逐步展示动画。

可以在 `xjtu-theme.with` 中按需覆盖默认值。例如，以下配置改为 18pt 常规字重，保留分步动画，并以三级标题开始正文页。

```typ
#show: xjtu-theme.with(
  font-size: 18pt,
  font-weight: "regular",
  config-common(handout: false, slide-level: 3),
)
```

## 在仓库中编译

安装 Typst 和上述字体，或通过 `font` 与 `math-font` 指定本机已有的正文字体和数学字体。首次编译需要联网获取依赖。

```sh
typst compile --root . template/main.typ
typst compile --root . examples/main.typ
typst compile --root . --input notes=right examples/main.typ examples/notes.pdf
```

[完整示例](examples/main.typ) 前四页展示不同配色、建筑和封面组合。后续页面演示以下功能。

- `title-slide` 和 `end-slide` 使用淡色线稿，`title-slide-solid` 和 `end-slide-solid` 使用深色底与反白校标。封面可传 `extra`。
- `outline-slide` 生成目录，一级标题生成分节页，二级标题生成正文页。`navigation` 可选 `"mini-slides"`、`"sidebar"` 或 `none`。
- `footer` 和 `footer-right` 接受内容或函数。`alpha` 控制非当前章节的不透明度。`focus-slide` 用于突出结论。
- 示例还包含分步动画、公式、CeTZ、Fletcher、双栏、长文跨页、演讲备注、附录和文献引用。
