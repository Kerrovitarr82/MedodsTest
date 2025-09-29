FROM ruby:3.4.6

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential libpq-dev nodejs && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

EXPOSE ${PORT}

CMD ["rails", "server", "-b", "0.0.0.0", "-p", "${PORT}"]


