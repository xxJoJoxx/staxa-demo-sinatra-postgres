FROM ruby:3.3-slim AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential libpq-dev && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle config set --local deployment true && \
    bundle config set --local without 'development test' && \
    bundle install

COPY . .

# --- Final stage ---
FROM ruby:3.3-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 && \
    rm -rf /var/lib/apt/lists/*

RUN useradd --create-home appuser
WORKDIR /app

COPY --from=builder /app /app

RUN chown -R appuser:appuser /app
USER appuser

ENV BUNDLE_DEPLOYMENT=true \
    BUNDLE_PATH=/app/vendor/bundle \
    BUNDLE_WITHOUT=development:test \
    PORT=4567

CMD ["sh", "-c", "bundle exec rake db:migrate && bundle exec ruby seed.rb && bundle exec puma -b tcp://0.0.0.0:${PORT}"]
