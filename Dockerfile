FROM python:3.12-slim

# Install git and clean up apt cache to keep image small
RUN apt-get update
RUN apt-get install -y --no-install-recommends git
RUN rm -rf /var/lib/apt/lists/*

RUN pip install rockstar

WORKDIR /app

COPY scripts/ ./scripts/
COPY entrypoint.sh .
RUN chmod +x entrypoint.sh

ENTRYPOINT ["./entrypoint.sh"]