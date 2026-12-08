# frozen_string_literal: true

module DiscourseRfd
  module GuardianExtension
    # Author or staff: supersede the RFD and remove other co-sponsors.
    def can_manage_rfd?(rfd)
      return false if !authenticated? || !can_see_topic?(rfd.topic)
      is_staff? || rfd_author?(rfd)
    end

    def can_change_rfd_state?(rfd)
      can_manage_rfd?(rfd) || (can_see_topic?(rfd.topic) && rfd.cosponsor?(user))
    end

    def can_cosponsor_rfd?(rfd)
      authenticated? && can_see_topic?(rfd.topic) && !rfd_author?(rfd)
    end

    def can_remove_rfd_cosponsor?(rfd, cosponsor_user)
      can_manage_rfd?(rfd) || (authenticated? && cosponsor_user.id == user.id)
    end

    private

    def rfd_author?(rfd)
      authenticated? && rfd.topic.user_id == user.id
    end
  end
end
