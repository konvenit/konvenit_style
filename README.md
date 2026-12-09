# KonvenitStyle [![CI](https://github.com/konvenit/konvenit_style/actions/workflows/ci.yml/badge.svg)](https://github.com/konvenit/konvenit_style/actions/workflows/ci.yml)

This gem checks the style for Rails projects.

## create a new version

1. bump the version number lib/konvenit_style/version.rb
```
  VERSION = "1.16.4"
```

2. commit the changes and push to master
```
git commit -am "v1.16.4" # Version number is 1.16.4
git push
```

3. Tag the new release

```
git tag -a v1.16.4 -m "Changes TODO"
git push origin v1.16.4
```

## Installation

Add this line to your Gemfile:

```ruby
gem "konvenit_style", git: "git@github.com:konvenit/konvenit_style.git", require: false
```

## Usage


add the following to the top of your `.rubocop.yml` file:

```yaml
inherit_gem:
  konvenit_style: rails/rubocop.yml
```

## Rolling out a cop

Every app inherits `rails/rubocop.yml`, so a cop enabled there fails CI in every app on its next gem
bump. A cop goes one of two ways:

- **Every file**: few offenses in existing code. Fix them in each app in the pull request that bumps
  the gem, then the cop is enabled in `rails/rubocop.yml` like any other.
- **Changed lines**: too many offenses to fix at once. The cop is listed in `rails/rubocop.yml` with
  `Enabled: false` and its settings, and the workflow below runs it with `--only` on the lines a pull
  request adds. Existing code stays as it is until someone changes it.

Measure first: run the cop against katalysator and put the offense count in the pull request. As a
rule of thumb, up to about 30 offenses goes to every file.

### Changed lines workflow

Add this workflow to your app. When a cop is added to the changed lines group in `rails/rubocop.yml`,
add it to the `--only` list here as well, in the pull request that bumps the gem.

```yaml
# .github/workflows/changed_lines.yml
name: Changed lines

on: pull_request

jobs:
  changed_lines:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pull-requests: write
    steps:
      - uses: actions/checkout@v4
      - uses: ruby/setup-ruby@v1
        with:
          bundler-cache: true
      - uses: reviewdog/action-rubocop@v2
        with:
          skip_install: true
          use_bundler: true
          rubocop_flags: >-
            --only Konvenit/CommentLength,Konvenit/TicketReferenceComment,Konvenit/TodoComment,Konvenit/HelperMethod,Konvenit/Sleep,Konvenit/UnrestrictedPermit,Konvenit/UnpairedBangMethod,Layout/LineLength,Metrics/MethodLength,Naming/PredicatePrefix,Rails/Date,Rails/HasManyOrHasOneDependent,Rails/PluckId,Rails/TimeZone,Style/GuardClause,Style/ImplicitRuntimeError,Style/OpenStructUse,Performance/CollectionLiteralInLoop,Performance/MapCompact,Performance/SelectMap,Performance/Sum,RSpec/AnyInstance,RSpec/ContextWording,RSpec/ExampleWording,RSpec/NamedSubject,RSpec/VerifiedDoubles,Capybara/RSpec/VisibilityMatcher
          only_changed: true
          reporter: github-pr-review
          filter_mode: added
          fail_level: any # rubocop "convention" offenses are reported as INFO
```

`--only` runs a cop even when it is disabled, with the settings from `rails/rubocop.yml`. To check your
changed files locally (this reports every line of those files, not only the changed ones):

```
bundle exec rubocop --only Layout/LineLength,Metrics/MethodLength $(git diff --name-only master -- '*.rb')
```

## Custom cops

### Konvenit/CommentLength

Limits full-line comment blocks to 2 lines. Magic comments, rubocop directives and
`annotate` blocks are ignored. Runs on changed lines only, see above.

### Konvenit/TodoComment

No `TODO`, `FIXME` or `HACK` notes in comments: track them as tickets. Runs on changed lines only.

### Konvenit/TicketReferenceComment

No ticket numbers in comments: ticket context belongs in commits, branches and pull requests. `Pattern`
is the regular expression of a ticket number, `\bMP-\d+\b` by default. Runs on changed lines only.

### Konvenit/BooleanCast

`to_bool` instead of `ActiveRecord::Type::Boolean.new.cast`: `to_bool` raises on a value it does not
recognise, where `cast("flase")` returns `true`.

### Konvenit/DeliverNow

`deliver_later` instead of `deliver_now` under `app/`, so a slow mail server never holds up a request.

### Konvenit/HelperMethod

No `helper_method` in controllers: move the method into a presenter. `AllowedMethods` lists the
accessors that stay, `current_user` by default. Runs on changed lines only.

### Konvenit/Sleep

No `sleep` in jobs and specs: Capybara matchers wait on their own, and a job re-enqueues itself with a
delay. Runs on changed lines only.

### Konvenit/StartsWithAlias

`start_with?`/`end_with?` instead of the ActiveSupport aliases `starts_with?`/`ends_with?`.
Autocorrectable.

### Konvenit/UnrestrictedPermit

No `permit!` and no open hash (`metadata: {}`) in strong parameters: both accept every key. Specs are
excluded, they build parameters for tests. Runs on changed lines only.

### Konvenit/MemoizedFindBy

No `@x ||= find_by(...)`: `||=` runs the query again on every call while the record does not exist.
Memoize with `return @x if defined?(@x)`.

### Konvenit/UnpairedBangMethod

A bang method needs its non-bang counterpart in the same class: `process_payment!` without
`process_payment` is wrong. `AllowedMethods` lists the framework methods a class may override, such
as `save!`. Runs on changed lines only.
