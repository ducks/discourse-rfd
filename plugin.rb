# frozen_string_literal: true

# name: discourse-rfd
# about: Numbered Request for Discussion topics with a lifecycle state, co-sponsors and supersede links.
# meta_topic_id: TODO
# version: 0.0.1
# authors: Jake Goldsborough
# url: https://github.com/ducks/discourse-rfd
# required_version: 2026.12.0-latest

enabled_site_setting :discourse_rfd_enabled

register_asset "stylesheets/common/index.scss"

register_svg_icon "lightbulb"
register_svg_icon "comments"
register_svg_icon "file-signature"
register_svg_icon "user-plus"
register_svg_icon "user-minus"
register_svg_icon "right-left"

module ::DiscourseRfd
  PLUGIN_NAME = "discourse-rfd"

  def self.category_ids
    SiteSetting.discourse_rfd_categories.split("|").map(&:to_i)
  end
end

require_relative "lib/discourse_rfd/engine"

after_initialize do
  reloadable_patch do
    ::Guardian.prepend(DiscourseRfd::GuardianExtension)
    ::Topic.prepend(DiscourseRfd::TopicExtension)
  end

  on(:topic_created) do |topic, _opts, user|
    next if !SiteSetting.discourse_rfd_enabled
    next if !DiscourseRfd.category_ids.include?(topic.category_id)

    DiscourseRfd::CreateRfd.call(params: { topic_id: topic.id }, guardian: user.guardian)
  end

  TopicView.on_preload do |topic_view|
    next if !SiteSetting.discourse_rfd_enabled
    ActiveRecord::Associations::Preloader.new(
      records: [topic_view.topic],
      associations: {
        discourse_rfd: [:cosponsor_users, { superseded_by: :topic }, { supersedes: :topic }],
      },
    ).call
  end

  TopicList.on_preload do |topics, _topic_list|
    next if !SiteSetting.discourse_rfd_enabled
    ActiveRecord::Associations::Preloader.new(records: topics, associations: :discourse_rfd).call
  end

  add_to_serializer(
    :topic_view,
    :rfd,
    include_condition: -> do
      SiteSetting.discourse_rfd_enabled && object.topic.discourse_rfd.present?
    end,
  ) { DiscourseRfd::RfdSerializer.new(object.topic.discourse_rfd, scope:, root: false).as_json }

  add_to_serializer(
    :topic_list_item,
    :rfd_label,
    include_condition: -> { SiteSetting.discourse_rfd_enabled && object.discourse_rfd.present? },
  ) { object.discourse_rfd.label }

  add_to_serializer(
    :topic_list_item,
    :rfd_state,
    include_condition: -> { SiteSetting.discourse_rfd_enabled && object.discourse_rfd.present? },
  ) { object.discourse_rfd.state }

  add_filter_custom_filter("rfd-state") do |scope, filter_values, _guardian|
    states = filter_values.flat_map { |value| value.to_s.split(",") }.map(&:strip)
    state_ids = states.filter_map { |state| DiscourseRfd::Rfd.states[state] }
    next scope.none if state_ids.empty?

    scope.where(
      "topics.id IN (SELECT topic_id FROM discourse_rfd_rfds WHERE state IN (?))",
      state_ids,
    )
  end
end
