# frozen_string_literal: true

RSpec.describe "RFD lifecycle" do
  fab!(:category)
  fab!(:author, :user)
  fab!(:supporter, :user)
  fab!(:topic) { Fabricate(:topic_with_op, category:, user: author) }
  fab!(:rfd) { Fabricate(:discourse_rfd_rfd, topic:, number: 7) }

  let(:topic_page) { PageObjects::Pages::Topic.new }
  let(:rfd_header) { PageObjects::Components::DiscourseRfdHeader.new }

  before do
    enable_current_plugin
    SiteSetting.discourse_rfd_categories = category.id.to_s
  end

  it "lets a supporter co-sponsor and then move the RFD to discussion" do
    sign_in(supporter)
    topic_page.visit_topic(topic)

    expect(rfd_header).to have_label("RFD 007")
    expect(rfd_header).to have_state("Ideation")

    rfd_header.cosponsor
    expect(rfd_header).to have_cosponsor(supporter)

    rfd_header.change_state("Discussion")
    expect(rfd_header).to have_state("Discussion")
    expect(rfd_header).to have_timeline_entry("Opened for discussion")
  end
end
