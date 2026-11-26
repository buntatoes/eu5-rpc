# frozen_string_literal: true
# SPDX-License-Identifier: EPL-2.0

require "rake/testtask"

Rake::TestTask.new(:test) do |t|
  t.libs << "test"
  t.libs << "lib"
  t.test_files = FileList["test/**/test_*.rb"]
  t.warning = true
end

task default: :test
