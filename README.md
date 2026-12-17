# 7V4400SeriesDIPComponent

LustrousTechnica 7V44 series: quaternary logic ICs as DIP-compatible PCB components (12V, balanced quaternary 0/3/9/12V levels).

ラストラステクニカ・インストゥルメントの4値論理IC基板 `7V44` 系列です。小さなPCB基板をDIP互換部品として扱い、7400シリーズや4000シリーズのようなロジックICとして使える形を目指します。

本リポジトリは4値系の仕様と設計を管理します。他系列の仕様は [3値系](https://github.com/radiann-kswg/7V3400SeriesDIPComponent) と [5値系](https://github.com/radiann-kswg/7V5400SeriesDIPComponent) の各リポジトリを参照してください。

## 現在の状態

構想・試作設計段階です。3値系を先行し、4値系は別規格として後から展開します。基板設計、試作、実測はまだ行われていません。本リポジトリに記載する電気的数値は設計目標であり、実測値や保証値ではありません。

## 電気的仕様の目標

| 項目 | 目標 |
|---|---|
| 電源 | 12V単電源（動作範囲の目標: 10.8〜13.2V） |
| 公称論理レベル | 0 V / 3 V / 9 V / 12 V |
| 平衡4進の表記 | −3 / −1 / +1 / +3（上記電圧に順に対応） |
| 入力しきい値の設計値 | 1.5 V / 6 V / 10.5 V（隣接レベルの中点） |
| 出力レベル誤差 | 定格負荷時 ±0.25V以内 |
| ノイズマージンの見積もり | 外側の2境界で各1.25 V、中央で2.75 V（出力誤差のみ考慮） |
| 基板形状 | 列間隔7.62mm、2.54mmピッチ、長さはDIP28相当まで |
| 電源ピン | 右上 |
| GNDピン | 左下 |

![図1 論理レベルと判定境界（6 V 基底）](docs/images/levels.png)

2026-12-17に等間隔の電圧配置から、6 Vを基底とする平衡4進の配置へ変更しました。6 Vを境に符号を判定し、1.5 Vと10.5 Vで下位値（大きさ）を判定します。公称電源時の最上位レベルは電源レールに一致します。電圧と記号の対応、各境界の計算、電源変動時の扱いは [仕様概要](docs/SPEC.md#6-vを基底とする4値判定) を参照してください。

## 型番体系

型番は `7V44` ＋ 実装方式記号 ＋ ロジック番号 ＋ `P` です。DIPの本数は74x00シリーズと同様に型番から省略し、ピン数はデータシートとピン配置図で明示します。

![図2 型番の読み方](docs/images/part_number.png)

- `AL`: 純多値方式。`ALpha` の略。信号が最初から最後まで多値電圧で進む
- `IS`: 実用方式。内部は二値符号化で処理し、出力で多値電圧を再生する。命名は自創作「アンオースドロジカ」の汎用素子と同じ

例:

- `7V44AL04P` / `7V44IS04P`: インバータ（74x04対応）
- `7V44AL00P` / `7V44IS00P`: NMIN（74x00対応）
- `7V44AL02P` / `7V44IS02P`: NMAX（74x02対応）

## 論理の定義と検証

論理の定義は、サブモジュール `logic/`（[quadit-logic](https://github.com/radiann-kswg/quadit-logic)）を参照します。検証では、公称電圧の低い順に 0〜3（`W`／`X`／`Y`／`Z`）を当てます。04 は `not_(x)`、00（NMIN）は `nmin(a, b)`（`not_(min(a, b))`）、02（NMAX）は `nmax(a, b)`（`not_(max(a, b))`） と照合します。quadit-logic の `nand`・`nor` は2ビットごとの演算で、NMIN・NMAXとは (1, 2) と (2, 1) の結果が違うため使いません。この対応は検証用の読み方で、IS方式の内部二値符号の割り当ては未決です。真理値表は未作成のため、照合は未実施です。取得は `git submodule update --init logic` です。

![図3 論理検証用サブモジュール logic/ と値・関数の対応](docs/images/logic_map.png)

## 展開方針

3値系でレベル再生と仕様化の型ができてから、4値系のゲートと表示用インターフェースへ展開します。最初の試作範囲は、3値系の結果を見て確定します。

## 基板の烙印文字

基板表面の型番には [PenchantManufacture](branding/PenchantManufacture/) の字形を使います。試作範囲は未確定です。[7V44の単色SVG](branding/silkscreen/7V44.svg) は系列名だけの字形見本です。

```sh
git submodule update --init -- branding/PenchantManufacture
```

KiCadの基板エディターでSVGをグラフィックとして `F.SilkS` に取り込み、原寸で字間、1番ピン表示、電源表示との間隔を確認します。紋章は意匠が決まるまで予約欄を残します。

## 位置づけ

7400sCCP等の他自作CPUとの共存は目的としません。4値ICは将来の4値CPUへつながる独立したファミリとして扱います。

## リポジトリ構成（予定）

```text
.
├── README.md
├── LICENSE
├── LICENSE-DOCS.md
├── LICENSE-BRANDING.md
├── docs/
│   └── SPEC.md
├── datasheets/       # 型番ごとのデータシート
├── logic/            # 論理検証用サブモジュール（quadit-logic。導入済み）
├── branding/
│   ├── PenchantManufacture/  # 烙印文字の素材（サブモジュール）
│   └── silkscreen/           # KiCad取込用の単色SVG
├── hardware/         # 型番ごとのKiCadプロジェクト、ガーバー、BOM、組立手順
├── symbols/          # KiCad用シンボル
└── footprints/       # KiCad用フットプリント
```

## ライセンス

対象ごとにライセンスを分けています。

| 対象 | ライセンス |
|---|---|
| KiCad設計データ、ガーバー、BOM | [MIT License](LICENSE) |
| データシート、組立手順、仕様文書などの文書 | [CC BY 4.0](LICENSE-DOCS.md) |
| 開発時の会話のペルソナ（[`SOUL.md`](SOUL.md)） | [CC BY-NC 4.0](ROLEPLAY-LICENSE.md) |
| PenchantManufactureの字形・組版したSVG | [CC BY 4.0・出典と変更内容](LICENSE-BRANDING.md) |
| 独自の紋章・ロゴ | [CC BY-NC](LICENSE-BRANDING.md)（版は公開前に確定） |

## 無保証

本リポジトリの設計データと文書は現状のまま提供され、動作、性能、特定用途への適合性について保証しません。基板製造、部品実装、電源投入を含む利用は、利用者自身の責任で行ってください。
