# frozen_string_literal: true

class DiscourseRfd::CreateRfd
  include Service::Base

  params do
    attribute :topic_id, :integer

    validates :topic_id, presence: true
  end

  model :topic
  policy :in_rfd_category
  policy :not_already_rfd
  transaction { model :rfd, :create_rfd }

  private

  def fetch_topic(params:)
    Topic.find_by(id: params.topic_id)
  end

  def in_rfd_category(topic:)
    DiscourseRfd.category_ids.include?(topic.category_id)
  end

  def not_already_rfd(topic:)
    !DiscourseRfd::Rfd.exists?(topic_id: topic.id)
  end

  def create_rfd(topic:)
    DiscourseRfd::Rfd.create!(
      topic:,
      number: DiscourseRfd::Rfd.next_number,
      state: :ideation,
      state_changed_at: Time.zone.now,
    )
  end
end
