# frozen_string_literal: true

class DiscourseRfd::ChangeState
  include Service::Base

  params do
    attribute :topic_id, :integer
    attribute :state, :string

    validates :topic_id, presence: true
    validates :state, inclusion: { in: DiscourseRfd::Rfd.states.keys }
  end

  model :rfd
  policy :can_change_state

  only_if(:state_is_different) do
    transaction do
      step :update_state
      step :add_small_action
    end
  end

  private

  def fetch_rfd(params:)
    DiscourseRfd::Rfd.includes(:topic).find_by(topic_id: params.topic_id)
  end

  def can_change_state(guardian:, rfd:)
    guardian.can_change_rfd_state?(rfd)
  end

  def state_is_different(rfd:, params:)
    rfd.state != params.state
  end

  def update_state(rfd:, params:)
    rfd.update!(state: params.state, state_changed_at: Time.zone.now)
  end

  def add_small_action(rfd:, guardian:)
    # Authorization already happened in the policy; a closed topic must not block the record.
    rfd.topic.add_small_action(guardian.user, "rfd_state_#{rfd.state}", nil, skip_guardian: true)
  end
end
