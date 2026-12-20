FROM rocker/shiny:4.5.2

RUN apt-get update && apt-get install -y \
    python3 \
    python3-venv \
    python3-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    && rm -rf /var/lib/apt/lists/*

RUN install2.r --error --skipinstalled \
    shiny bslib reticulate plotly DT dplyr

WORKDIR /app

COPY requirements.txt .

RUN python3 -m venv /opt/venv && \
    /opt/venv/bin/pip install --no-cache-dir -r requirements.txt

ENV RETICULATE_PYTHON=/opt/venv/bin/python

COPY . .

EXPOSE 10000

CMD ["Rscript", "-e", "shiny::runApp('/app', host='0.0.0.0', port=as.integer(Sys.getenv('PORT', '10000')))"]