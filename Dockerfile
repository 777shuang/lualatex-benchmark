# ベースイメージの指定
FROM nim AS builder

# コンテナ内の作業ディレクトリを指定（なければ自動作成される）
WORKDIR /app

# リポジトリのルート全体をコンテナの /app にコピーする場合
COPY . .

RUN nimble build

FROM texlive/texlive AS final
WORKDIR /app
COPY --from=builder /app/lualatex_benchmark /app/lualatex_benchmark
RUN apt update && \
    apt install -y rsync && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* && \
    chmod +x lualatex_benchmark