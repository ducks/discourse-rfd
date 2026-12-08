# frozen_string_literal: true

class DiscourseRfd::Supersede
  include Service::Base

  params do
    attribute :topic_id, :integer
    attribute :superseded_by_number, :integer

    validates :topic_id, presence: true
    validates :superseded_by_number, presence: true
  end

  model :rfd
  model :replacement
  policy :can_supersede
  policy :can_see_replacement
  policy :not_self

  transaction do
    step :link_replacement
    only_if(:should_abandon) { step :abandon }
    step :add_small_action
  end

  private

  def fetch_rfd(params:)
    DiscourseRfd::Rfd.includes(:topic).find_by(topic_id: params.topic_id)
  end

  def fetch_replacement(params:)
    DiscourseRfd::Rfd.includes(:topic).find_by(number: params.superseded_by_number)
  end

  def can_supersede(guardian:, rfd:)
    guardian.can_manage_rfd?(rfd)
  end

  def can_see_replacement(guardian:, replacement:)
    guardian.can_see_topic?(replacement.topic)
  end

  def not_self(rfd:, replacement:)
    rfd.id != replacement.id
  end

  def link_replacement(rfd:, replacement:)
    rfd.update!(superseded_by: replacement)
  end

  def should_abandon(rfd:)
    !rfd.state_committed? && !rfd.state_abandoned?
  end

  def abandon(rfd:)
    rfd.update!(state: :abandoned, state_changed_at: Time.zone.now)
  end

  def add_small_action(rfd:, replacement:, guardian:)
    rfd.topic.add_moderator_post(
      guardian.user,
      nil,
      post_type: Post.types[:small_action],
      action_code: "rfd_superseded",
      skip_guardian: true,
      custom_fields: {
        "action_code_path" => replacement.topic.relative_url,
      },
    )
  end
end
