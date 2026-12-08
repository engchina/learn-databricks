# 書店の日報で学ぶ Databricks Free Edition

**ブラウザーだけで進める、全 60 章の日本語ハンズオン**

神田店と上野店の二つの書店から、毎日注文の伝票（原票）が届きます。最初の 3 営業日分の原票は 6 枚、合計 11,300 円です。後から上野店の第 102 号の注文が 1 冊から 2 冊に訂正され、売上は 800 円増えて 12,100 円になります。本書では、この小さな日報を題材に、Databricks Free Edition の SQL エディタ、カタログ、ボリューム、Delta テーブル、ダッシュボード、ノートブック、Lakeflow のパイプラインとジョブを、一つずつ実際に操作して身につけます。

[第 1 章から始める](course/01-start/ch01.md)　｜　[書籍版 PDF](book/learn-databricks-ja.pdf)　｜　[検証記録](verification/README.md)

### 本書の使い方

1. Databricks Free Edition にサインアップし、ワークスペースを開いた状態から始めます。サインアップの手順は扱いません。パソコンにソフトウェアを入れる必要はなく、ブラウザーだけで進められます。
2. 章は順番に進めてください。各章の最初の「この章の前提」に、前の章までに作っておく表やファイルを書いています。
3. SQL は、特に断りがない限り **SQL エディタ** に入力し、「すべてを実行」で実行します。ノートブック、パイプラインのソースファイル、ジョブのタスクに入力する章では、各章の冒頭の「入力する場所」にそう書いています。
4. 表やファイルの名前は、`workspace.bookshop.orders` のように カタログ.スキーマ.名前 の三つの階層で書きます。本書で作るものは、すべて workspace カタログの bookshop で始まるスキーマに置きます。
5. 「実行結果」は、本書の制作時に Free Edition の実際のワークスペースで実行し、画面に表示された結果をそのまま掲載したものです。時刻や ID など、実行のたびに変わる値は読者の画面と一致しません。
6. 章末の練習は、まず自分で SQL を書いてから解答と見比べてください。「正解の確かめ方」に、結果のどこを見れば正しいと判断できるかを書いています。
7. 図のメールアドレス、ワークスペースの識別番号、パイプライン・ジョブ・ランの ID、所有者や実行者の名前、フォルダーのパスはぼかしています。赤い枠は、本書で書き加えた注目箇所です。

教材の SQL は [sql](sql)（本文）と [practice](practice)（章末の解答）、パイプラインのソースファイルは [pipelines](pipelines)、ノートブックは [notebooks](notebooks)、原票の CSV は [data](data) にあります。

### 第1部　ワークスペースに慣れる

- [第1章　ワークスペースに入り、最初の SQL を実行する](course/01-start/ch01.md)
- [第2章　SQL ウェアハウスの状態を確かめる](course/01-start/ch02.md)
- [第3章　カタログを開き、三つの階層を読む](course/01-start/ch03.md)
- [第4章　書店用のスキーマを作る](course/01-start/ch04.md)
- [第5章　ボリュームを作り、原票をアップロードする](course/01-start/ch05.md)
- [第6章　ボリュームのファイルを SQL で読む](course/01-start/ch06.md)
- [第7章　列の型を決めて CSV を読む](course/01-start/ch07.md)
- [第8章　原票を Delta テーブルに保存する](course/01-start/ch08.md)
- [第9章　単価と冊数から明細金額を求める](course/01-start/ch09.md)
- [第10章　店舗別の小計を全店合計と照合する](course/01-start/ch10.md)

### 第2部　SQL で日報を組み立てる

- [第11章　営業日の範囲で絞り込む](course/02-sql/ch11.md)
- [第12章　書籍マスターを作って注文と結ぶ](course/02-sql/ch12.md)
- [第13章　マスターにない書籍を見つける](course/02-sql/ch13.md)
- [第14章　ビューで計算式に名前を付ける](course/02-sql/ch14.md)
- [第15章　欠損と範囲外の値を数える](course/02-sql/ch15.md)
- [第16章　制約で不正な伝票を止める](course/02-sql/ch16.md)
- [第17章　共通テーブル式で手順を分けて書く](course/02-sql/ch17.md)
- [第18章　ウィンドウ関数で営業日の累計を出す](course/02-sql/ch18.md)
- [第19章　店舗を列に並べて日報の表にする](course/02-sql/ch19.md)
- [第20章　クエリーを保存し、パラメーターで店舗を切り替える](course/02-sql/ch20.md)

### 第3部　Delta Lake で訂正を扱う

