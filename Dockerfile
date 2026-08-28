FROM debian:12

RUN apt-get update && \
    apt-get install -y \
        build-essential \
        make \
        procps \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY . .

RUN make

CMD ["./server"]