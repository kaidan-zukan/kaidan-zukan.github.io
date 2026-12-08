# 怪談図鑑

ホラー系YouTuberが紹介した怪談・心霊スポット・心霊写真・映像・都市伝説の図鑑サイト。運営: 怪談図鑑 編集部(仮)。

- `index.html` サイト本体(静的ページ。GitHub Pages で公開)
- `config.js` 投票用 Supabase の接続先(URL と anon key)
- `supabase-setup.sql` 投票テーブルの作成SQL

## 投票のしくみ
Supabase の匿名ログインで、ブラウザごとに1項目1票。平均は3票以上で表示。
Supabase 側で Authentication > Sign In / Providers の「Anonymous sign-ins」を有効にする必要があります。
