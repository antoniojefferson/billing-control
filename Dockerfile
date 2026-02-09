FROM ruby:3.3.0-bullseye

ENV DEBIAN_FRONTEND=noninteractive \
    PROJECT_ROOT=/app \
    RAILS_ENV=development \
    NODE_VERSION=22 \
    BUNDLER_VERSION=2.7.1

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential curl gnupg2 ca-certificates \
    libsqlite3-dev sqlite3 \
    libpq-dev libxml2-dev libxslt1-dev imagemagick git tzdata \
  && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - && \
    curl -fsSL https://dl.yarnpkg.com/debian/pubkey.gpg | gpg --dearmor -o /usr/share/keyrings/yarnkey.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/yarnkey.gpg] https://dl.yarnpkg.com/debian/ stable main" > /etc/apt/sources.list.d/yarn.list && \
    apt-get update && apt-get install -y --no-install-recommends nodejs yarn && \
    rm -rf /var/lib/apt/lists/*

WORKDIR $PROJECT_ROOT

COPY Gemfile Gemfile.lock ./

RUN gem install bundler -v "$BUNDLER_VERSION" --no-document || true
RUN bundle config set --local path 'vendor/bundle' && bundle install --jobs 4 --retry 3

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile --network-timeout 600000

COPY . ./

RUN mkdir -p tmp/pids tmp/cache log public/uploads db && chmod -R 777 tmp log public db

COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["bin/rails", "server", "-b", "0.0.0.0"]