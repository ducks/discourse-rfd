# frozen_string_literal: true

RSpec.describe "RFD topics" do
  fab!(:category)
  fab!(:user) { Fabricate(:user, refresh_auto_groups: true) }

  before do
    enable_current_plugin
    SiteSetting.discourse_rfd_categories = category.id.to_s
  end

  def create_topic(category:)
    PostCreator.create!(
      user,
      title: "A proposal worth discussing #{SecureRandom.hex(4)}",
      raw: "Here is the proposal in some detail.",
      category: category.id,
    ).topic
  end

  describe "creating a topic" do
    it "numbers topics in RFD categories sequentially" do
      first = create_topic(category:)
      second = create_topic(category:)

      expect([first.discourse_rfd.number, second.discourse_rfd.number]).to eq([1, 2])
    end

    it "ignores topics in other categories" do
      topic = create_topic(category: Fabricate(:category))
      expect(topic.discourse_rfd).to be_nil
    end

    it "does nothing when the plugin is disabled" do
      SiteSetting.discourse_rfd_enabled = false
      topic = create_topic(category:)
      expect(topic.reload.discourse_rfd).to be_nil
    end
  end

  describe "topic lists" do
    it "includes the label and state without a query per topic" do
      3.times { Fabricate(:discourse_rfd_rfd, topic: Fabricate(:topic, category:)) }

      get "/latest.json"
      expect(response.parsed_body["topic_list"]["topics"].map { _1["rfd_label"] }).to all(
        match(/\ARFD \d{3}\z/),
      )

      queries_before = track_sql_queries { get "/latest.json" }.count
      Fabricate(:discourse_rfd_rfd, topic: Fabricate(:topic, category:))
      queries_after = track_sql_queries { get "/latest.json" }.count

      expect(queries_after).to eq(queries_before)
    end
  end

  describe "the topic view" do
    it "serializes the RFD" do
      rfd = Fabricate(:discourse_rfd_rfd, topic: Fabricate(:topic, category:))

      get "/t/#{rfd.topic_id}.json"

      expect(response.parsed_body["rfd"]).to include("number" => rfd.number, "state" => "ideation")
    end
  end

  describe "/filter" do
    it "filters by RFD state" do
      discussion = Fabricate(:discourse_rfd_rfd, state: :discussion)
      Fabricate(:discourse_rfd_rfd, state: :ideation)

      get "/filter.json", params: { q: "rfd-state:discussion" }

      expect(response.parsed_body["topic_list"]["topics"].map { _1["id"] }).to eq(
        [discussion.topic_id],
      )
    end
  end
end
