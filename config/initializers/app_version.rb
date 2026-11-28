# frozen_string_literal: true

# Application version, read from the VERSION file at the repository root.
# Release flow: bump VERSION, commit, then `git tag "v$(cat VERSION)"`.
module DecidimCujae
  VERSION = Rails.root.join("VERSION").read.strip.freeze
end
