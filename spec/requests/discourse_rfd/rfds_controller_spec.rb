# frozen_string_literal: true

RSpec.describe DiscourseRfd::RfdsController do
  fab!(:author, :user)
  fab!(:user)
  fab!(:topic) { Fabricate(:topic, user: author) }
  fab!(:rfd) { Fabricate(:discourse_rfd_rfd, topic:) }

  before { enable_current_plugin }

  describe "#index" do
    it "serves the app for a hard load" do
      get "/rfd"
      expect(response.status).to eq(200)
    end
  end

  describe "#list" do
    fab!(:private_rfd) do
      Fabricate(
        :discourse_rfd_rfd,
        topic: Fabricate(:topic, category: Fabricate(:private_category, group: Fabricate(:group))),
      )
    end

    it "lists RFDs the user can see, newest first" do
      newer = Fabricate(:discourse_rfd_rfd)

      get "/rfd/list.json"

      expect(response.status).to eq(200)
      expect(response.parsed_body["rfds"].map { _1["number"] }).to eq([newer.number, rfd.number])
    end

    it "returns 404 when the plugin is disabled" do
      SiteSetting.discourse_rfd_enabled = false
      get "/rfd/list.json"
      expect(response.status).to eq(404)
    end
  end

  describe "#update_state" do
    it "requires login" do
      put "/rfd/#{topic.id}/state.json", params: { state: "discussion" }
      expect(response.status).to eq(403)
    end

    it "forbids users who are not the author, a co-sponsor or staff" do
      sign_in(user)
      put "/rfd/#{topic.id}/state.json", params: { state: "discussion" }
      expect(response.status).to eq(403)
    end

    it "returns 404 for a topic that is not an RFD" do
      sign_in(author)
      put "/rfd/#{Fabricate(:topic).id}/state.json", params: { state: "discussion" }
      expect(response.status).to eq(404)
    end

    it "returns 400 for an unknown state" do
      sign_in(author)
      put "/rfd/#{topic.id}/state.json", params: { state: "bogus" }
      expect(response.status).to eq(400)
    end

    it "changes the state and returns the RFD" do
      sign_in(author)
      put "/rfd/#{topic.id}/state.json", params: { state: "discussion" }

      expect(response.status).to eq(200)
      expect(response.parsed_body["rfd"]).to include(
        "state" => "discussion",
        "number" => rfd.number,
      )
    end
  end

  describe "#add_cosponsor and #remove_cosponsor" do
    it "lets a user co-sponsor and withdraw" do
      sign_in(user)

      post "/rfd/#{topic.id}/cosponsor.json"
      expect(response.status).to eq(200)
      expect(response.parsed_body["rfd"]["cosponsors"].map { _1["id"] }).to eq([user.id])
      expect(response.parsed_body["rfd"]["is_cosponsor"]).to eq(true)

      delete "/rfd/#{topic.id}/cosponsor.json"
      expect(response.status).to eq(200)
      expect(response.parsed_body["rfd"]["cosponsors"]).to eq([])
    end

    it "forbids the author from co-sponsoring" do
      sign_in(author)
      post "/rfd/#{topic.id}/cosponsor.json"
      expect(response.status).to eq(403)
    end
  end

  describe "#supersede" do
    fab!(:replacement, :discourse_rfd_rfd)

    it "returns 422 for an unknown RFD number" do
      sign_in(author)
      put "/rfd/#{topic.id}/supersede.json", params: { superseded_by_number: 9999 }
      expect(response.status).to eq(422)
    end

    it "links the replacement" do
      sign_in(author)
      put "/rfd/#{topic.id}/supersede.json", params: { superseded_by_number: replacement.number }

      expect(response.status).to eq(200)
      expect(response.parsed_body["rfd"]["superseded_by"]).to include(
        "number" => replacement.number,
        "url" => replacement.topic.relative_url,
      )
    end
  end
end
