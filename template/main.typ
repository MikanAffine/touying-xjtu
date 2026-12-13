#import "@preview/touying:0.6.1": *
#import "../lib.typ": *

#show: xjtu-theme.with(
  palette: "red", // 或 "blue"
  campus: "gate", // 或 "library"
  campus-opacity: 15%,
  config-info(
    title: [西安交通大学演示文稿],
    subtitle: [Touying for XJTU],
    author: [汇报人],
    date: datetime.today(),
    institution: [西安交通大学],
  ),
)

#title-slide()

#outline-slide()

= The section I

== Slide I / i

Slide content.

= The section II

== Slide II / i

Slide content.

== Slide II / ii

Slide content.

= The section III

== Slide III / i

Slide content.

== Slide III / ii

Slide content.

== Slide III / iii

Slide content.

= The section IV

== Slide IV / i

Slide content.

== Slide IV / ii

Slide content.

== Slide IV / iii

Slide content.

== Slide IV / iv

Slide content.

== End <touying:unoutlined>

#end-slide[
  感谢聆听
]
