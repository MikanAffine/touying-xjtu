#import "@preview/touying:0.6.1": *
#import "@preview/cetz:0.4.2"
#import "@preview/fletcher:0.5.8" as fletcher: edge, node
#import "../lib.typ": *

#let cetz-canvas = touying-reducer.with(reduce: cetz.canvas, cover: cetz.draw.hide.with(bounds: true))
#let fletcher-diagram = touying-reducer.with(reduce: fletcher.diagram, cover: fletcher.hide)

#set text(lang: "zh")
#show: xjtu-theme.with(
  palette: "red",
  campus: "gate",
  campus-opacity: 15%,
  alpha: 40%,
  mini-slides: (display-section: true, display-subsection: true, linebreaks: false),
  sidebar: (width: 14em, numbered: true, paged: true, filled: true, indent: .6em),
  footer-right: context [#utils.slide-counter.display() / #utils.last-slide-number],
  aspect-ratio: "16-9",
  footer: self => self.info.institution,
  navigation: "mini-slides",
  config-common(
    // 主题默认输出讲义。此处保留分步动画，用于演示每一步的效果。
    handout: false,
    show-notes-on-second-screen: if sys.inputs.at("notes", default: "") == "right" { right } else { none },
  ),
  config-info(
    title: [西安交通大学演示文稿],
    subtitle: [Touying for XJTU],
    author: [汇报人],
    date: datetime.today(),
    institution: [西安交通大学],
  ),
)

// 每一页都复用同一份汇报信息，仅覆盖本页的配色与背景。
#let blue-library = xjtu-style(palette: "blue", campus: "library")
#let red-library = xjtu-style(campus: "library")
#let blue-gate = xjtu-style(palette: "blue")

#title-slide()
#title-slide(config: blue-library, extra: [钱学森图书馆 · 蓝色线稿])
#title-slide-solid(config: red-library, subtitle: [钱学森图书馆 · 红色封面])
#title-slide-solid(config: blue-gate, subtitle: [交通大学校门 · 蓝色封面])

#outline-slide(title: [主题功能一览])

= 封面与导航

== 搭配校色与校园线稿

#slide(composer: (1fr, 1fr))[
  *整份文稿*

  在 `xjtu-theme.with` 中选择配色和建筑。浅色封面的线稿默认不透明度为 15%。

  ```typ
  palette: "red",
  campus: "gate",
  campus-opacity: 15%,
  ```
][
  *单页切换*

  `xjtu-style` 可以单独设置封面或结束页。切换后，下一页继续使用全局配置。

  ```typ
  #title-slide(config: xjtu-style(
    palette: "blue",
    campus: "library",
  ))
  ```
]

== 顶部导航

#slide(config: utils.merge-dicts(blue-gate, config-store(
  mini-slides: (display-section: true, display-subsection: true, linebreaks: false, short-heading: false),
  footer: [西安交通大学 · 主题示例],
  footer-right: self => [顶部导航],
  alpha: 55%,
)))[
  #alert[当前章节]在页顶高亮。点击章节标题跳转至分节页，点击圆点跳转至对应内容页。

  ```typ
  navigation: "mini-slides",
  mini-slides: (display-section: true, display-subsection: true),
  alpha: 55%,
  ```

  本页还覆盖了左右页脚。可将 `footer` 和 `footer-right` 设为文字或函数。
]

== 侧栏导航

#slide(config: config-store(navigation: "sidebar"))[
  #text(size: 1.35em, weight: "bold")[侧栏导航]

  侧栏显示章节和所在页码。长标题可用 `width` 留出更多空间。

  ```typ
  navigation: "sidebar",
  sidebar: (
    width: 14em, filled: true,
    numbered: true, paged: true,
  ),
  ```
]

== 隐藏导航

#slide(
  config: config-store(navigation: none, subslide-preamble: self => block(above: 0pt)[*本页导语*]),
  setting: body => { set par(justify: false); body },
)[
  使用 `navigation: none` 隐藏章节导航，同时保留标题和页脚。

  通过 `subslide-preamble` 可以给每个子页加上导语。
  `setting` 用于设置当前页的排版规则。

  #pause
  #alert[再次点击]后，新内容出现，导语仍留在原处。
]

