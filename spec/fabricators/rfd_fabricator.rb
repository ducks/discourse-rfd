# frozen_string_literal: true

Fabricator(:discourse_rfd_rfd, class_name: "DiscourseRfd::Rfd") do
  topic
  number { sequence(:discourse_rfd_number, 1) }
  state :ideation
  state_changed_at { Time.zone.now }
end

Fabricator(:discourse_rfd_cosponsor, class_name: "DiscourseRfd::Cosponsor") do
  rfd { Fabricate(:discourse_rfd_rfd) }
  user
end
