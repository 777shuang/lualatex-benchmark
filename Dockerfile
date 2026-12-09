# ベースイメージの指定
FROM nim as lualatex_benchmark

# コンテナ内の作業ディレクトリを指定（なければ自動作成される）
WORKDIR /app

# リポジトリのルート全体をコンテナの /app にコピーする場合
COPY . .

RUN nimble build

FROM texlive as final
WORKDIR /app
COPY --from=lualatex_benchmark /app/lualatex_benchmark /app/lualatex_benchmark
RUN apt update && \
    apt install -y rsync && \
    apt-get clean \
    && rm -rf /var/lib/apt/lists/*