#focus-slide[
  #text(weight: "bold")[重点页]

  用 `#focus-slide` 单独呈现一个结论。
]

= 分步动画

== 简单动画

使用 ```typ #pause``` #pause 暂缓显示内容。

#pause

就像这样。

#meanwhile

同时，#pause 我们可以使用 ```typ #meanwhile``` 来 #pause 显示同时其他内容。

#speaker-note[
  先展示上面的第一句，再演示两段内容如何同步出现。
]

== 复杂动画 - Mark-Style

在子幻灯片 #touying-fn-wrapper((self: none) => str(self.subslide)) 中，我们可以：

使用 #uncover("2-")[```typ #uncover``` 函数]（预留空间）

使用 #only("2-")[```typ #only``` 函数]（不预留空间）

#alternatives[多次调用 ```typ #only``` 函数 \u{2717}][使用 ```typ #alternatives``` 函数 #sym.checkmark] 从多个备选项中选择一个。


== 复杂动画 - Callback-Style

#slide(
  repeat: 3,
  self => [
    #let (uncover, only, alternatives) = utils.methods(self)

    在子幻灯片 #self.subslide 中，我们可以：

    使用 #uncover("2-")[```typ #uncover``` 函数]（预留空间）

    使用 #only("2-")[```typ #only``` 函数]（不预留空间）

    #alternatives[多次调用 ```typ #only``` 函数 \u{2717}][使用 ```typ #alternatives``` 函数 #sym.checkmark] 从多个备选项中选择一个。
  ],
)


== 数学公式动画

在 Touying 数学公式中使用 `pause`:

#touying-equation(
  `
  f(x)  &= pause x^2 + 2x + 1  \
        &= pause (x + 1)^2  \
`,
)

#meanwhile

如您所见，#pause 这是 $f(x)$ 的表达式。

#pause

通过因式分解，我们得到了结果。

= 图形与流程图

== CeTZ 动画

在 Touying 中集成 CeTZ 动画：

#cetz-canvas({
  import cetz.draw: *

  rect((0, 0), (5, 5))

  (pause,)

  rect((0, 0), (1, 1))
  rect((1, 1), (2, 2))
  rect((2, 2), (3, 3))

  (pause,)

  line((0, 0), (2.5, 2.5), name: "line")
})


== Fletcher 动画

在 Touying 中集成 Fletcher 动画：

#fletcher-diagram(
  node-stroke: .1em,
  node-fill: gradient.radial(blue.lighten(80%), blue, center: (30%, 20%), radius: 80%),
  spacing: 4em,
  edge((-1, 0), "r", "-|>", `open(path)`, label-pos: 0, label-side: center),
  node((0, 0), `reading`, radius: 2em),
  edge((0, 0), (0, 0), `read()`, "--|>", bend: 130deg),
  pause,
  edge(`read()`, "-|>"),
  node((1, 0), `eof`, radius: 2em),
  pause,
  edge(`close()`, "-|>"),
  node((2, 0), `closed`, radius: 2em, extrude: (-2.5, 0)),
  edge((0, 0), (2, 0), `close()`, "-|>", bend: -40deg),
)

= 布局与附录

== 双栏布局

#slide(composer: (1fr, 1fr))[
  我仰望星空，

  它是那样辽阔而深邃；

  那无穷的真理，

  让我苦苦地求索、追随。

  我仰望星空，

  它是那样庄严而圣洁；

  那凛然的正义，

  让我充满热爱、感到敬畏。
][
  我仰望星空，

  它是那样自由而宁静；

  那博大的胸怀，

  让我的心灵栖息、依偎。

  我仰望星空，

  它是那样壮丽而光辉；

  那永恒的炽热，

  让我心中燃起希望的烈焰、响起春雷。
]


== 内容跨页