- [第21章　訂正票をアップロードして読む](course/03-delta/ch21.md)
- [第22章　テーブルの履歴を読む](course/03-delta/ch22.md)
- [第23章　作業用のコピーで一行を更新する](course/03-delta/ch23.md)
- [第24章　タイムトラベルで訂正前と比べる](course/03-delta/ch24.md)
- [第25章　MERGE で訂正を反映する](course/03-delta/ch25.md)
- [第26章　同じ訂正をもう一度反映しても変わらないことを確かめる](course/03-delta/ch26.md)
- [第27章　改訂番号で最新の伝票を選ぶ](course/03-delta/ch27.md)
- [第28章　二重に取り込んだ伝票を見つけて取り除く](course/03-delta/ch28.md)
- [第29章　誤って消した行を RESTORE で戻す](course/03-delta/ch29.md)
- [第30章　訂正後の日報を原票から検算する](course/03-delta/ch30.md)

### 第4部　カタログで管理し、実行を振り返る

- [第31章　カタログエクスプローラーで表の詳細を見る](course/04-govern/ch31.md)
- [第32章　表と列に説明を書く](course/04-govern/ch32.md)
- [第33章　タグで表を分類する](course/04-govern/ch33.md)
- [第34章　リネージで表の由来をたどる](course/04-govern/ch34.md)
- [第35章　権限を確かめ、読み取り権限を付けて外す](course/04-govern/ch35.md)
- [第36章　情報スキーマで表と列の一覧を調べる](course/04-govern/ch36.md)
- [第37章　クエリー履歴で実行を振り返る](course/04-govern/ch37.md)
- [第38章　クエリープロファイルで処理時間を読む](course/04-govern/ch38.md)
- [第39章　EXPLAIN で実行計画を読む](course/04-govern/ch39.md)
- [第40章　システムテーブルで作業の記録を集計する](course/04-govern/ch40.md)

### 第5部　可視化とノートブック

- [第41章　結果に棒グラフを付ける](course/05-visualize/ch41.md)
- [第42章　ダッシュボードに日報を並べる](course/05-visualize/ch42.md)
- [第43章　日付で絞り込むフィルターを付ける](course/05-visualize/ch43.md)
- [第44章　ダッシュボードを公開し、最新の数字に更新する](course/05-visualize/ch44.md)
- [第45章　合計がずれたら知らせるアラートを作る](course/05-visualize/ch45.md)
- [第46章　ノートブックで SQL とメモを並べる](course/05-visualize/ch46.md)
- [第47章　Python のセルで同じ集計をする](course/05-visualize/ch47.md)
- [第48章　ウィジェットで店舗を選べるようにする](course/05-visualize/ch48.md)
- [第49章　ノートブックの集計をテーブルに保存する](course/05-visualize/ch49.md)
- [第50章　Genie に日報のことを質問する](course/05-visualize/ch50.md)

### 第6部　Lakeflow でパイプラインとジョブを組む

- [第51章　パイプラインを作り、原票を読む表を定義する](course/06-lakeflow/ch51.md)
- [第52章　ストリーミングテーブルで新しい原票だけを取り込む](course/06-lakeflow/ch52.md)
- [第53章　依存する表を定義し、グラフを読む](course/06-lakeflow/ch53.md)
- [第54章　エクスペクテーションで品質を測る](course/06-lakeflow/ch54.md)
- [第55章　AUTO CDC で訂正を反映する](course/06-lakeflow/ch55.md)
- [第56章　パイプラインを再実行しても金額が変わらないことを確かめる](course/06-lakeflow/ch56.md)
- [第57章　ジョブでパイプラインと検算をつなぐ](course/06-lakeflow/ch57.md)
- [第58章　失敗した検算タスクの原因を探す](course/06-lakeflow/ch58.md)
- [第59章　閉店報告を直し、失敗したタスクだけを修復する](course/06-lakeflow/ch59.md)
- [第60章　原票から日報まで、通しで検算して締める](course/06-lakeflow/ch60.md)

### 検証について

本書の SQL は、2026 年 12 月に Databricks Free Edition の実際のワークスペース（SQL ウェアハウス Serverless Starter Warehouse、版 2026.47）で、本文と章末の練習を手順ごとに実行して確かめました。手順ごとの SQL と画面に表示された結果は [verification](verification/README.md) に、画面操作の記録は [verification/ui-notes.md](verification/ui-notes.md) にあります。全 60 章の本文と章末の練習を実機で実行し、実行結果の欄 273 か所はすべて記録から書き込んでいます。図は 216 枚で、すべて実機の日本語の画面です。本書で試していないことは、各章の検証記録の最後にまとめています。
