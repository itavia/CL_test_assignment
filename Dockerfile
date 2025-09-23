FROM  ruby:3.4-alpine

RUN apk add \
    build-base \
    yaml-dev \
    postgresql-dev \
    tzdata \
    nodejs \
    libxml2-dev \
    libxslt-dev

WORKDIR /app

COPY Gemfile Gemfile.lock ./

RUN bundle install --jobs=$(nproc) --retry=3

COPY . .

COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]

EXPOSE 3000
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]