豫章故郡，洪都新府。星分翼轸，地接衡庐。襟三江而带五湖，控蛮荆而引瓯越。物华天宝，龙光射牛斗之墟；人杰地灵，徐孺下陈蕃之榻。雄州雾列，俊采星驰。台隍枕夷夏之交，宾主尽东南之美。都督阎公之雅望，棨戟遥临；宇文新州之懿范，襜帷暂驻。十旬休假，胜友如云；千里逢迎，高朋满座。腾蛟起凤，孟学士之词宗；紫电青霜，王将军之武库。家君作宰，路出名区；童子何知，躬逢胜饯。

时维九月，序属三秋。潦水尽而寒潭清，烟光凝而暮山紫。俨骖騑于上路，访风景于崇阿。临帝子之长洲，得天人之旧馆。层峦耸翠，上出重霄；飞阁流丹，下临无地。鹤汀凫渚，穷岛屿之萦回；桂殿兰宫，即冈峦之体势。

披绣闼，俯雕甍，山原旷其盈视，川泽纡其骇瞩。闾阎扑地，钟鸣鼎食之家；舸舰弥津，青雀黄龙之舳。云销雨霁，彩彻区明。落霞与孤鹜齐飞，秋水共长天一色。渔舟唱晚，响穷彭蠡之滨，雁阵惊寒，声断衡阳之浦。

遥襟甫畅，逸兴遄飞。爽籁发而清风生，纤歌凝而白云遏。睢园绿竹，气凌彭泽之樽；邺水朱华，光照临川之笔。四美具，二难并。穷睇眄于中天，极娱游于暇日。天高地迥，觉宇宙之无穷；兴尽悲来，识盈虚之有数。望长安于日下，目吴会于云间。地势极而南溟深，天柱高而北辰远。关山难越，谁悲失路之人；萍水相逢，尽是他乡之客。怀帝阍而不见，奉宣室以何年？

嗟乎！时运不齐，命途多舛。冯唐易老，李广难封。屈贾谊于长沙，非无圣主；窜梁鸿于海曲，岂乏明时？所赖君子见机，达人知命。老当益壮，宁移白首之心？穷且益坚，不坠青云之志。酌贪泉而觉爽，处涸辙以犹欢。北海虽赊，扶摇可接；东隅已逝，桑榆非晚。孟尝高洁，空余报国之情；阮籍猖狂，岂效穷途之哭！

勃，三尺微命，一介书生。无路请缨，等终军之弱冠；有怀投笔，慕宗悫之长风。舍簪笏于百龄，奉晨昏于万里。非谢家之宝树，接孟氏之芳邻。他日趋庭，叨陪鲤对；今兹捧袂，喜托龙门。杨意不逢，抚凌云而自惜；钟期既遇，奏流水以何惭？

呜呼！胜地不常，盛筵难再；兰亭已矣，梓泽丘墟。临别赠言，幸承恩于伟饯；登高作赋，是所望于群公。敢竭鄙怀，恭疏短引；一言均赋，四韵俱成。请洒潘江，各倾陆海云尔。

#align(center)[
  滕王高阁临江渚，佩玉鸣鸾罢歌舞。\
  画栋朝飞南浦云，珠帘暮卷西山雨。\
  闲云潭影日悠悠，物换星移几度秋。\
  阁中帝子今何在？槛外长江空自流。\
]

// appendix by freezing last-slide-number
#show: appendix

== 附注 <touying:unoutlined>

#slide[
  - 在仓库根目录编译基础模板
    ```sh
    typst compile --root . template/main.typ
    ```
  - 编译示例时加上 `--input notes=right` 可在右侧查看演讲备注。

  - 本模板改编自 #link("https://github.com/sjtug/touying-sjtu")。
  - 使用 `@touying` 插入引用，下一页会列出对应的文献。@touying
]

== 参考文献 <touying:unoutlined>

#slide(config: config-common(slide-level: 2))[
  #bibliography("ref.bib", title: none, style: "gb-7714-2015-numeric")
]

== 结束页 <touying:unoutlined>

#end-slide(config: blue-library)[
  感谢聆听

  Thanks for your attention!
]

#end-slide-solid[
  感谢聆听

  Thanks for Listening!
]
