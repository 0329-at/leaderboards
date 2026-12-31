# Some of Steep's gems have a C part, so they are built where a compiler is.
FROM ruby:trixie AS checker
RUN gem install steep && rm -rf "$GEM_HOME/cache"

FROM ruby:slim-trixie AS cruby-app
FROM cruby-app AS cruby-dev
COPY --from=checker /usr/local/bundle /usr/local/bundle

FROM cruby-app AS yjit-app
FROM cruby-dev AS yjit-dev
