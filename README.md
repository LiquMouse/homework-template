# homework-template

一套用于课程作业的 LaTeX 模板：中文正文版式、代码块样式、题目自动编号，
以及**通用 unified diff 整行背景着色**（`\diffinput`）。

最初抽出自我自己的课程作业，之后所有作业都用它开新的。

## 内容

| 文件 | 作用 |
| --- | --- |
| `main.tex` | 作业正文骨架：填 `\hwsetup`，然后从 `\question{...}` 开始写 |
| `hwstyle.sty` | 版式包：ctex + Fandol/NewTX/DejaVu 字体、2cm 页边距、`lstset` 代码块样式、`\hwsetup` / `\makehwtitle` / `\question` |
| `diffbg.sty` | diff 着色包：`\diffinput[选项]{文件.diff}`，按行首 `-` / `+` / `@@` / `---` 自动整行上色 |
| `sample.diff` | 演示用样例 diff（`new-hw.sh` 建新作业时会删掉） |
| `new-hw.sh` | 一键从模板生成新作业目录 |

## 新建一份作业

把本仓库作为一个目录放进课程仓库（或直接 clone 到课程目录里）：

```bash
git clone git@github.com:LiquMouse/homework-template.git _template
cd ~/homework/<课程目录>
```

然后二选一：

```bash
bash _template/new-hw.sh hw02 "作业 2"              # 自动建 hw02/ 并写好作业名
bash _template/new-hw.sh hw02 "作业 2" "操作系统"    # 顺便换课程名

# 或者手动：
cp -r _template hw02 && cd hw02 && rm -f main.aux main.log main.pdf main.synctex.gz sample.diff
```

编译：

```bash
cd hw02
xelatex main.tex      # 跑两遍，或用 latexmk -xelatex main.tex
```

> 依赖：XeLaTeX + TeX Live 自带宏包（`ctex`、`listings`、`lstlinebgrd`、`xcolor`、`newtx`、`fandol`），不需要额外安装。

## 正文里常用的四个东西

### 1. 标题信息

```latex
\hwsetup{
  course = <课程名>,     % 与 title 拼成「<课程名><作业名>」
  title  = 作业 2,
  author = <姓名>,
  id     = <学号>,
  class  = <班级>,
}
\makehwtitle
```

### 2. 题目自动编号

```latex
\question{文件合并}     % 渲染成  Q1: 文件合并，自动递增
```

### 3. 普通代码块

全局样式已在 `hwstyle` 里设好（`\small\ttfamily`、单线圆角框、左侧行号、保留空格），
内容直接写 `lstlisting`，需要标题/去行号就加选项：

```latex
\begin{lstlisting}[title=Word\_Class1.txt,numbers=none]
20150101 x
\end{lstlisting}
```

注意 `title=` 里的下划线要转义成 `\_`。

### 4. diff 整行着色

```latex
\diffinput[title=changes.diff]{changes.diff}
```

- 任何 unified diff 文件都可以，**不用**手工列行号、不用预处理脚本；
- 识别规则：`---` / `+++` 浅灰、`@@` 浅蓝、`-` 浅红、`+` 浅绿，其余（上下文行、`\ No newline at end of file`）不上色；
- 行号用 listings 的行号，`keepspaces=true` 保证 `-`/`+` 后面的缩进原样保留；
- 想换配色，在导言区覆盖即可：

```latex
\definecolor{diffdelbg}{HTML}{FFD9D9}
\definecolor{diffaddbg}{HTML}{D9FFD9}
```

## 已知取舍

- **折行**：`breaklines=true` 时被折断的续行没有底色（listings 层面无法判断续行属于哪一条 diff 行）。
  diff 里有超长行时，可以给 `\diffinput` 传 `breaklines=false`，让它整行溢出不折行。
- 想要「语法高亮 + diff 底色」得用 minted/pygments，且需要 `-shell-escape`，本模板没有走这条路。
- 页边距、字号、行距目前是写死在 `hwstyle.sty` 里的，要改直接编辑该文件。

## 在别的仓库里使用

两种方式：

1. 作为 git submodule（推荐，可随模板更新）：

```bash
git submodule add git@github.com:LiquMouse/homework-template.git _template
```

   正文导言区这样写（`input@path` 让 `hwstyle.sty` 里的 `\RequirePackage{diffbg}` 也能在 `_template/` 里找到）：

```latex
\makeatletter
\def\input@path{{../_template/}}
\makeatother
\usepackage{hwstyle}
```

2. 复制 `hwstyle.sty` + `diffbg.sty` 到作业目录，然后直接 `\usepackage{hwstyle}`。

## 许可证

MIT，见 `LICENSE`。