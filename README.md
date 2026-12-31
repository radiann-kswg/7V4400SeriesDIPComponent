<a href="https://github.com/radiann-kswg/LustrousTechnica_Instrument"><picture><source media="(prefers-color-scheme: dark)" srcset="branding/nameplate/LustrousTechnica-Instrument-nameplate-light.svg"><img src="branding/nameplate/LustrousTechnica-Instrument-nameplate.svg" alt="LustrousTechnica Instrument" width="300"></picture></a>

# 7V4400SeriesDIPComponent

[登録8型番の検証計画](docs/VALIDATION.md) · 試作範囲と端子は未決

LustrousTechnica 7V44 series: quaternary logic ICs as DIP-compatible PCB components (12 V supply, four equally spaced levels from 0 to 10 V).

ラストラステクニカ・インストゥルメントの4値論理IC基板 `7V44` 系列です。小さなPCB基板をDIP互換部品として扱い、7400シリーズや4000シリーズのようなロジックICとして使える形を目指します。

本リポジトリは4値系の仕様と設計を管理します。他系列の仕様は [3値系](https://github.com/radiann-kswg/7V3400SeriesDIPComponent) と [5値系](https://github.com/radiann-kswg/7V5400SeriesDIPComponent) の各リポジトリを参照してください。

## ひと目でわかる 7V44

| 問い | 答え |
|---|---|
| どんな部品か | 0〜10 V を正確に3等分した4段（0、10/3、20/3、10 V）で、1桁の4値（W／X／Y／Z）を表す論理ICです。DIP互換の小さな基板で作ります |
| 何ができるか | 04 インバータ、00 NMIN、02 NMAX、900 表示・入力を、それぞれAL／ISの2方式で検討しています（登録8型番）。機能は検討例です |
| 2つの方式 | AL は最後まで多値電圧のまま処理し、IS は内部で二値に符号化してから出力で4値に戻します（考え方は3値系と同じ） |
| 今どこまで | 公称論理レベルは正式仕様です。回路の詳細設計は3値系の試作後で、[検証計画](docs/VALIDATION.md)（図5）は計画案です |
| 読む順番 | この README → [仕様概要](docs/SPEC.md) → [検証計画](docs/VALIDATION.md) |

## 現在の状態

**7V44の公称論理レベルは、固定10 Vを正確に3等分した4段階です。** [2026-12-19の所有者承認（#4）](https://github.com/radiann-kswg/7V4400SeriesDIPComponent/issues/4#issuecomment-7862207951) に基づき、12 V単電源で0 V、10/3 V、20/3 V、10 Vを使います。

4値系の詳細設計は3値系の試作後に進めます。基板は未試作で、出力精度や遅延などの性能は未測定です。

## 電気的仕様と設計目標

| 項目 | 仕様・目標 |
|---|---|
| 電源 | 12V単電源（動作範囲の目標: 10.8〜13.2V） |
| 公称論理レベル（正式仕様） | 0、10/3、20/3、10 V（固定） |
| 平衡4進の表記 | −3 / −1 / +1 / +3（上記電圧に順に対応） |
| 入力しきい値の設計値 | 5/3、5、25/3 V（隣接レベルの中点） |
| 出力レベル誤差の目標 | 定格負荷時 ±0.25V以内 |
| ノイズマージンの見積もり | 全境界で約1.417 V（出力誤差のみ考慮） |
| 基板形状 | 列間隔7.62mm、2.54mmピッチ、幅20 mm以下、長さはDIP28相当まで |
| 電源ピン | 右上 |
| GNDピン | 左下 |

![図1 論理レベルと判定境界（5 V中心）](docs/images/levels.png)

中間2段は承認コメントと図1で3.33 V／6.67 Vと表示しています。丸め表示です。5 Vは符号の判定境界です。電源下限での余裕や負荷ごとの遅延比較は [仕様概要](docs/SPEC.md#5-vを中心とする4値判定) を参照してください。

**3.3 V GPIO・I²Cへ4値信号を直結しないでください。** Raspberry Pi・ESP32の入出力条件と変換案を [3.3 V機器との接続](docs/SPEC.md#33-v機器との接続) に示します。

## 型番体系

型番は `7V44` ＋ 実装方式記号 ＋ ロジック番号 ＋ `P` です。DIPの本数は74x00シリーズと同様に型番から省略し、ピン数はデータシートとピン配置図で明示します。

**`40xx`・`45xx` は4000／4500系の既存回路と同じ機能に限って予約します。** 新規の多値独自機能には使いません。対応元と機能は[ロジック番号台帳](docs/LOGIC_NUMBERS.md)で確認できます。

- `AL`: 純多値方式。`ALpha` の略。信号が最初から最後まで多値電圧で進む
- `IS`: 実用方式。内部は二値符号化で処理し、出力で多値電圧を再生する。命名は自創作「アンオースドロジカ」の汎用素子と同じ

例:

- `7V44AL04P` / `7V44IS04P`: インバータ（74x04対応）
- `7V44AL00P` / `7V44IS00P`: NMIN（74x00対応）
- `7V44AL02P` / `7V44IS02P`: NMAX（74x02対応）

### ロジック番号の予約と保留

7400・4000・4500系の対応番号を予約し、独自機能の候補は仮予約とします。番号は数字だけを使います。`900` は表示・入力用です。`8939` は4値1桁で4本から1本を選ぶ候補です。中央の1値を必要とする番号は保留します。

登録した型番の正式割当、チャンネル数、ピン配置は未決です。割り当ての都度、既存DIP ICとの混同を調べます。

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

KiCadの基板エディターでSVGをグラフィックとして `F.SilkS` に取り込み、原寸で字間、1番ピン表示、電源表示との間隔を確認します。烙印は、ラストラステクニカ・インストゥルメントの紋章（[`docs/brand/`](docs/brand/README.md)）と型番を組み合わせます（図6）。紋章の SVG も単色なので、同じ手順で `F.SilkS` に取り込めます。基板上の大きさと位置は基板ごとに決めます（基板にはまだ取り込んでいません）。README の冒頭と資料の表紙には、紋章と社名を並べた[銘板](branding/nameplate/README.md)を使います。

![図6 烙印（紋章と PenchantManufacture の字）](docs/images/brand.png)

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
│   ├── SPEC.md
│   ├── DESIGN.md     # 詳細設計時に作成
│   ├── images/
│   └── datasheets/   # 型番ごとのデータシート（予定）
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
| ラストラステクニカ・インストゥルメントの紋章・ロゴ（[`docs/brand/`](docs/brand/README.md)）と銘板（[`branding/nameplate/`](branding/nameplate/README.md)） | [CC BY-NC 4.0](LICENSE-BRANDING.md) |

## 無保証

本リポジトリの設計データと文書は現状のまま提供され、動作、性能、特定用途への適合性について保証しません。基板製造、部品実装、電源投入を含む利用は、利用者自身の責任で行ってください。
